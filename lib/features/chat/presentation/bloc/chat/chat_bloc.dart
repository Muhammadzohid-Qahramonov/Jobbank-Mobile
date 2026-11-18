import '../../../../../src.dart';

part 'chat_event.dart';
part 'chat_state.dart';

/// Bitta suhbat (dizayn 5.9): xabarlarni yuklash va yuborish.
@injectable
class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final GetChatMessagesUseCase _getMessages;
  final SendChatMessageUseCase _send;

  ChatBloc(this._getMessages, this._send) : super(const ChatState()) {
    on<ChatStarted>(_onStarted);
    on<ChatMessageSent>(_onSent);
  }

  Future<void> _onStarted(ChatStarted event, Emitter<ChatState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading, orderNumber: event.orderNumber));
    final result = await _getMessages(event.orderNumber);
    result.fold(
      (failure) => emit(state.copyWith(status: RequestStatus.failure, error: failure.message)),
      (messages) => emit(state.copyWith(status: RequestStatus.success, messages: messages)),
    );
  }

  Future<void> _onSent(ChatMessageSent event, Emitter<ChatState> emit) async {
    final text = event.text.trim();
    final number = state.orderNumber;
    if ((text.isEmpty && event.attachments.isEmpty) || number == null) return;
    final result = await _send(SendChatMessageParams(
      orderNumber: number,
      text: text,
      attachments: event.attachments,
    ));
    result.fold(
      (failure) => emit(state.copyWith(error: failure.message)),
      (message) => emit(state.copyWith(messages: [...state.messages, message])),
    );
  }
}
