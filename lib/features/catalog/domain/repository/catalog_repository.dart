import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class CatalogRepository {
  /// Barcha (asosiy) kategoriyalarni, ichida subkategoriyalari bilan.
  /// Keshlangan bo'ladi; [force] — serverdan qayta (pull-to-refresh).
  Future<Either<Failure, List<CategoryEntity>>> getCategories({bool force = false});

  /// Xizmatlar ro'yxati. Paginatsiya `page` orqali (har sahifada 12 ta).
  Future<Either<Failure, ServicesResult>> getServices({
    int? categoryId,
    String? keywords,
    int page,
    ServiceFilter filter,
  });

  /// Bosh sahifa bannerlari.
  Future<Either<Failure, List<BannerEntity>>> getBanners();

  /// Eng ko'p chaqirilayotgan xizmatlar. [categoryId] berilmasa — barcha
  /// kategoriyalar bo'yicha.
  Future<Either<Failure, List<ServiceEntity>>> getTopServices({
    int? categoryId,
    int? subCategoryId,
    int limit,
  });

  /// Xizmat tafsiloti (galereya, mavjudlik, usta statistikasi).
  Future<Either<Failure, ServiceEntity>> getService(int id);

  /// Xizmat sharhlari.
  Future<Either<Failure, List<ReviewEntity>>> getServiceReviews(int serviceId, {int page = 1});

  /// Ommabop qidiruvlar.
  Future<Either<Failure, List<String>>> getPopularSearches();

  /// Usta bo'shaganda xabar berish obunasi.
  Future<Either<Failure, Unit>> notifyWhenAvailable(int serviceId);
}
