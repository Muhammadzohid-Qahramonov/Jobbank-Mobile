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
  Future<Either<Failure, List<ChatMessageEntity>>> getMessages(String orderNumber) =>
      safeCall(() => _remote.getMessages(orderNumber));

  @override
  Future<Either<Failure, ChatMessageEntity>> sendMessage(SendChatMessageParams params) =>
      safeCall(() => _remote.sendMessage(params));
}
