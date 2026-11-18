import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetAssistantVisibleUseCase extends BaseUseCase<bool, NoParams> {
  final SettingsRepository _repository;

  GetAssistantVisibleUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(NoParams params) {
    return _repository.getAssistantVisible();
  }
}

@lazySingleton
class SaveAssistantVisibleUseCase extends BaseUseCase<Unit, bool> {
  final SettingsRepository _repository;

  SaveAssistantVisibleUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(bool params) {
    return _repository.saveAssistantVisible(params);
  }
}
