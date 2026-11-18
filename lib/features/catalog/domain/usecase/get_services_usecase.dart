import '../../../../src2.dart';
import '../../../../src.dart';

class GetServicesParams extends Equatable {
  final int? categoryId;
  final String? keywords;
  final int page;
  final ServiceFilter filter;

  const GetServicesParams({
    this.categoryId,
    this.keywords,
    this.page = 1,
    this.filter = ServiceFilter.empty,
  });

  @override
  List<Object?> get props => [categoryId, keywords, page, filter];
}

@lazySingleton
class GetServicesUseCase extends BaseUseCase<ServicesResult, GetServicesParams> {
  final CatalogRepository _repository;

  GetServicesUseCase(this._repository);

  @override
  Future<Either<Failure, ServicesResult>> call(GetServicesParams params) {
    return _repository.getServices(
      categoryId: params.categoryId,
      keywords: params.keywords,
      page: params.page,
      filter: params.filter,
    );
  }
}
