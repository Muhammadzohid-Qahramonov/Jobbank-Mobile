import '../../../../src2.dart';
import '../../../../src.dart';

class ConfirmQuickOrderParams extends Equatable {
  final QuickOrderParams order;
  final String code;

  const ConfirmQuickOrderParams({required this.order, required this.code});

  @override
  List<Object?> get props => [order, code];
}

/// SMS kodni tasdiqlaydi va tezkor buyurtmani yaratadi
/// (sayt ham shu ikki so'rovni ketma-ket yuboradi).
@lazySingleton
class ConfirmQuickOrderUseCase
    extends BaseUseCase<Unit, ConfirmQuickOrderParams> {
  final QuickOrderRepository _repository;

  ConfirmQuickOrderUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(ConfirmQuickOrderParams params) async {
    final verified = await _repository.verifyCode(params.order, params.code);
    if (verified.isLeft()) return verified;
    return _repository.submit(params.order);
  }
}
