import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: CatalogRepository)
class CatalogRepositoryImpl implements CatalogRepository {
  final CatalogRemoteDataSource _remote;

  CatalogRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategories() {
    return safeCall(() => _remote.getCategories());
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
}
