import 'dart:async';

import '../../../../../src.dart';

part 'chats_event.dart';
part 'chats_state.dart';

/// Ilova darajasida: "Xabarlar" ro'yxati va Buyurtmalarim'dagi 💬 badge'i.
///
/// Real vaqt:
/// * `private-user.{id}` → `chat.updated` — yangi xabar / o'qilmaganlar
///   soni o'zgardi: ro'yxat serverdan yangilanadi;
/// * `private-order.{id}` → `messages.read` — so'nggi xabari bizniki va hali
///   o'qilmagan suhbatlarda: usta o'qisa, ro'yxatda darhol "✓✓".
@injectable
class ChatsBloc extends Bloc<ChatsEvent, ChatsState> {
  final GetChatThreadsUseCase _getThreads;
  final WatchChatThreadsUseCase _watchThreads;
  final WatchChatReadsUseCase _watchReads;

  /// `private-user.{id}` → `chat.updated` obunasi. Oqim tugasa (internet /
  /// sozlama / profil hali yuklanmagan) — `null`, keyingi [ChatsStarted]
  /// qayta ochadi.
  StreamSubscription<void>? _live;
  int _liveGen = 0;

  /// "O'qildi"ni kutayotgan suhbatlar obunasi (buyurtma raqami bo'yicha).
  final Map<String, StreamSubscription<int>> _reads = {};

  /// Hozir ochiq suhbat — uning xabarlari o'qilgan.
  String? _focused;

  ChatsBloc(this._getThreads, this._watchThreads, this._watchReads) : super(const ChatsState()) {
    on<ChatsStarted>(_onStarted);
    on<_ChatsLiveUpdated>(_onLive);
    on<_ChatsLiveEnded>(_onLiveEnded);
    on<_ChatsPeerRead>(_onPeerRead);
    on<ChatsThreadFocused>(_onFocused);
  }

  Future<void> _onFocused(ChatsThreadFocused event, Emitter<ChatsState> emit) async {
    _focused = event.orderNumber;
    if (event.orderNumber == null) {
      // Suhbatdan chiqildi — o'qilganlar serverda ham yangilangan.
      await _load(emit);
      return;
    }
    final threads = _withFocus(state.threads);
    if (!identical(threads, state.threads)) {
      emit(state.copyWith(status: state.status, threads: threads));
    }
  }

  /// Ochiq suhbatning o'qilmaganlari — 0 (server "o'qildi"ni hali
  /// qayd qilmagan bo'lishi mumkin).
  List<ChatThreadEntity> _withFocus(List<ChatThreadEntity> threads) {
    final focused = _focused;
    if (focused == null || !threads.any((t) => t.orderNumber == focused && t.unread > 0)) {
      return threads;
    }
    return [
      for (final t in threads) t.orderNumber == focused ? t.copyWith(unread: 0) : t,
    ];
  }

  /// Kirish / chiqishda (`session`) obunalar yangi token bilan qayta ochiladi.
  Future<void> _onStarted(ChatsStarted event, Emitter<ChatsState> emit) async {
    if (event.session) {
      await _live?.cancel();
      _live = null;
      await _cancelReads();
    }
    _live ??= _subscribe();
    try {
      await _load(emit);
    } finally {
      event.done.finish();
    }
  }

  StreamSubscription<void> _subscribe() {
    final gen = ++_liveGen;
    return _watchThreads().listen(
      (_) => add(const _ChatsLiveUpdated()),
      onError: (_) {},
      onDone: () {
        if (!isClosed) add(_ChatsLiveEnded(gen));
      },
    );
  }

  /// Yangi xabar / o'qildi — ro'yxat va 💬 badge serverdan yangilanadi.
  Future<void> _onLive(_ChatsLiveUpdated event, Emitter<ChatsState> emit) => _load(emit);

  void _onLiveEnded(_ChatsLiveEnded event, Emitter<ChatsState> emit) {
    if (event.gen == _liveGen) _live = null;
  }

  /// Usta `lastReadId` gacha o'qidi — so'nggi xabarimiz "✓✓".
  void _onPeerRead(_ChatsPeerRead event, Emitter<ChatsState> emit) {
    bool read(ChatThreadEntity t) =>
        t.orderNumber == event.orderNumber &&
        t.awaitingRead &&
        t.lastMessageId! <= event.lastReadId;
    if (!state.threads.any(read)) return;
    final threads = [
      for (final t in state.threads) read(t) ? t.copyWith(lastRead: true) : t,
    ];
    emit(state.copyWith(status: state.status, threads: threads));
    _syncReads();
  }

  @override
  Future<void> close() async {
    await _live?.cancel();
    await _cancelReads();
    return super.close();
  }

  Future<void> _load(Emitter<ChatsState> emit) async {
    if (state.threads.isEmpty) emit(state.copyWith(status: RequestStatus.loading));
    final result = await _getThreads(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(status: RequestStatus.failure, error: failure.message)),
      (threads) => emit(state.copyWith(status: RequestStatus.success, threads: _withFocus(threads))),
    );
    _syncReads();
  }

  /// Faqat "o'qildi"ni kutayotgan suhbatlar tinglanadi; qolganlari yopiladi.
  void _syncReads() {
    final waiting = {
      for (final t in state.threads)
        if (t.awaitingRead) t.orderNumber,
    };
    for (final number in _reads.keys.toList()) {
      if (!waiting.contains(number)) _reads.remove(number)?.cancel();
    }
    for (final number in waiting) {
      _reads[number] ??= _watchReads(number).listen(
        (lastReadId) {
          if (!isClosed) add(_ChatsPeerRead(number, lastReadId));
        },
        onError: (_) {},
        // Oqim tugadi (ulanish yo'q) — keyingi yangilanishda qayta ochiladi.
        onDone: () => _reads.remove(number),
      );
    }
  }

  Future<void> _cancelReads() async {
    final subs = _reads.values.toList();
    _reads.clear();
    for (final sub in subs) {
      await sub.cancel();
    }
  }
}
