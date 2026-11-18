import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class FavoritesRepository {
  Future<Either<Failure, List<ServiceEntity>>> getFavorites();

  /// Bor bo'lsa olib tashlaydi, yo'q bo'lsa qo'shadi. Yangi ro'yxatni qaytaradi.
  Future<Either<Failure, List<ServiceEntity>>> toggleFavorite(
    ServiceEntity service,
  );
}
