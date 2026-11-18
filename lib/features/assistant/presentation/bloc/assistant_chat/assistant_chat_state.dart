part of 'assistant_chat_bloc.dart';

class AssistantChatState extends Equatable {
  final List<AssistantMessage> messages;
  final bool typing;

  const AssistantChatState({this.messages = const [], this.typing = false});

  AssistantChatState copyWith({List<AssistantMessage>? messages, bool? typing}) {
    return AssistantChatState(
      messages: messages ?? this.messages,
      typing: typing ?? this.typing,
    );
  }

  @override
  List<Object?> get props => [messages, typing];
}
