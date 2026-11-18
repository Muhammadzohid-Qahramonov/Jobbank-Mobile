import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: OrderRepository)
class OrderRepositoryImpl implements OrderRepository {
  final OrderRemoteDataSource _remote;

  OrderRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, OrderStartResult>> startOrder(
    ServiceOrderParams params,
  ) {
    return safeCall(() => _remote.startOrder(params));
  }

  @override
  Future<Either<Failure, Unit>> verifyOrder(VerifyServiceOrderParams params) {
    return safeCall(() async {
      await _remote.verifyOrder(params);
      return unit;
    });
  }
}
