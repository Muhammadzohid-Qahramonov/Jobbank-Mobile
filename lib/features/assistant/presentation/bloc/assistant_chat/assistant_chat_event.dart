part of 'assistant_chat_bloc.dart';

sealed class AssistantChatEvent extends Equatable {
  const AssistantChatEvent();

  @override
  List<Object?> get props => [];
}

/// Chat ochildi — salomlashuv xabari.
class AssistantChatStarted extends AssistantChatEvent {
  final String greeting;

  const AssistantChatStarted(this.greeting);

  @override
  List<Object?> get props => [greeting];
}

class AssistantMessageSent extends AssistantChatEvent {
  final String text;
  final String lang;

  const AssistantMessageSent({required this.text, required this.lang});

  @override
  List<Object?> get props => [text, lang];
}
