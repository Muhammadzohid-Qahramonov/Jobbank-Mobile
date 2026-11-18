import '../../../../src2.dart';
import '../../../../src.dart';

/// Sevimlilar.
///
/// * Kirgan foydalanuvchi — serverda (`/user/favorites`). Lokal xotirada
///   xizmatlarning to'liq nusxasi kesh sifatida saqlanadi (server qisqa
///   ma'lumot qaytaradi).
/// * Mehmon — sevimlilar yo'q (qo'shish uchun tizimga kirish kerak,
///   `FavoriteButton`).
@LazySingleton(as: FavoritesRepository)
class FavoritesRepositoryImpl implements FavoritesRepository {
  final FavoritesLocalDataSource _local;
  final FavoritesRemoteDataSource _remote;
  final AuthTokenStore _tokens;

  FavoritesRepositoryImpl(this._local, this._remote, this._tokens);

  @override
  Future<Either<Failure, List<ServiceEntity>>> getFavorites() {
    return safeCall(() async {
      if (!await _tokens.hasToken()) return const <ServiceEntity>[];
      final server = await _remote.getFavorites();
      final cached = {for (final e in _local.getFavorites()) e.id: e};
      // Lokal nusxa bo'lsa — to'liqroq ma'lumot (narx turi, rasmlar) uchun.
      final items = [for (final s in server) cached[s.id] ?? s];
      await _local.saveFavorites(items);
      return items;
    });
  }

  @override
  Future<Either<Failure, List<ServiceEntity>>> setFavorite(
    ServiceEntity service, {
    required bool favorite,
  }) {
    return safeCall(() async {
      if (!await _tokens.hasToken()) {
        throw ServerException(AppErrors.favoritesLogin, statusCode: 401);
      }
      // Server faqat "toggle" qiladi. Uning holati ilovadagidan farq qilsa
      // (masalan, server keshi tozalangan), ikkinchi marta chaqiramiz.
      var isFavorite = await _remote.toggle(service.id);
      if (isFavorite != favorite) isFavorite = await _remote.toggle(service.id);
      if (isFavorite != favorite) throw ServerException(AppErrors.server);

      final items = _local.getFavorites()..removeWhere((e) => e.id == service.id);
      if (isFavorite) items.insert(0, ServiceModel.fromEntity(service));
      await _local.saveFavorites(items);
      return items;
    });
  }
}
