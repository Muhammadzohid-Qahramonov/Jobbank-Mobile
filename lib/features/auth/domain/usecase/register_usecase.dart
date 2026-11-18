import '../../../../src2.dart';
import '../../../../src.dart';

/// Ro'yxatdan o'tish (dizayn 8.2): ism + telefon, parol yo'q.
class RegisterParams extends Equatable {
  final String fullName;

  /// "+998901234567"
  final String phone;

  const RegisterParams({required this.fullName, required this.phone});

  /// "Muhammadzohid Qahramonov" → "Muhammadzohid".
  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;

  @override
  List<Object?> get props => [fullName, phone];
}

@lazySingleton
class RegisterUseCase extends BaseUseCase<Unit, RegisterParams> {
  final AuthRepository _repository;

  RegisterUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(RegisterParams params) {
    return _repository.register(params);
  }
}
