import '../../../../src.dart';

/// Usta bilan chat (dizayn 5.9).
class ChatPage extends StatelessWidget {
  final String orderNumber;

  const ChatPage({super.key, required this.orderNumber});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ChatBloc>()..add(ChatStarted(orderNumber)),
      child: _ChatView(orderNumber: orderNumber),
    );
  }
}

class _ChatView extends StatefulWidget {
  final String orderNumber;

  const _ChatView({required this.orderNumber});

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  /// Ro'yxatdagi birinchi xabar va soni (yangi xabar / eski sahifa farqi uchun).
  String? _firstId;
  int _count = 0;
  String? _lastId;

  /// Kirish animatsiyasi (iMessage kabi) uchun: ko'rilgan xabarlar kalitlari,
  /// eng yangi xabar vaqti va birinchi yuklash tugaganmi.
  final Set<String> _seen = {};
  DateTime? _newestSeen;
  bool _seeded = false;

  /// Barqaror kalit: vaqtinchalik xabar (`local-…`) server xabari bilan
  /// almashganda ham o'zgarmaydi (server `client_id` ni qaytaradi).
  String _keyOf(ChatMessageEntity m) {
    final clientId = m.clientId;
    return clientId != null && clientId.isNotEmpty ? clientId : m.id;
  }

  /// Faqat yangi kelgan / yuborilgan xabar animatsiya bilan chiqadi: chat
  /// ochilgandagi xabarlar va tepaga yuklangan eskilari — animatsiyasiz.
  bool _shouldAnimate(ChatMessageEntity m) {
    final key = _keyOf(m);
    if (!_seen.add(key)) return false;
    final newest = _newestSeen;
    if (newest == null || m.sentAt.isAfter(newest)) _newestSeen = m.sentAt;
    if (!_seeded) return false;
    return newest == null || !m.sentAt.isBefore(newest);
  }

  /// Yuborishdan oldin tanlangan rasm/videolar (dizayn 5.9c).
  final _draft = ChatDraftMediaCubit();
  List<ChatAttachment> get _media => _draft.state;

  /// Ilova darajasidagi ro'yxat — o'qilmaganlar sonini yangilash uchun
  /// (`dispose` da `context` ishlatib bo'lmaydi).
  late final ChatsBloc _chats = context.read<ChatsBloc>();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    // Ochiq suhbat xabari push sifatida ko'rsatilmaydi.
    PushService.activeChat = widget.orderNumber;
    // Ochiq suhbat — o'qilmaganlar soni darhol 0 (💬 va "Buyurtmalar" badge'i).
    _chats.add(ChatsThreadFocused(widget.orderNumber));
  }

  @override
  void dispose() {
    _draft.close();
    if (PushService.activeChat == widget.orderNumber) PushService.activeChat = null;
    if (!_chats.isClosed) _chats.add(const ChatsThreadFocused(null));
    _scroll.removeListener(_onScroll);
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Tepaga yaqinlashganda eskiroq xabarlar yuklanadi. Ro'yxat teskari
  /// (`reverse: true`): 0 — eng pastki (yangi) xabar, tepa — `maxScrollExtent`.
  void _onScroll() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.pixels < position.maxScrollExtent - 240) return;
    final state = context.read<ChatBloc>().state;
    if (state.hasMore && !state.loadingMore) {
      context.read<ChatBloc>().add(const ChatOlderRequested());
    }
  }

  void _send([String? text]) {
    final value = (text ?? _input.text).trim();
    // Tezkor javob (chip) — faqat matn; media esa input orqali yuboriladi.
    final media = text == null ? _media : const <ChatAttachment>[];
    if (value.isEmpty && media.isEmpty) return;
    context.read<ChatBloc>().add(ChatMessageSent(value, attachments: media));
    if (text == null) {
      _input.clear();
      _draft.clear();
    }
  }

  Future<void> _pickMedia() async {
    if (_media.length >= kChatMediaLimit) return;
    FocusScope.of(context).unfocus();
    final picked = await ChatMediaPickerSheet.show(context, initial: _media);
    if (picked != null && mounted) _draft.set(picked);
  }

  /// Eng pastki (yangi) xabarga — teskari ro'yxatda bu 0.
  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients || _scroll.offset <= 0) return;
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<ChatDraftMediaCubit, List<ChatAttachment>>(
        bloc: _draft,
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final thread = context.select<ChatsBloc, ChatThreadEntity?>(
      (bloc) => bloc.state.threadOf(widget.orderNumber),
    );


    return Scaffold(
      appBar: _ChatHeader(orderNumber: widget.orderNumber, thread: thread),
      body: BlocConsumer<ChatBloc, ChatState>(
        listenWhen: (a, b) =>
            a.messages.length != b.messages.length ||
            (b.error != null && b.error != a.error && b.status == RequestStatus.success),
        listener: (context, state) {
          final error = state.error;
          if (error != null && state.status == RequestStatus.success) {
            AppToast.error(context, error);
          }
          // Ro'yxat o'zgarmagan (faqat xato) — aylantirilmaydi.
          final count = state.messages.length;
          if (count == _count) return;
          final grew = count > _count;
          final wasLoaded = _count > 0;
          _count = count;
          // Ochiq suhbatga suhbatdoshdan yangi xabar (pastga qo'shilgan) —
          // kichik tebranish. Tepaga eski xabarlar yuklansa — yo'q.
          final last = state.messages.isEmpty ? null : state.messages.last;
          final prevLast = _lastId;
          _lastId = last?.id;
          if (grew && wasLoaded && last != null && last.id != prevLast && last.kind == ChatMessageKind.master) {
            AppHaptics.notify();
          }
          // Birinchi xabar o'zgardi — eskilari tepaga qo'shildi (teskari
          // ro'yxatda ko'rinib turgan joy o'zi saqlanadi); aks holda yangi
          // xabar — pastga.
          final prevFirst = _firstId;
          _firstId = state.messages.isEmpty ? null : state.messages.first.id;
          if (!(grew && prevFirst != null && prevFirst != _firstId)) _scrollToEnd();
        },
        builder: (context, state) {
          if (state.status == RequestStatus.loading && state.messages.isEmpty) {
            return const ChatLoadingSkeleton();
          }
          final quick = [s.chatQuickThanks, s.chatQuickWhen, s.chatQuickAddress];
          // Shu qurilishdan keyingi yangi xabarlar animatsiya bilan chiqadi.
          if (state.status == RequestStatus.success) {
            WidgetsBinding.instance.addPostFrameCallback((_) => _seeded = true);
          }
          // Teskari va dangasa (builder) ro'yxat: faqat ekrandagi xabarlar
          // quriladi; pastdan tepaga — tezkor javoblar, xabarlar (yangidan
          // eskiga), eski sahifa yuklanishi.
          final messages = state.messages;
          final showQuick = thread == null ||
              (thread.status != MyOrderStatus.completed && thread.status != MyOrderStatus.cancelled);
          final head = showQuick ? 1 : 0;
          final keys = <String, int>{
            for (var i = 0; i < messages.length; i++) _keyOf(messages[i]): head + messages.length - 1 - i,
          };
          return ListView.builder(
            controller: _scroll,
            reverse: true,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            itemCount: head + messages.length + (state.loadingMore ? 1 : 0),
            // Yangi xabar qo'shilganda mavjudlari qayta yaratilmaydi.
            findChildIndexCallback: (key) => key is ValueKey<String> ? keys[key.value] : null,
            itemBuilder: (context, i) {
              if (showQuick && i == 0) {
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final q in quick) AppChip(label: q, onTap: () => _send(q)),
                  ],
                );
              }
              final index = messages.length - 1 - (i - head);
              if (index < 0) {
                return const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              }
              final m = messages[index];
              return _MessageEntrance(
                key: ValueKey(_keyOf(m)),
                animate: _shouldAnimate(m),
                kind: m.kind,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _MessageView(message: m),
                ),
              );
            },
          );
        },
      ),
      // Bekor qilingan / rad etilgan buyurtmada server yozishni rad etadi (409).
      // Scaffold `bottomNavigationBar` ni klaviatura bilan ko'tarmaydi —
      // yozish paneli klaviatura balandligicha yuqoriga suriladi (body ham
      // shunga qisqaradi).
      bottomNavigationBar: _KeyboardLift(
        // Klaviatura balandligi faqat shu kichik vidjetda o'qiladi — ochilish
        // animatsiyasining har kadrida butun sahifa qayta qurilmaydi.
        // Ro'yxat teskari: oxirgi xabarlar o'zi pastda qoladi.
        child: thread?.status == MyOrderStatus.cancelled
          ? _ChatClosedBar(text: s.chatClosed)
          : Container(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(top: BorderSide(color: c.border)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F1729).withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 14),
          // Yozish paneli (rasm, yuborish tugmalari) matn maydonining bir
          // qismi: bosilganda klaviatura yopilmaydi (KeyboardDismisser).
          child: TextFieldTapRegion(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                MediaQuery.viewInsetsOf(context).bottom > 0 ? 12 : 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_media.isNotEmpty) ...[
                    ChatMediaPreview(
                      items: _media,
                      onRemove: _draft.removeAt,
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: [
                      Opacity(
                        opacity: _media.length >= kChatMediaLimit ? 0.4 : 1,
                        child: Material(
                          color: c.surfaceSecondary,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: _media.length >= kChatMediaLimit ? null : _pickMedia,
                            child: SizedBox(
                              width: 44,
                              height: 44,
                              child: Center(
                                child: AppSvgIcon(
                                  context.appSvgs.attach,
                                  size: 22,
                                  color: c.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: c.surfaceSecondary,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          alignment: Alignment.center,
                          child: TextField(
                            controller: _input,
                            // Server: matn ≤ 2000 belgi.
                            maxLength: 2000,
                            buildCounter: (_, {required currentLength, required isFocused, maxLength}) =>
                                null,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _send(),
                            style: TextStyle(fontSize: 14, color: c.textPrimary),
                            decoration: InputDecoration(
                              isCollapsed: true,
                              filled: false,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              hintText: _media.isEmpty ? s.chatInputHint : s.addCaptionHint,
                              hintStyle: TextStyle(fontSize: 14, color: c.hint),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Material(
                        color: c.primary,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _send,
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: Center(
                              child: AppSvgIcon(
                                context.appSvgs.sendBold,
                                size: 20,
                                color: AppColors.cFFFFFF,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}

/// Sarlavha: ←, avatar va usta ismi (bosilsa — usta profili), qo'ng'iroq.
/// Yopiq suhbat: yozish maydoni o'rniga izoh.
/// Vaqt va (o'zimizniki uchun) holat: 🕓 yuborilmoqda · ✓ yuborildi · ✓✓ o'qildi.
class _MessageMeta extends StatelessWidget {
  final ChatMessageEntity message;
  final String time;
  final TextStyle style;

  const _MessageMeta({required this.message, required this.time, required this.style});

  @override
  Widget build(BuildContext context) {
    if (message.kind != ChatMessageKind.me) return Text(time, style: style);
    final icon = switch (message.sendStatus) {
      ChatSendStatus.sending => Icons.schedule,
      ChatSendStatus.failed => Icons.error_outline,
      ChatSendStatus.sent => message.isRead ? Icons.done_all : Icons.done,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(time, style: style),
        const SizedBox(width: 4),
        Icon(icon, size: 13, color: style.color),
      ],
    );
  }
}

class _ChatClosedBar extends StatelessWidget {
  final String text;

  const _ChatClosedBar({required this.text});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 14),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: c.textSecondary),
          ),
        ),
      ),
    );
  }
}

class _ChatHeader extends StatelessWidget implements PreferredSizeWidget {
  final String orderNumber;
  final ChatThreadEntity? thread;

  const _ChatHeader({required this.orderNumber, required this.thread});

  @override
  Size get preferredSize => const Size.fromHeight(58);

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final t = thread;
    Widget circle(String icon, Color bg, Color fg, VoidCallback? onTap) => Material(
          color: bg,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Center(child: AppSvgIcon(icon, size: 20, color: fg)),
            ),
          ),
        );

    return Material(
      color: Theme.of(context).appBarTheme.backgroundColor ?? c.surfaceSecondary,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 58,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: Row(
              children: [
                GlassBackButton(onTap: () => context.pop()),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: t?.masterId == null
                        ? null
                        : () => context.push(AppRoutes.providerPath(t!.masterId!)),
                    child: Row(
                      children: [
                        ChatAvatar(initials: t?.initials ?? '', size: 40, imageUrl: t?.masterAvatar),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            t?.masterName ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              height: 18 / 15,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                circle(
                  context.appSvgs.calling,
                  c.success.withValues(alpha: 0.12),
                  c.success,
                  (t?.masterPhone ?? '').isEmpty
                      ? null
                      : () => sl<UrlLauncherService>().makePhoneCall(t!.masterPhone),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Xabarning kirish animatsiyasi (iMessage kabi): yuborilgan xabar o'ngdan,
/// kelgan xabar chapdan suzib chiqadi — biroz kattalashib va paydo bo'lib.
/// Tizim xabari — faqat paydo bo'ladi.
class _MessageEntrance extends StatefulWidget {
  final bool animate;
  final ChatMessageKind kind;
  final Widget child;

  const _MessageEntrance({
    super.key,
    required this.animate,
    required this.kind,
    required this.child,
  });

  @override
  State<_MessageEntrance> createState() => _MessageEntranceState();
}

class _MessageEntranceState extends State<_MessageEntrance>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 420),
      )..forward();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    // Animatsiyasiz xabar yoki tizimda "harakatni kamaytirish" yoqilgan.
    if (controller == null || MediaQuery.disableAnimationsOf(context)) return widget.child;

    final me = widget.kind == ChatMessageKind.me;
    final system = widget.kind == ChatMessageKind.system;
    final slide = CurvedAnimation(parent: controller, curve: Curves.easeOutCubic);
    final scale = CurvedAnimation(parent: controller, curve: Curves.easeOutBack);
    final fade = CurvedAnimation(parent: controller, curve: const Interval(0, 0.5, curve: Curves.easeOut));

    return AnimatedBuilder(
      animation: controller,
      child: widget.child,
      builder: (context, child) {
        // O'ngdan (yuborilgan) yoki chapdan (kelgan) 72 px masofadan.
        final dx = system ? 0.0 : (1 - slide.value) * (me ? 72 : -72);
        final s = system ? 1.0 : 0.82 + 0.18 * scale.value;
        return Opacity(
          opacity: fade.value.clamp(0, 1),
          child: Transform.translate(
            offset: Offset(dx, 0),
            child: Transform.scale(
              scale: s,
              alignment: me ? Alignment.bottomRight : Alignment.bottomLeft,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class _MessageView extends StatelessWidget {
  final ChatMessageEntity message;

  const _MessageView({required this.message});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final t = message.sentAt;
    final time = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

    if (message.kind == ChatMessageKind.system) {
      return Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: c.surfaceSecondary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            message.text,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c.textSecondary),
          ),
        ),
      );
    }

    final bubble = _bubble(context, time);
    if (message.sendStatus != ChatSendStatus.failed) return bubble;
    // Yuborilmagan xabar: bosilsa qayta yuboriladi.
    return GestureDetector(
      onTap: () => context.read<ChatBloc>().add(ChatMessageRetried(message.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Opacity(opacity: 0.6, child: bubble),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 14, color: c.danger),
              const SizedBox(width: 4),
              Text(
                context.s.chatSendFailed,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c.danger),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Rasm — to'liq ekranli ko'rish oynasida (xabardagi barcha rasmlar
  /// orasida surib), video — telefonning o'z pleyerida.
  void _openMedia(BuildContext context, List<ChatAttachment> media, ChatAttachment tapped) {
    if (tapped.isVideo) {
      if (tapped.isNetwork) sl<UrlLauncherService>().launchDefault(tapped.path);
      return;
    }
    final photos = [
      for (final a in media)
        if (!a.isVideo) a.path,
    ];
    final index = photos.indexOf(tapped.path);
    PhotoViewerPage.open(context, photos: photos, initialIndex: index < 0 ? 0 : index);
  }

  Widget _bubble(BuildContext context, String time) {
    final c = context.color;
    final me = message.kind == ChatMessageKind.me;
    final media = message.attachments;
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(16),
      topRight: const Radius.circular(16),
      bottomLeft: Radius.circular(me ? 16 : 4),
      bottomRight: Radius.circular(me ? 4 : 16),
    );
    final timeStyle = TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w500,
      color: me ? AppColors.cFFFFFF.withValues(alpha: 0.8) : c.hint,
    );

    if (media.isNotEmpty) {
      // Rasm/video xabari: 74×74 muqovalar, ostida izoh va vaqt (dizayn 5.9).
      return Align(
        alignment: me ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 258),
          child: Container(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
            decoration: BoxDecoration(
              color: me ? c.primary : c.surfaceSecondary,
              borderRadius: radius,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final a in media)
                      // Bosilsa — rasm to'liq ekranda, video — tizim pleyerida.
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _openMedia(context, media, a),
                        child: ChatMediaTile(attachment: a),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (message.text.isNotEmpty) ...[
                        Text(
                          message.text,
                          style: TextStyle(
                            fontSize: 14,
                            height: 20 / 14,
                            color: me ? AppColors.cFFFFFF : c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                      _MessageMeta(message: message, time: time, style: timeStyle),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Align(
      alignment: me ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 258),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: me ? c.primary : c.surfaceSecondary,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(me ? 16 : 4),
              bottomRight: Radius.circular(me ? 4 : 16),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message.text,
                style: TextStyle(
                  fontSize: 14,
                  height: 20 / 14,
                  color: me ? AppColors.cFFFFFF : c.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              _MessageMeta(message: message, time: time, style: timeStyle),
            ],
          ),
        ),
      ),
    );
  }
}


/// Bolasini klaviatura balandligicha yuqoriga ko'taradi (`Scaffold`
/// `bottomNavigationBar` ni o'zi ko'tarmaydi).
class _KeyboardLift extends StatelessWidget {
  final Widget child;

  const _KeyboardLift({required this.child});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: child,
      );
}
