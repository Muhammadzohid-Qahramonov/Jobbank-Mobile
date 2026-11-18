import '../../../../src2.dart';
import '../../../../src.dart';

class AssistantQuery extends Equatable {
  final String message;

  /// Javob tili: 'uz' | 'ru' | 'en'.
  final String lang;

  const AssistantQuery({required this.message, required this.lang});

  @override
  List<Object?> get props => [message, lang];
}

@lazySingleton
class SendAssistantMessageUseCase
    extends BaseUseCase<AssistantMessage, AssistantQuery> {
  final AssistantRepository _repository;

  SendAssistantMessageUseCase(this._repository);

  @override
  Future<Either<Failure, AssistantMessage>> call(AssistantQuery params) {
    return _repository.reply(params);
  }
}
