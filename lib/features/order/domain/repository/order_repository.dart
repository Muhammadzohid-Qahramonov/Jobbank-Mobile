import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class OrderRepository {
  /// Buyurtmani boshlaydi. Server odatda SMS kod yuboradi.
  Future<Either<Failure, OrderStartResult>> startOrder(ServiceOrderParams params);

  /// SMS kodni tasdiqlab, buyurtmani yakunlaydi.
  /// Mehmon buyurtmasi; natija — server buyurtma ID si.
  Future<Either<Failure, int?>> verifyOrder(VerifyServiceOrderParams params);
}
