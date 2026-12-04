import '../../../../../src.dart';

part 'chat_event.dart';
part 'chat_state.dart';

/// Bitta suhbat (dizayn 5.9): xabarlarni yuklash va yuborish.
@injectable
class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final GetChatMessagesUseCase _getMessages;
  final SendChatMessageUseCase _send;
  final WatchChatMessagesUseCase _watch;
  final GetOlderChatMessagesUseCase _getOlder;

  ChatBloc(this._getMessages, this._send, this._watch, this._getOlder)
      : super(const ChatState()) {
    on<ChatStarted>(_onStarted);
    on<ChatMessageSent>(_onSent);
    on<ChatMessageRetried>(_onRetried);
    on<ChatOlderRequested>(_onOlder);
  }

  /// Yuqoriga aylantirilganda: `?before_id=<eng eski id>`.
  Future<void> _onOlder(ChatOlderRequested event, Emitter<ChatState> emit) async {
    final number = state.orderNumber;
    if (number == null || !state.hasMore || state.loadingMore || state.messages.isEmpty) return;
    final oldest = state.messages
        .map((m) => int.tryParse(m.id))
        .whereType<int>()
        .fold<int?>(null, (min, id) => min == null || id < min ? id : min);
    if (oldest == null) {
      emit(state.copyWith(hasMore: false));
      return;
    }
    emit(state.copyWith(loadingMore: true));
    final result = await _getOlder(OlderChatMessagesParams(orderNumber: number, beforeId: oldest));
    result.fold(
      (failure) => emit(state.copyWith(loadingMore: false)),
      (older) {
        final known = {for (final m in state.messages) m.id};
        final fresh = [for (final m in older.messages) if (!known.contains(m.id)) m];
        emit(state.copyWith(
          loadingMore: false,
          // Server `has_more` beradi; yangi xabar kelmasa — to'xtatiladi.
          hasMore: older.hasMore && fresh.isNotEmpty,
          messages: [...fresh, ...state.messages],
        ));
      },
    );
  }

  Future<void> _onStarted(ChatStarted event, Emitter<ChatState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading, orderNumber: event.orderNumber));
    final result = await _getMessages(event.orderNumber);
    result.fold(
      (failure) => emit(state.copyWith(status: RequestStatus.failure, error: failure.message)),
      (page) => emit(state.copyWith(
        status: RequestStatus.success,
        messages: page.messages,
        hasMore: page.hasMore,
      )),
    );
    if (state.status != RequestStatus.success) return;
    // Real vaqt: qarshi tomon yozgan xabar darhol qo'shiladi (bloc
    // yopilganda obuna ham bekor bo'ladi).
    await emit.forEach<ChatLiveEvent>(
      _watch(event.orderNumber),
      onData: (live) => switch (live) {
        ChatLiveMessage(:final message) => _merge(message),
        ChatLiveRead(:final lastReadId) => _markRead(lastReadId),
      },
      onError: (_, __) => state,
    );
  }

  /// Qarshi tomon o'qidi: `lastReadId` gacha bo'lgan xabarlarimiz "✓✓".
  ChatState _markRead(int lastReadId) {
    var changed = false;
    final messages = state.messages.map((m) {
      final id = int.tryParse(m.id);
      if (m.kind != ChatMessageKind.me || m.isRead || id == null || id > lastReadId) return m;
      changed = true;
      return m.copyWith(isRead: true);
    }).toList();
    return changed ? state.copyWith(messages: messages) : state;
  }

  /// Takrorlanmasin: o'zimiz yuborgan xabar ham hodisa bo'lib qaytadi —
  /// `client_id` bo'yicha vaqtinchalik xabar o'rniga qo'yiladi.
  ChatState _merge(ChatMessageEntity message) {
    if (state.messages.any((m) => m.id == message.id)) return state;
    final clientId = message.clientId;
    if (clientId != null && state.messages.any((m) => m.id == clientId)) {
      return _replace(clientId, message);
    }
    return state.copyWith(messages: [...state.messages, message]);
  }

  /// Xabar darhol ko'rinadi ("yuborilmoqda"), server javobi bilan almashadi.
  Future<void> _onSent(ChatMessageSent event, Emitter<ChatState> emit) async {
    final text = event.text.trim();
    if ((text.isEmpty && event.attachments.isEmpty) || state.orderNumber == null) return;
    final local = ChatMessageEntity(
      id: 'local-${DateTime.now().microsecondsSinceEpoch}',
      kind: ChatMessageKind.me,
      text: text,
      sentAt: DateTime.now(),
      attachments: event.attachments,
      sendStatus: ChatSendStatus.sending,
    );
    emit(state.copyWith(messages: [...state.messages, local]));
    await _deliver(local, emit);
  }

  /// "Yuborilmadi" xabarini qayta yuborish.
  Future<void> _onRetried(ChatMessageRetried event, Emitter<ChatState> emit) async {
    final local = state.messages.where((m) => m.id == event.localId).firstOrNull;
    if (local == null || local.sendStatus != ChatSendStatus.failed) return;
    emit(_replace(local.id, local.copyWith(sendStatus: ChatSendStatus.sending)));
    await _deliver(local, emit);
  }

  Future<void> _deliver(ChatMessageEntity local, Emitter<ChatState> emit) async {
    final number = state.orderNumber;
    if (number == null) return;
    final result = await _send(SendChatMessageParams(
      orderNumber: number,
      text: local.text,
      attachments: local.attachments,
      // Qayta yuborishda ham shu ID — server takror yaratmaydi.
      clientId: local.id,
    ));
    result.fold(
      (failure) => emit(
        _replace(local.id, local.copyWith(sendStatus: ChatSendStatus.failed))
            .copyWith(error: failure.message),
      ),
      (message) {
        // Real vaqt hodisasi oldinroq kelgan bo'lishi mumkin — takrorlanmasin.
        if (!state.messages.any((m) => m.id == local.id)) return;
        if (state.messages.any((m) => m.id == message.id)) {
          emit(state.copyWith(messages: [
            for (final m in state.messages)
              if (m.id != local.id) m,
          ]));
        } else {
          emit(_replace(local.id, message));
        }
      },
    );
  }

  /// Vaqtinchalik xabar server nusxasi bilan almashadi. Server nusxasida
  /// rasm/matn bo'lmasa (masalan real vaqt hodisasi qisqa keldi) — qurilmadagi
  /// qoladi; o'zimiz yuborgan xabar doim "bizniki" (o'ng tomonda).
  ChatState _replace(String id, ChatMessageEntity next) => state.copyWith(messages: [
        for (final m in state.messages)
          if (m.id != id)
            m
          else if (m.isLocal)
            ChatMessageEntity(
              id: next.id,
              kind: ChatMessageKind.me,
              text: next.text.isNotEmpty ? next.text : m.text,
              sentAt: next.sentAt,
              attachments: next.attachments.isNotEmpty ? next.attachments : m.attachments,
              isRead: next.isRead,
              sendStatus: next.sendStatus,
              clientId: next.clientId ?? m.id,
            )
          else
            next,
      ]);
}
