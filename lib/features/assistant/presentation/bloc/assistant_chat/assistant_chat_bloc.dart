import '../../../../../src.dart';

part 'assistant_chat_event.dart';
part 'assistant_chat_state.dart';

@injectable
class AssistantChatBloc extends Bloc<AssistantChatEvent, AssistantChatState> {
  final SendAssistantMessageUseCase _send;

  AssistantChatBloc(this._send) : super(const AssistantChatState()) {
    on<AssistantChatStarted>(_onStarted);
    on<AssistantMessageSent>(_onSent);
  }

  void _onStarted(AssistantChatStarted event, Emitter<AssistantChatState> emit) {
    if (state.messages.isNotEmpty) return;
    emit(state.copyWith(
      messages: [AssistantMessage(text: event.greeting, isUser: false)],
    ));
  }

  Future<void> _onSent(
    AssistantMessageSent event,
    Emitter<AssistantChatState> emit,
  ) async {
    final text = event.text.trim();
    if (text.isEmpty || state.typing) return;

    emit(state.copyWith(
      messages: [...state.messages, AssistantMessage.user(text)],
      typing: true,
    ));

    final result = await _send(AssistantQuery(message: text, lang: event.lang));
    result.fold(
      (failure) => emit(state.copyWith(
        typing: false,
        messages: [
          ...state.messages,
          AssistantMessage(text: failure.message, isUser: false),
        ],
      )),
      (reply) => emit(state.copyWith(
        typing: false,
        messages: [...state.messages, reply],
      )),
    );
  }
}
