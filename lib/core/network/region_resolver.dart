import '../../src.dart';

/// Ilovadagi Toshkent tumanlari ([Districts], slug bo'yicha) ni mobil API'dagi
/// `regions` jadvali ID lariga moslaydi (`/public/regions/regions`,
/// `/public/regions/districts`). Natija sessiya davomida keshlanadi.
///
/// Topilmasa (masalan, serverda jadval bo'sh) — `null` lar qaytadi.
abstract final class RegionResolver {
  static int? _tashkentId;
  static List<Map<String, dynamic>>? _districts;

  /// Hudud topilmagan payt: shu vaqt ichida har arizada qayta so'ralmaydi.
  static DateTime? _notFoundAt;
  static const Duration _retryAfter = Duration(minutes: 5);

  /// Serverdagi Toshkent tumanlari (`/public/regions/by-parent?parent_id=`)
  /// — slug: `srv-<id>`. Yuklanmasa ilovadagi [Districts.all].
  static List<District>? _serverList;

  static Future<List<District>> districts(Dio dio) async {
    final cached = _serverList;
    if (cached != null) return cached;
    try {
      final regionId = _tashkentId ??= await _findTashkent(dio);
      if (regionId == null) return Districts.all;
      final items = _districts ??= await _loadDistricts(dio, regionId);
      final list = [
        for (final d in items)
          if (jsonIntOrNull(d['id']) case final id?)
            District(
              '$_serverPrefix$id',
              jsonString(d['name_uz']),
              jsonString(d['name_ru'] ?? d['name_uz']),
              jsonString(d['name_en'] ?? d['name_uz']),
            ),
      ];
      if (list.isEmpty) return Districts.all;
      return _serverList = list;
    } catch (_) {
      return Districts.all;
    }
  }

  static const String _serverPrefix = 'srv-';

  /// Slug bo'yicha tuman (server yoki ilova ro'yxatidan).
  static District? districtOf(String? slug) {
    if (slug == null) return null;
    for (final d in [...?_serverList, ...Districts.all]) {
      if (d.slug == slug) return d;
    }
    return null;
  }

  static Future<({int? regionId, int? districtId})> resolve(Dio dio, String districtSlug) async {
    if (districtSlug.startsWith(_serverPrefix)) {
      return (
        regionId: _tashkentId,
        districtId: int.tryParse(districtSlug.substring(_serverPrefix.length)),
      );
    }
    try {
      final notFoundAt = _notFoundAt;
      if (_tashkentId == null &&
          notFoundAt != null &&
          DateTime.now().difference(notFoundAt) < _retryAfter) {
        return (regionId: null, districtId: null);
      }
      final regionId = _tashkentId ??= await _findTashkent(dio);
      if (regionId == null) {
        _notFoundAt = DateTime.now();
        return (regionId: null, districtId: null);
      }
      final districts = _districts ??= await _loadDistricts(dio, regionId);
      final district = Districts.all.where((d) => d.slug == districtSlug);
      int? districtId;
      if (district.isNotEmpty) {
        final wanted = _norm(district.first.uz);
        for (final item in districts) {
          final name = _norm(jsonString(item['name_uz']));
          if (name.isNotEmpty && (name.startsWith(wanted) || wanted.startsWith(name))) {
            districtId = jsonIntOrNull(item['id']);
            break;
          }
        }
      }
      return (regionId: regionId, districtId: districtId);
    } catch (_) {
      return (regionId: null, districtId: null);
    }
  }

  static Future<int?> _findTashkent(Dio dio) async {
    final response = await dio.get(ApiConst.publicRegions);
    final regions = [for (final r in jsonList(jsonMap(response.data)['data'])) jsonMap(r)];
    Map<String, dynamic>? city;
    for (final r in regions) {
      final name = jsonString(r['name_uz']).toLowerCase();
      if (name.contains('toshkent') && (name.contains('shahri') || name.contains('shahar'))) {
        city = r;
        break;
      }
      if (city == null && name.contains('toshkent')) city = r;
    }
    return city == null ? null : jsonIntOrNull(city['id']);
  }

  static Future<List<Map<String, dynamic>>> _loadDistricts(Dio dio, int regionId) async {
    final response = await dio.get(
      ApiConst.publicRegionsByParent,
      queryParameters: {'parent_id': regionId},
    );
    return [for (final d in jsonList(jsonMap(response.data)['data'])) jsonMap(d)];
  }

  /// "Mirzo Ulug'bek tumani" → "mirzoulugbek".
  static String _norm(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r"tumani|tuman|район|district"), '')
      .replaceAll(RegExp(r"[^a-z0-9а-я]"), '');
}
