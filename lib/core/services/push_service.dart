import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../firebase_options.dart';
import '../../src.dart';

/// Fon / yopiq ilova: bildirishnomani tizimning o'zi ko'rsatadi
/// (`notification` qismi bor). Bu yerda qo'shimcha ish yo'q.
@pragma('vm:entry-point')
Future<void> _onBackgroundMessage(RemoteMessage message) async {}

/// Ilova ichida ko'rsatiladigan push (Firebase turlarisiz).
class PushMessage {
  final String? title;
  final String? body;
  final Map<String, dynamic> data;

  const PushMessage({this.title, this.body, this.data = const {}});
}

/// Push-bildirishnomalar (Firebase Cloud Messaging, loyiha `jobbankmobile-2452a`).
///
/// * Token: kirgach `POST /auth/device-token {token, platform, lang}`,
///   chiqishda `DELETE /auth/device-token {token}`. Til o'zgarsa token
///   yangi `lang` bilan qayta yuboriladi (push matni shu tilda keladi).
///   Yuborilmay qolsa (internet yo'q) — ilova qayta ochilganda yana urinadi.
/// * Debug rejimda konsolda `[Push]` bilan: token, ruxsat va server javobi.
/// * Ilova ochiq bo'lsa tizim bildirishnomasi chiqmaydi — [foreground]
///   orqali ilova ichida ko'rsatiladi ([PushListener]).
/// * Bosilgan push — [opened] (`data`: `type`, `order_number`, `service_id`,
///   `notification_id`, ...).
///
/// Firebase sozlanmagan bo'lsa (masalan, config fayl yo'q) — jim ishlamaydi.
@lazySingleton
class PushService {
  final Dio _dio;
  final AuthTokenStore _tokens;

  PushService(this._dio, this._tokens);

  static bool _firebaseReady = false;

  /// Hozir ochiq suhbat (`JB-123`) — shu suhbat xabari ko'rsatilmaydi.
  static String? activeChat;

  bool _started = false;
  String? _token;
  StreamSubscription<String>? _refreshSub;
  AppLifecycleListener? _lifecycle;

  /// Oxirgi muvaffaqiyatli yuborilgan `token|lang` — takror yuborilmaydi.
  String? _registered;

  /// Joriy FCM token (olingan bo'lsa).
  String? get token => _token;

  static void _log(String message) {
    if (kDebugMode) debugPrint('[Push] $message');
  }

  final _foreground = StreamController<PushMessage>.broadcast();
  final _opened = StreamController<Map<String, dynamic>>.broadcast();

  Stream<PushMessage> get foreground => _foreground.stream;

  Stream<Map<String, dynamic>> get opened => _opened.stream;

  /// `main()` da, `runApp` dan oldin.
  static Future<void> initializeFirebase() async {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      FirebaseMessaging.onBackgroundMessage(_onBackgroundMessage);
      _firebaseReady = true;
      _log('Firebase tayyor (${DefaultFirebaseOptions.currentPlatform.projectId})');
    } catch (e) {
      _firebaseReady = false;
      _log('Firebase ishga tushmadi: $e');
    }
  }

  /// Ilova ishga tushganda FCM tokenni konsolga chiqaradi (`main.dart`):
  /// test push yuborish va backend bilan solishtirish uchun.
  ///
  /// iOS'da token APNs tokeni kelgandan keyingina beriladi — bir necha
  /// soniya kutiladi. Ruxsat so'ralmaydi (bu [syncToken] ishi).
  static Future<String?> fetchToken() async {
    if (!_firebaseReady) {
      debugPrint('[Push] FCM token: Firebase sozlanmagan');
      return null;
    }
    try {
      final messaging = FirebaseMessaging.instance;
      if (Platform.isIOS) {
        for (var i = 0; i < 10 && await messaging.getAPNSToken() == null; i++) {
          await Future<void>.delayed(const Duration(seconds: 1));
        }
        if (await messaging.getAPNSToken() == null) {
          debugPrint('[Push] FCM token: APNs token yo\'q (APNs kaliti / Push '
              'Notifications capability / simulyator)');
          return null;
        }
      }
      final token = await messaging.getToken();
      debugPrint('[Push] FCM token: $token');
      return token;
    } catch (e) {
      debugPrint('[Push] FCM token olinmadi: $e');
      return null;
    }
  }

  /// Tinglovchilar ulangandan keyin bir marta ([PushListener]).
  Future<void> start() async {
    if (!_firebaseReady || _started) return;
    _started = true;
    try {
      final messaging = FirebaseMessaging.instance;
      // iOS: ochiq ilovada tizim banneri o'rniga ilova ichidagi xabar.
      await messaging.setForegroundNotificationPresentationOptions(
        alert: false,
        badge: true,
        sound: false,
      );
      FirebaseMessaging.onMessage.listen((m) => _foreground.add(PushMessage(
            title: m.notification?.title,
            body: m.notification?.body,
            data: m.data,
          )));
      FirebaseMessaging.onMessageOpenedApp.listen((m) => _opened.add(m.data));
      final initial = await messaging.getInitialMessage();
      if (initial != null) _opened.add(initial.data);
      _refreshSub = messaging.onTokenRefresh.listen((token) {
        _log('token yangilandi');
        _token = token;
        _register(token);
      });
      // Token serverga yetmay qolgan bo'lsa — ilova qayta ochilganda.
      _lifecycle = AppLifecycleListener(onResume: () {
        final token = _token;
        if (token != null && _registered != _keyOf(token)) _register(token);
      });
    } catch (e) {
      _log('start xato: $e');
    }
  }

  /// Kirgandan keyin: ruxsat so'raladi va token serverga yuboriladi.
  Future<void> syncToken() async {
    if (!_firebaseReady || !await _tokens.hasToken()) return;
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission();
      _log('ruxsat: ${settings.authorizationStatus.name}');
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;
      if (Platform.isIOS) {
        // APNs tokeni kelmaguncha FCM token berilmaydi.
        for (var i = 0; i < 5 && await messaging.getAPNSToken() == null; i++) {
          await Future<void>.delayed(const Duration(seconds: 1));
        }
        if (await messaging.getAPNSToken() == null) {
          _log('APNs token yo\'q — Firebase\'ga APNs kaliti yuklanganini va '
              'Push Notifications capability yoqilganini tekshiring');
        }
      }
      final token = await messaging.getToken();
      _log('FCM token: $token');
      if (token == null || token.isEmpty) return;
      _token = token;
      await _register(token);
    } catch (e) {
      _log('token olinmadi: $e');
    }
  }

  /// Til o'zgardi — token yangi `lang` bilan qayta yuboriladi.
  Future<void> languageChanged() async {
    final token = _token;
    if (token != null) await _register(token);
  }

  /// Chiqishdan oldin (Bearer token hali bor paytda) chaqiriladi.
  Future<void> unregister() async {
    final token = _token;
    _registered = null;
    if (!_firebaseReady || token == null) return;
    try {
      await _dio
          .delete(ApiConst.deviceToken, data: {'token': token})
          .timeout(const Duration(seconds: 5));
      _log('token serverdan o\'chirildi');
    } catch (e) {
      _log('token o\'chirilmadi: $e');
    }
  }

  static String get _lang => AppLocale.current == AppLocale.uzCyrl ? 'uz-Cyrl' : AppLocale.current;

  static String _keyOf(String token) => '$token|$_lang';

  Future<void> _register(String token) async {
    if (!await _tokens.hasToken()) {
      _log('kirilmagan — token keyin yuboriladi');
      return;
    }
    final key = _keyOf(token);
    if (_registered == key) return;
    try {
      final response = await _dio.post(ApiConst.deviceToken, data: {
        'token': token,
        'platform': Platform.isIOS ? 'ios' : 'android',
        'lang': _lang,
      });
      _registered = key;
      _log('token serverga yuborildi (${response.statusCode}, lang: $_lang)');
    } catch (e) {
      _log('token serverga yuborilmadi: $e');
    }
  }

  Future<void> dispose() async {
    _lifecycle?.dispose();
    await _refreshSub?.cancel();
    await _foreground.close();
    await _opened.close();
  }
}
