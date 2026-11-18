part of 'chat_bloc.dart';

sealed class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class ChatStarted extends ChatEvent {
  final String orderNumber;

  const ChatStarted(this.orderNumber);

  @override
  List<Object?> get props => [orderNumber];
}

class ChatMessageSent extends ChatEvent {
  final String text;
  final List<ChatAttachment> attachments;

  const ChatMessageSent(this.text, {this.attachments = const []});

  @override
  List<Object?> get props => [text, attachments];
}
