import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetCategoriesUseCase extends BaseUseCase<List<CategoryEntity>, NoParams> {
  final CatalogRepository _repository;

  GetCategoriesUseCase(this._repository);

  @override
  Future<Either<Failure, List<CategoryEntity>>> call(NoParams params, {bool force = false}) {
    return _repository.getCategories(force: force);
  }
}
