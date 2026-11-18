import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: FavoritesRepository)
class FavoritesRepositoryImpl implements FavoritesRepository {
  final FavoritesLocalDataSource _local;

  FavoritesRepositoryImpl(this._local);

  @override
  Future<Either<Failure, List<ServiceEntity>>> getFavorites() {
    return safeCall(() async => _local.getFavorites());
  }

  @override
  Future<Either<Failure, List<ServiceEntity>>> toggleFavorite(
    ServiceEntity service,
  ) {
    return safeCall(() async {
      final items = _local.getFavorites();
      final index = items.indexWhere((e) => e.id == service.id);
      if (index >= 0) {
        items.removeAt(index);
      } else {
        items.insert(0, ServiceModel.fromEntity(service));
      }
      await _local.saveFavorites(items);
      return items;
    });
  }
}
