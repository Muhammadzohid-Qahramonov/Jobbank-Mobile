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
    AppHaptics.notify();
    final data = message.data;
    var title = (message.title ?? '').trim();
    var body = (message.body ?? '').trim();
    if (title.isEmpty && body.isEmpty) return;
    // Banner navigator ichidagi kontekstdan (mavzu, til) chiziladi.
    final bannerContext = rootNavigatorKey.currentContext;
    if (bannerContext == null) return;

    final isChat = type == 'chat_message';
    // "Ishni boshlash" (`on_the_way`) — "yo'lda" emas, "ishni boshladi".
    if (type == 'master_on_the_way') {
      final name = jsonStringOrNull(data['master_name'])?.trim() ?? '';
      title = bannerContext.s.workStartedTitle;
      body = name.isNotEmpty ? bannerContext.s.workStartedBody(name) : bannerContext.s.workStartedBodyNoName;
    }
    String? image = _url(data['sender_avatar'] ?? data['image'] ?? data['master_avatar']);
    String? initials;
    if (isChat) {
      // Kimdan: push'dagi ism, bo'lmasa suhbatlar ro'yxatidagi usta.
      final thread = number == null ? null : context.read<ChatsBloc>().state.threadOf(number);
      final sender = jsonStringOrNull(data['sender_name'])?.trim() ?? thread?.masterName ?? '';
      if (sender.isNotEmpty) title = sender;
      image ??= thread?.masterAvatar;
      initials = _initials(sender.isNotEmpty ? sender : title);
    }

    PushBanner.show(
      bannerContext,
      title: title.isEmpty ? (isChat ? bannerContext.s.newMessage : '') : title,
      body: body,
      kind: NotificationModel.kindOf(type),
      isChat: isChat,
      imageUrl: image,
      initials: initials,
      // Bosilganda — push bosilgandek: o'qilgan qilinadi va sahifa ochiladi.
      onTap: () => _onOpened(data),
    );
  }

  static String? _url(dynamic value) {
    final raw = jsonStringOrNull(value)?.trim();
    return raw == null || raw.isEmpty ? null : ApiConst.imageUrl(raw);
  }

  /// "Akmal Karimov" → "AK".
  static String _initials(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((e) => e.isNotEmpty)
      .take(2)
      .map((e) => e[0].toUpperCase())
      .join();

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
    final location = NotificationLinks.fromPush(data);
    if (location != null) {
      router.push(location);
      return;
    }
    // Xizmatga bog'liq push (`service_available`, xizmatli `promo`) —
    // xizmat sahifasi.
    final serviceId = jsonIntOrNull(data['service_id']);
    if (serviceId != null) {
      final result = await sl<GetServiceUseCase>()(serviceId);
      result.fold((_) {}, (service) => router.push(AppRoutes.serviceDetail, extra: service));
      return;
    }
    // Boshqa sahifasi yo'q push (`system`, oddiy `promo`) — bildirishnomalar.
    router.push(AppRoutes.notifications);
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
  /// Push kelmay qolgan (yoki kechikkan) holatlar uchun: real vaqtda
  /// o'qilmagan xabar / bildirishnoma soni oshsa ham kichik tebranish.
  /// Birinchi yuklanish (0 → N) sanalmaydi.
  @override
  Widget build(BuildContext context) => MultiBlocListener(
        listeners: [
          BlocListener<ChatsBloc, ChatsState>(
            listenWhen: (a, b) =>
                a.status == RequestStatus.success &&
                b.status == RequestStatus.success &&
                b.unreadMessages > a.unreadMessages,
            listener: (_, __) => AppHaptics.notify(),
          ),
          BlocListener<NotificationsBloc, NotificationsState>(
            listenWhen: (a, b) =>
                a.status == RequestStatus.success && b.unreadCount > a.unreadCount,
            listener: (_, __) => AppHaptics.notify(),
          ),
        ],
        child: widget.child,
      );
}
