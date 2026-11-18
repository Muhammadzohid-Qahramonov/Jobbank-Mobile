import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class OrderRepository {
  /// Buyurtmani boshlaydi. Server odatda SMS kod yuboradi.
  Future<Either<Failure, OrderStartResult>> startOrder(ServiceOrderParams params);

  /// SMS kodni tasdiqlab, buyurtmani yakunlaydi.
  Future<Either<Failure, Unit>> verifyOrder(VerifyServiceOrderParams params);
}
