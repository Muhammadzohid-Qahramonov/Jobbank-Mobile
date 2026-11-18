import '../../../../src2.dart';
import '../../../../src.dart';

/// Kirish (dizayn 8.1): faqat telefon raqami — parol yo'q, SMS kod yuboriladi.
class LoginParams extends Equatable {
  /// "+998901234567"
  final String phone;

  const LoginParams({required this.phone});

  @override
  List<Object?> get props => [phone];
}

/// Telefon raqamiga kirish uchun SMS kod yuboradi.
@lazySingleton
class LoginUseCase extends BaseUseCase<Unit, LoginParams> {
  final AuthRepository _repository;

  LoginUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(LoginParams params) {
    return _repository.login(params);
  }
}
