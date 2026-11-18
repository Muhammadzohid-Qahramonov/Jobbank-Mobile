import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class ToggleFavoriteUseCase
    extends BaseUseCase<List<ServiceEntity>, ServiceEntity> {
  final FavoritesRepository _repository;

  ToggleFavoriteUseCase(this._repository);

  @override
  Future<Either<Failure, List<ServiceEntity>>> call(ServiceEntity params) {
    return _repository.toggleFavorite(params);
  }
}
