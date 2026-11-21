import '../../../../src2.dart';
import '../../../../src.dart';

/// Hisobni o'chirish (dizayn 6.11), 1-qadam: SMS kod yuborish.
@lazySingleton
class SendDeleteAccountCodeUseCase extends BaseUseCase<Unit, NoParams> {
  final AuthRepository _repository;

  SendDeleteAccountCodeUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) => _repository.sendDeleteAccountCode();
}

/// 2-qadam: kod bilan o'chirish. Server akkauntni bloklaydi va barcha
/// tokenlarni bekor qiladi; ilova sessiyani lokal tozalaydi.
@lazySingleton
class DeleteAccountUseCase extends BaseUseCase<Unit, String> {
  final AuthRepository _repository;

  DeleteAccountUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(String params) => _repository.deleteAccount(params);
}
