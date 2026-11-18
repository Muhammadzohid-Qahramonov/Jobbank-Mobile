part of 'chat_bloc.dart';

class ChatState extends Equatable {
  final RequestStatus status;
  final String? orderNumber;
  final List<ChatMessageEntity> messages;
  final String? error;

  const ChatState({
    this.status = RequestStatus.initial,
    this.orderNumber,
    this.messages = const [],
    this.error,
  });

  ChatState copyWith({
    RequestStatus? status,
    String? orderNumber,
    List<ChatMessageEntity>? messages,
    String? error,
  }) {
    return ChatState(
      status: status ?? this.status,
      orderNumber: orderNumber ?? this.orderNumber,
      messages: messages ?? this.messages,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, orderNumber, messages, error];
}
