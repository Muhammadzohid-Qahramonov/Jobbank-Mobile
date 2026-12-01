import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: ChatRepository)
class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource _remote;

  ChatRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, List<ChatThreadEntity>>> getThreads() =>
      safeCall(() => _remote.getThreads());

  @override
  Future<Either<Failure, ChatMessagesPage>> getMessages(String orderNumber) =>
      safeCall(() => _remote.getMessages(orderNumber));

  @override
  Future<Either<Failure, ChatMessageEntity>> sendMessage(SendChatMessageParams params) =>
      safeCall(() => _remote.sendMessage(params));

  @override
  Stream<ChatLiveEvent> watchMessages(String orderNumber) =>
      _remote.watchMessages(orderNumber);

  @override
  Future<Either<Failure, ChatMessagesPage>> getOlderMessages(
    String orderNumber,
    int beforeId,
  ) =>
      safeCall(() => _remote.getOlderMessages(orderNumber, beforeId));

  @override
  Stream<void> watchThreads() => _remote.watchThreads();

  @override
  Stream<int> watchReads(String orderNumber) => _remote.watchReads(orderNumber);
}
