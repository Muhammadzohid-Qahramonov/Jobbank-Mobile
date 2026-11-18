import '../../../../src2.dart';
import '../../../../src.dart';

class SendChatMessageParams extends Equatable {
  final String orderNumber;
  final String text;
  final List<ChatAttachment> attachments;

  const SendChatMessageParams({
    required this.orderNumber,
    required this.text,
    this.attachments = const [],
  });

  @override
  List<Object?> get props => [orderNumber, text, attachments];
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
class GetChatMessagesUseCase extends BaseUseCase<List<ChatMessageEntity>, String> {
  final ChatRepository _repository;

  GetChatMessagesUseCase(this._repository);

  @override
  Future<Either<Failure, List<ChatMessageEntity>>> call(String orderNumber) =>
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
