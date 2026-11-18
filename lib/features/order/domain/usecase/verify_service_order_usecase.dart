import '../../../../src2.dart';
import '../../../../src.dart';

class VerifyServiceOrderParams extends Equatable {
  final ServiceOrderParams order;
  final String code;

  /// SMS yuborilgan raqam (server qaytargan bo'lsa shu, aks holda order.phone).
  final String phone;

  const VerifyServiceOrderParams({
    required this.order,
    required this.code,
    required this.phone,
  });

  @override
  List<Object?> get props => [order, code, phone];
}

@lazySingleton
class VerifyServiceOrderUseCase
    extends BaseUseCase<Unit, VerifyServiceOrderParams> {
  final OrderRepository _repository;

  VerifyServiceOrderUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(VerifyServiceOrderParams params) {
    return _repository.verifyOrder(params);
  }
}
