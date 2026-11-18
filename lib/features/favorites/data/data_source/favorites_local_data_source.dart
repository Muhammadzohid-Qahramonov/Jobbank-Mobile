import 'dart:convert';

import '../../../../src.dart';

abstract interface class FavoritesLocalDataSource {
  List<ServiceModel> getFavorites();

  Future<void> saveFavorites(List<ServiceModel> items);
}

/// Serverdagi sevimlilarning lokal nusxasi (xizmatlarning to'liq
/// ma'lumoti bilan) — `FavoritesRepositoryImpl` ishlatadi.
@LazySingleton(as: FavoritesLocalDataSource)
class FavoritesLocalDataSourceImpl implements FavoritesLocalDataSource {
  static const String _key = 'favorite_services';

  final SharedPreferencesService _prefs;

  FavoritesLocalDataSourceImpl(this._prefs);

  @override
  List<ServiceModel> getFavorites() {
    final stored = _prefs.getStringList(key: _key);
    if (stored == null) return [];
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
