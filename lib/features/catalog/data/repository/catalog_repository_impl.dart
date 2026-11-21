import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: CatalogRepository)
class CatalogRepositoryImpl implements CatalogRepository {
  final CatalogRemoteDataSource _remote;

  CatalogRepositoryImpl(this._remote);

  /// Kategoriyalar kam o'zgaradi, lekin bir nechta sahifa (bosh sahifa,
  /// xizmatlar, qidiruv, tezkor ariza) so'raydi: javob [_categoriesMaxAge]
  /// davomida keshlanadi, bir vaqtdagi so'rovlar esa bittaga birlashtiriladi.
  static const Duration _categoriesMaxAge = Duration(minutes: 10);
  List<CategoryModel>? _categories;
  DateTime? _categoriesAt;
  Future<List<CategoryModel>>? _categoriesInFlight;

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategories({bool force = false}) {
    return safeCall(() async {
      final cached = _categories;
      final at = _categoriesAt;
      if (!force &&
          cached != null &&
          at != null &&
          DateTime.now().difference(at) < _categoriesMaxAge) {
        return cached;
      }
      final running = _categoriesInFlight;
      if (running != null) return running;

      final future = _remote.getCategories();
      _categoriesInFlight = future;
      try {
        final items = await future;
        _categories = items;
        _categoriesAt = DateTime.now();
        return items;
      } finally {
        if (identical(_categoriesInFlight, future)) _categoriesInFlight = null;
      }
    });
  }

  @override
  Future<Either<Failure, ServicesResult>> getServices({
    int? categoryId,
    String? keywords,
    int page = 1,
    ServiceFilter filter = ServiceFilter.empty,
  }) {
    return safeCall(
      () => _remote.getServices(
        categoryId: categoryId,
        keywords: keywords,
        page: page,
        filter: filter,
      ),
    );
  }

  @override
  Future<Either<Failure, List<BannerEntity>>> getBanners() {
    return safeCall(() => _remote.getBanners());
  }

  @override
  Future<Either<Failure, List<ServiceEntity>>> getTopServices({
    int? categoryId,
    int? subCategoryId,
    int limit = 5,
  }) {
    return safeCall(
      () => _remote.getTopServices(
        categoryId: categoryId,
        subCategoryId: subCategoryId,
        limit: limit,
      ),
    );
  }

  @override
  Future<Either<Failure, ServiceEntity>> getService(int id) =>
      safeCall(() => _remote.getService(id));

  @override
  Future<Either<Failure, List<ReviewEntity>>> getServiceReviews(int serviceId, {int page = 1}) =>
      safeCall(() => _remote.getServiceReviews(serviceId, page: page));

  @override
  Future<Either<Failure, List<String>>> getPopularSearches() =>
      safeCall(() => _remote.getPopularSearches());

  @override
  Future<Either<Failure, Unit>> notifyWhenAvailable(int serviceId) => safeCall(() async {
        await _remote.notifyWhenAvailable(serviceId);
        return unit;
      });
}
