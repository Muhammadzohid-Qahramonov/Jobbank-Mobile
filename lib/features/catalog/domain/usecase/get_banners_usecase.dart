import '../../../../src2.dart';
import '../../../../src.dart';

/// Bosh sahifa bannerlari.
@lazySingleton
class GetBannersUseCase extends BaseUseCase<List<BannerEntity>, NoParams> {
  final CatalogRepository _repository;

  GetBannersUseCase(this._repository);

  @override
  Future<Either<Failure, List<BannerEntity>>> call(NoParams params) =>
      _repository.getBanners();
}
