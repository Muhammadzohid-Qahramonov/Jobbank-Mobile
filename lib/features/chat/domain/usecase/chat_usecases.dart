import '../../../../src2.dart';
import '../../../../src.dart';

class SendChatMessageParams extends Equatable {
  final String orderNumber;
  final String text;
  final List<ChatAttachment> attachments;

  /// Takrorlanmaslik uchun (`client_id`): shu ID bilan qayta yuborilsa server
  /// yangi xabar yaratmaydi.
  final String? clientId;

  const SendChatMessageParams({
    required this.orderNumber,
    required this.text,
    this.attachments = const [],
    this.clientId,
  });

  @override
  List<Object?> get props => [orderNumber, text, attachments, clientId];
}

@lazySingleton
class GetChatThreadsUseCase extends BaseUseCase<List<ChatThreadEntity>, NoParams> {
  final ChatRepository _repository;

  GetChatThreadsUseCase(this._repository);

  @override
  Future<Either<Failure, List<ChatThreadEntity>>> call(NoParams params) =>
      _repository.getThreads();
}

@lazySingleton
class GetChatMessagesUseCase extends BaseUseCase<ChatMessagesPage, String> {
  final ChatRepository _repository;

  GetChatMessagesUseCase(this._repository);

  @override
  Future<Either<Failure, ChatMessagesPage>> call(String orderNumber) =>
      _repository.getMessages(orderNumber);
}

@lazySingleton
class SendChatMessageUseCase extends BaseUseCase<ChatMessageEntity, SendChatMessageParams> {
  final ChatRepository _repository;

  SendChatMessageUseCase(this._repository);

  @override
  Future<Either<Failure, ChatMessageEntity>> call(SendChatMessageParams params) =>
      _repository.sendMessage(params);
}

/// Suhbatdagi yangi xabarlar (real vaqt).
@lazySingleton
class WatchChatMessagesUseCase {
  final ChatRepository _repository;

  WatchChatMessagesUseCase(this._repository);

  Stream<ChatLiveEvent> call(String orderNumber) => _repository.watchMessages(orderNumber);
}

class OlderChatMessagesParams extends Equatable {
  final String orderNumber;
  final int beforeId;

  const OlderChatMessagesParams({required this.orderNumber, required this.beforeId});

  @override
  List<Object?> get props => [orderNumber, beforeId];
}

/// Eskiroq xabarlar (yuqoriga aylantirilganda).
@lazySingleton
class GetOlderChatMessagesUseCase
    extends BaseUseCase<ChatMessagesPage, OlderChatMessagesParams> {
  final ChatRepository _repository;

  GetOlderChatMessagesUseCase(this._repository);

  @override
  Future<Either<Failure, ChatMessagesPage>> call(OlderChatMessagesParams params) =>
      _repository.getOlderMessages(params.orderNumber, params.beforeId);
}

/// Suhbatlar ro'yxati o'zgarganda signal (real vaqt).
@lazySingleton
class WatchChatThreadsUseCase {
  final ChatRepository _repository;

  WatchChatThreadsUseCase(this._repository);

  Stream<void> call() => _repository.watchThreads();
}

/// Usta suhbatni o'qidi (real vaqt) — "Xabarlar" ro'yxatidagi "✓✓" uchun.
@lazySingleton
class WatchChatReadsUseCase {
  final ChatRepository _repository;

  WatchChatReadsUseCase(this._repository);

  Stream<int> call(String orderNumber) => _repository.watchReads(orderNumber);
}
