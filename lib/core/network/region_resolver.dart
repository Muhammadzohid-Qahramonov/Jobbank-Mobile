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

  static Future<({int? regionId, int? districtId})> resolve(Dio dio, String districtSlug) async {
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
      ApiConst.publicDistricts,
      queryParameters: {'region_id': regionId},
    );
    return [for (final d in jsonList(jsonMap(response.data)['data'])) jsonMap(d)];
  }

  /// "Mirzo Ulug'bek tumani" → "mirzoulugbek".
  static String _norm(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r"tumani|tuman|район|district"), '')
      .replaceAll(RegExp(r"[^a-z0-9а-я]"), '');
}
