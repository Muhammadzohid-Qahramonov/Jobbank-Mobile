import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class QuickOrderRepository {
  /// `POST /tezkor/orders` — ariza yaratadi.
  Future<Either<Failure, QuickOrderResult>> create(QuickOrderParams params);

  /// Viloyatlar va shaharlar.
  Future<Either<Failure, List<QuickOrderPlace>>> getRegions();

  /// Viloyat tumanlari.
  Future<Either<Failure, List<QuickOrderPlace>>> getDistricts(int regionId);
}
