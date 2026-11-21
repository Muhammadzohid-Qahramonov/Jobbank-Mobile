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

/// Push-bildirishnomalar (Firebase Cloud Messaging, loyiha `jobbank-6fd4d`).
///
/// * Token: kirgach `POST /auth/device-token {token, platform, lang}`,
///   chiqishda `DELETE /auth/device-token {token}`.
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
    } catch (_) {
      _firebaseReady = false;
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
        _token = token;
        _register(token);
      });
    } catch (_) {}
  }

  /// Kirgandan keyin: ruxsat so'raladi va token serverga yuboriladi.
  Future<void> syncToken() async {
    if (!_firebaseReady || !await _tokens.hasToken()) return;
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;
      if (Platform.isIOS) {
        // APNs tokeni kelmaguncha FCM token berilmaydi.
        for (var i = 0; i < 5 && await messaging.getAPNSToken() == null; i++) {
          await Future<void>.delayed(const Duration(seconds: 1));
        }
      }
      final token = await messaging.getToken();
      if (token == null || token.isEmpty) return;
      _token = token;
      await _register(token);
    } catch (_) {}
  }

  /// Chiqishdan oldin (Bearer token hali bor paytda) chaqiriladi.
  Future<void> unregister() async {
    final token = _token;
    if (!_firebaseReady || token == null) return;
    try {
      await _dio
          .delete(ApiConst.deviceToken, data: {'token': token})
          .timeout(const Duration(seconds: 5));
    } catch (_) {}
  }

  Future<void> _register(String token) async {
    if (!await _tokens.hasToken()) return;
    try {
      await _dio.post(ApiConst.deviceToken, data: {
        'token': token,
        'platform': Platform.isIOS ? 'ios' : 'android',
        'lang': AppLocale.current == AppLocale.uzCyrl ? 'uz-Cyrl' : AppLocale.current,
      });
    } catch (_) {}
  }

  Future<void> dispose() async {
    await _refreshSub?.cancel();
    await _foreground.close();
    await _opened.close();
  }
}
