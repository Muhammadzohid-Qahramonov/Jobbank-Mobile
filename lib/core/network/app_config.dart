import 'dart:io';

import '../../src.dart';

/// Ilova sozlamalari — `GET /public/app-config` (splash'da yuklanadi).
///
/// Minimal versiya (majburiy yangilanish), do'kon havolalari, qo'llab-
/// quvvatlash kontaktlari, shartlar / maxfiylik havolalari. Server bermagan
/// (yoki yuklanmagan) qiymatlar o'rniga [AppConstants] dagilar ishlatiladi.
abstract final class AppConfig {
  static Map<String, dynamic> _data = const {};
  static bool _loaded = false;

  static bool get loaded => _loaded;

  /// Bir marta yuklanadi; xatoda standart qiymatlar qoladi.
  static Future<void> load(Dio dio) async {
    if (_loaded) return;
    try {
      final response = await dio.get(ApiConst.appConfig);
      final map = jsonMap(response.data);
      if (map['success'] == false) return;
      _data = jsonMap(map['data']);
      _loaded = true;
    } catch (_) {
      // Sozlamalar ixtiyoriy — ilova standart qiymatlar bilan ishlaydi.
    }
  }

  static String? _str(String key) {
    final value = jsonStringOrNull(_data[key])?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  static Map<String, dynamic> get _platform =>
      jsonMap(_data[Platform.isIOS ? 'ios' : 'android']);

  static String get supportPhone => _str('support_phone') ?? AppConstants.supportPhone;

  /// "+998 88 445 55 44".
  static String get supportPhoneLabel {
    final digits = supportPhone.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 12) return supportPhone;
    return '+${digits.substring(0, 3)} ${digits.substring(3, 5)} '
        '${digits.substring(5, 8)} ${digits.substring(8, 10)} ${digits.substring(10)}';
  }

  static String get email => _str('support_email') ?? AppConstants.email;

  /// Telegram (`@jobbank` yoki havola) — server bermasa `null`.
  static String? get telegram => _str('telegram');

  static String? get telegramUrl {
    final t = telegram;
    if (t == null) return null;
    if (t.startsWith('http')) return t;
    return 'https://t.me/${t.replaceFirst('@', '')}';
  }

  static String? get address => _str('address');

  static String get termsUrl => _str('terms_url') ?? AppConstants.termsUrl;

  static String get privacyUrl => _str('privacy_url') ?? AppConstants.privacyUrl;

  // ==================== REAL VAQT (Pusher) ====================

  static Map<String, dynamic> get _realtime => jsonMap(_data['realtime']);

  static String? _rt(String key) {
    final value = jsonStringOrNull(_realtime[key])?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  static String? get realtimeKey => _rt('key');

  static String? get realtimeCluster => _rt('cluster');

  static String? get realtimeAuthEndpoint => _rt('auth_endpoint');

  static bool get realtimeForceTls => _realtime['force_tls'] != false;

  /// Pusher sozlamalari to'liqmi.
  static bool get hasRealtime =>
      realtimeKey != null && realtimeCluster != null && realtimeAuthEndpoint != null;

  static String get storeUrl =>
      jsonStringOrNull(_platform['store_url']) ??
      (Platform.isIOS ? AppConstants.appStoreUrl : AppConstants.playStoreUrl);

  /// Majburiy yangilanish: `force_update` yoki joriy versiya `min_version` dan past.
  static bool needsUpdate(String currentVersion) {
    if (!_loaded) return false;
    if (jsonBool(_data['force_update'])) return true;
    final min = jsonStringOrNull(_platform['min_version']);
    if (min == null) return false;
    return compareVersions(currentVersion, min) < 0;
  }

  /// "1.2.10" va "1.10.0" kabi versiyalarni solishtiradi (-1 / 0 / 1).
  static int compareVersions(String a, String b) {
    List<int> parts(String v) =>
        v.split(RegExp(r'[^0-9]+')).where((e) => e.isNotEmpty).map(int.parse).toList();
    final x = parts(a);
    final y = parts(b);
    for (var i = 0; i < 3; i++) {
      final p = i < x.length ? x[i] : 0;
      final q = i < y.length ? y[i] : 0;
      if (p != q) return p < q ? -1 : 1;
    }
    return 0;
  }
}
