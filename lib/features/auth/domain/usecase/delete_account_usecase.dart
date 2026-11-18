import '../../../../src2.dart';
import '../../../../src.dart';

/// Hisobni o'chirish (dizayn 6.11). Server akkauntni bloklaydi va barcha
/// tokenlarni bekor qiladi; ilova sessiyani lokal tozalaydi.
@lazySingleton
class DeleteAccountUseCase extends BaseUseCase<Unit, NoParams> {
  final AuthRepository _repository;

  DeleteAccountUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) {
    return _repository.deleteAccount();
  }
}
