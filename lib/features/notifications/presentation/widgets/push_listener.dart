import 'dart:async';

import '../../../../src.dart';

/// Push xabarlarini ilovaga ulaydi:
/// * ilova ochiq bo'lsa — ilova ichidagi xabar + ro'yxatlar yangilanadi
///   (ochiq suhbatning `chat_message` i ko'rsatilmaydi);
/// * push bosilganda — `notification_id` o'qilgan qilinadi va `data.type`
///   bo'yicha sahifa ochiladi (buyurtma, baholash, chat, xizmat).
class PushListener extends StatefulWidget {
  final Widget child;

  const PushListener({super.key, required this.child});

  @override
  State<PushListener> createState() => _PushListenerState();
}

class _PushListenerState extends State<PushListener> {
  final PushService _push = sl<PushService>();
  StreamSubscription<PushMessage>? _foregroundSub;
  StreamSubscription<Map<String, dynamic>>? _openedSub;

  @override
  void initState() {
    super.initState();
    _foregroundSub = _push.foreground.listen(_onForeground);
    _openedSub = _push.opened.listen(_onOpened);
    _push.start();
  }

  @override
  void dispose() {
    _foregroundSub?.cancel();
    _openedSub?.cancel();
    super.dispose();
  }

  static String _type(Map<String, dynamic> data) => jsonString(data['type'] ?? data['kind']);

  /// Buyurtmalar va suhbatlar serverdan yangilanadi. Bildirishnomalar
  /// so'ralmaydi — 🔔 soni push'ning `notification_id` si bo'yicha
  /// ([NotificationPushed] / [NotificationRead]), ro'yxat esa sahifa
  /// ochilganda yangilanadi.
  void _refresh(String type) {
    if (type == 'chat_message') {
      context.read<ChatsBloc>().add(const ChatsStarted());
    } else if (type != 'promo' && type != 'system' && type != 'service_available') {
      context.read<MyOrdersBloc>().add(const MyOrdersRefreshed());
    }
  }

  void _onForeground(PushMessage message) {
    if (!mounted) return;
    final type = _type(message.data);
    final id = jsonIntOrNull(message.data['notification_id']);
    if (id != null) context.read<NotificationsBloc>().add(NotificationPushed(id));
    _refresh(type);
    final number = jsonStringOrNull(message.data['order_number']);
    if (type == 'chat_message' && number != null && number == PushService.activeChat) return;
    final title = (message.title ?? '').trim();
    final body = (message.body ?? '').trim();
    if (title.isEmpty && body.isEmpty) return;
    // Toast navigator ichidagi kontekstni talab qiladi.
    final toastContext = rootNavigatorKey.currentContext;
    if (toastContext == null) return;
    AppToast.info(
      toastContext,
      body.isEmpty ? title : body,
      title: body.isEmpty || title.isEmpty ? null : title,
    );
  }

  Future<void> _onOpened(Map<String, dynamic> data) async {
    if (!mounted) return;
    final type = _type(data);
    final id = jsonIntOrNull(data['notification_id']);
    if (id != null) context.read<NotificationsBloc>().add(NotificationRead(id));
    _refresh(type);

    await _waitForApp();
    if (!mounted) return;
    final router = sl<AppRouter>().router;
    final number = jsonStringOrNull(data['order_number']);
    if (type == 'chat_message' && number != null) {
      router.push(AppRoutes.chatPath(number));
      return;
    }
    if (type == 'service_available') {
      final serviceId = jsonIntOrNull(data['service_id']);
      if (serviceId == null) return;
      final result = await sl<GetServiceUseCase>()(serviceId);
      result.fold((_) {}, (service) => router.push(AppRoutes.serviceDetail, extra: service));
      return;
    }
    final location = NotificationLinks.fromPush(data);
    if (location != null) router.push(location);
  }

  /// Ilova yopiq holatdan ochilganda splash tugashini kutamiz.
  Future<void> _waitForApp() async {
    final router = sl<AppRouter>().router;
    for (var i = 0; i < 40; i++) {
      if (router.routerDelegate.currentConfiguration.uri.path != AppRoutes.splash) return;
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
