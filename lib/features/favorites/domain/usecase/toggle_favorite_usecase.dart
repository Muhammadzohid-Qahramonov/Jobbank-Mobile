import '../../../../src2.dart';
import '../../../../src.dart';

/// ♡: xizmatni sevimlilarga qo'shish ([favorite] = true) yoki olib tashlash.
class SetFavoriteParams extends Equatable {
  final ServiceEntity service;
  final bool favorite;

  const SetFavoriteParams({required this.service, required this.favorite});

  @override
  List<Object?> get props => [service, favorite];
}

@lazySingleton
class ToggleFavoriteUseCase extends BaseUseCase<List<ServiceEntity>, SetFavoriteParams> {
  final FavoritesRepository _repository;

  ToggleFavoriteUseCase(this._repository);

  @override
  Future<Either<Failure, List<ServiceEntity>>> call(SetFavoriteParams params) {
    return _repository.setFavorite(params.service, favorite: params.favorite);
  }
}
