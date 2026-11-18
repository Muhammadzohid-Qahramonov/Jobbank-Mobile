import 'dart:convert';

import '../../../../src.dart';

abstract interface class FavoritesLocalDataSource {
  List<ServiceModel> getFavorites();

  Future<void> saveFavorites(List<ServiceModel> items);
}

/// Sevimlilar qurilmada saqlanadi (saytda ham ular brauzer sessiyasiga
/// bog'langan, akkauntga emas).
@LazySingleton(as: FavoritesLocalDataSource)
class FavoritesLocalDataSourceImpl implements FavoritesLocalDataSource {
  static const String _key = 'favorite_services';

  final SharedPreferencesService _prefs;

  FavoritesLocalDataSourceImpl(this._prefs);

  @override
  List<ServiceModel> getFavorites() {
    final stored = _prefs.getStringList(key: _key);
    // STATIK: hali hech narsa saqlanmagan bo'lsa — namuna sevimlilar (dizayn 6.7).
    if (stored == null) {
      return CatalogStaticData.servicesByIds(const [1184, 2788, 526, 1961]);
    }
    final raw = stored;
    final result = <ServiceModel>[];
    for (final item in raw) {
      try {
        final map = jsonDecode(item);
        if (map is Map) {
          result.add(ServiceModel.fromJson(Map<String, dynamic>.from(map)));
        }
      } catch (_) {
        // buzilgan yozuvni o'tkazib yuboramiz
      }
    }
    return result;
  }

  @override
  Future<void> saveFavorites(List<ServiceModel> items) async {
    final ok = await _prefs.setStringList(
      key: _key,
      value: items.map((e) => jsonEncode(e.toJson())).toList(),
    );
    if (!ok) throw const CacheException();
  }
}
