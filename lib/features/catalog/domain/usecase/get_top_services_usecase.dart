import '../../../../src2.dart';
import '../../../../src.dart';

class GetTopServicesParams extends Equatable {
  /// `null` — barcha kategoriyalar bo'yicha.
  final int? categoryId;
  final int? subCategoryId;
  final int limit;

  const GetTopServicesParams({
    this.categoryId,
    this.subCategoryId,
    this.limit = 5,
  });

  @override
  List<Object?> get props => [categoryId, subCategoryId, limit];
}

/// Tanlangan tur bo'yicha eng ko'p chaqirilayotgan xizmatlar.
@lazySingleton
class GetTopServicesUseCase
    extends BaseUseCase<List<ServiceEntity>, GetTopServicesParams> {
  final CatalogRepository _repository;

  GetTopServicesUseCase(this._repository);

  @override
  Future<Either<Failure, List<ServiceEntity>>> call(GetTopServicesParams params) {
    return _repository.getTopServices(
      categoryId: params.categoryId,
      subCategoryId: params.subCategoryId,
      limit: params.limit,
    );
  }
}
