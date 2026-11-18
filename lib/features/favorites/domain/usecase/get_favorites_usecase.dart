import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetFavoritesUseCase extends BaseUseCase<List<ServiceEntity>, NoParams> {
  final FavoritesRepository _repository;

  GetFavoritesUseCase(this._repository);

  @override
  Future<Either<Failure, List<ServiceEntity>>> call(NoParams params) {
    return _repository.getFavorites();
  }
}
