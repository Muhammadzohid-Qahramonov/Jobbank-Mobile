import '../../../../src2.dart';
import '../../../../src.dart';

class VerifyRegisterParams extends Equatable {
  final RegisterParams register;
  final String code;

  const VerifyRegisterParams({required this.register, required this.code});

  @override
  List<Object?> get props => [register, code];
}

@lazySingleton
class VerifyRegisterUseCase extends BaseUseCase<Unit, VerifyRegisterParams> {
  final AuthRepository _repository;

  VerifyRegisterUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(VerifyRegisterParams params) {
    return _repository.verifyRegister(params);
  }
}
