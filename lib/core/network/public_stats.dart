import '../../src.dart';

/// Platforma statistikasi — `GET /public/stats` (server 10 daqiqa keshlaydi;
/// ilova sessiya davomida bir marta oladi).
class PublicStats {
  final int providersCount;
  final int ordersCount;
  final double averageRating;

  const PublicStats({
    required this.providersCount,
    required this.ordersCount,
    required this.averageRating,
  });

  static PublicStats? _cached;
  static Future<PublicStats?>? _inFlight;

  static PublicStats? get cached => _cached;

  /// [force] — keshsiz (pastga tortib yangilash). Xatoda oxirgi natija qoladi.
  static Future<PublicStats?> load(Dio dio, {bool force = false}) {
    final cached = _cached;
    if (cached != null && !force) return Future.value(cached);
    return _inFlight ??= _fetch(dio).whenComplete(() => _inFlight = null);
  }

  static Future<PublicStats?> _fetch(Dio dio) async {
    try {
      final response = await dio.get(ApiConst.publicStats);
      final data = jsonMap(jsonMap(response.data)['data']);
      if (data.isEmpty) return _cached;
      return _cached = PublicStats(
        providersCount: jsonInt(data['providers_count']),
        ordersCount: jsonInt(data['orders_count']),
        averageRating: jsonDoubleOrNull(data['average_rating']) ?? 0,
      );
    } catch (_) {
      return _cached;
    }
  }

  /// 1701 → "1 700+", 16638 → "16 600+", 42 → "42".
  static String rounded(int value) {
    if (value < 100) return '$value';
    final down = value - value % 100;
    return '${formatNumber(down)}+';
  }
}
