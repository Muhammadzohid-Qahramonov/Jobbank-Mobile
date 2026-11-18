import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class LogoutUseCase extends BaseUseCase<Unit, NoParams> {
  final AuthRepository _repository;

  LogoutUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) {
    return _repository.logout();
  }
}
