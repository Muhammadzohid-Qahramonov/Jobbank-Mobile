import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetCurrentUserUseCase extends BaseUseCase<UserEntity?, NoParams> {
  final AuthRepository _repository;

  GetCurrentUserUseCase(this._repository);

  @override
  Future<Either<Failure, UserEntity?>> call(NoParams params) {
    return _repository.getCurrentUser();
  }
}
