part of 'chats_bloc.dart';

class ChatsState extends Equatable {
  final RequestStatus status;
  final List<ChatThreadEntity> threads;
  final String? error;

  const ChatsState({
    this.status = RequestStatus.initial,
    this.threads = const [],
    this.error,
  });

  /// O'qilmagan xabari bor suhbatlar soni (badge).
  int get unreadThreads => threads.where((t) => t.unread > 0).length;

  ChatThreadEntity? threadOf(String orderNumber) {
    for (final t in threads) {
      if (t.orderNumber == orderNumber) return t;
    }
    return null;
  }

  ChatsState copyWith({
    RequestStatus? status,
    List<ChatThreadEntity>? threads,
    String? error,
  }) {
    return ChatsState(
      status: status ?? this.status,
      threads: threads ?? this.threads,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, threads, error];
}
