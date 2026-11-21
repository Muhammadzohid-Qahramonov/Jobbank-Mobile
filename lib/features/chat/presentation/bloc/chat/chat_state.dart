part of 'chat_bloc.dart';

class ChatState extends Equatable {
  final RequestStatus status;
  final String? orderNumber;
  final List<ChatMessageEntity> messages;
  final String? error;

  /// Eskiroq xabarlar bormi va hozir yuklanyaptimi.
  final bool hasMore;
  final bool loadingMore;

  const ChatState({
    this.status = RequestStatus.initial,
    this.orderNumber,
    this.messages = const [],
    this.error,
    this.hasMore = false,
    this.loadingMore = false,
  });

  ChatState copyWith({
    RequestStatus? status,
    String? orderNumber,
    List<ChatMessageEntity>? messages,
    String? error,
    bool? hasMore,
    bool? loadingMore,
  }) {
    return ChatState(
      status: status ?? this.status,
      orderNumber: orderNumber ?? this.orderNumber,
      messages: messages ?? this.messages,
      error: error,
      hasMore: hasMore ?? this.hasMore,
      loadingMore: loadingMore ?? this.loadingMore,
    );
  }

  @override
  List<Object?> get props => [status, orderNumber, messages, error, hasMore, loadingMore];
}
