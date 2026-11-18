import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class FavoritesRepository {
  Future<Either<Failure, List<ServiceEntity>>> getFavorites();

  /// Xizmatni sevimlilarga qo'shadi yoki olib tashlaydi (serverda holat
  /// aniq [favorite] ga keltiriladi). Yangi ro'yxatni qaytaradi.
  Future<Either<Failure, List<ServiceEntity>>> setFavorite(
    ServiceEntity service, {
    required bool favorite,
  });
}
