import '../../src.dart';

/// `GET /user/profile` bir nechta joydan so'raladi: splash (sessiya), kirish /
/// ro'yxatdan o'tishdan keyin, manzillar (`my_address`). Server bir xil
/// javob qaytargani uchun:
///
/// * bir vaqtda kelgan so'rovlar **bitta** so'rovga birlashtiriladi;
/// * javob [_maxAge] davomida keshda turadi;
/// * token o'zgarsa ([AuthTokenStore.save] / [AuthTokenStore.clear]) yoki
///   profil o'zgartirilsa ([invalidate]) kesh tozalanadi.
abstract final class ProfileCache {
  static const Duration _maxAge = Duration(seconds: 60);

  static Map<String, dynamic>? _user;
  static DateTime? _at;
  static Future<Map<String, dynamic>>? _inFlight;

  /// Kesh avlodi: eski token bilan boshlangan so'rov natijasi saqlanmaydi.
  static int _generation = 0;

  /// `data.user`. [force] — keshni chetlab o'tib, serverdan yangisini olish.
  static Future<Map<String, dynamic>> user(Dio dio, {bool force = false}) {
    if (!force) {
      final cached = _user;
      final at = _at;
      if (cached != null && at != null && DateTime.now().difference(at) < _maxAge) {
        return Future.value(cached);
      }
      final running = _inFlight;
      if (running != null) return running;
    }
    final generation = _generation;
    final future = _fetch(dio, generation);
    _inFlight = future;
    future.then((_) {}, onError: (_) {}).whenComplete(() {
      if (identical(_inFlight, future)) _inFlight = null;
    });
    return future;
  }

  static Future<Map<String, dynamic>> _fetch(Dio dio, int generation) async {
    final response = await dio.get(ApiConst.userProfile);
    final map = jsonMap(response.data);
    if (map['success'] == false) {
      throw ServerException(jsonStringOrNull(map['message']) ?? AppErrors.server);
    }
    final user = jsonMap(jsonMap(map['data'])['user']);
    if (generation == _generation && user.isNotEmpty) {
      _user = user;
      _at = DateTime.now();
    }
    return user;
  }

  static void invalidate() {
    _generation++;
    _user = null;
    _at = null;
    _inFlight = null;
  }
}
