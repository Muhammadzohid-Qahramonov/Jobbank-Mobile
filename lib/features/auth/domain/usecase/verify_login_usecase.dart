import '../../../../src2.dart';
import '../../../../src.dart';

class VerifyLoginParams extends Equatable {
  /// "+998901234567"
  final String phone;
  final String code;

  const VerifyLoginParams({required this.phone, required this.code});

  @override
  List<Object?> get props => [phone, code];
}

/// SMS kodni tekshirib, foydalanuvchini tizimga kiritadi (dizayn 8.3).
@lazySingleton
class VerifyLoginUseCase extends BaseUseCase<UserEntity, VerifyLoginParams> {
  final AuthRepository _repository;

  VerifyLoginUseCase(this._repository);

  @override
  Future<Either<Failure, UserEntity>> call(VerifyLoginParams params) {
    return _repository.verifyLogin(params);
  }
}
