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

  /// Yuborishdan oldin tanlangan rasm/videolar (dizayn 5.9c).
  List<ChatAttachment> _media = const [];

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send([String? text]) {
    final value = (text ?? _input.text).trim();
    // Tezkor javob (chip) — faqat matn; media esa input orqali yuboriladi.
    final media = text == null ? _media : const <ChatAttachment>[];
    if (value.isEmpty && media.isEmpty) return;
    context.read<ChatBloc>().add(ChatMessageSent(value, attachments: media));
    if (text == null) {
      _input.clear();
      setState(() => _media = const []);
    }
  }

  Future<void> _pickMedia() async {
    if (_media.length >= kChatMediaLimit) return;
    FocusScope.of(context).unfocus();
    final picked = await ChatMediaPickerSheet.show(context, initial: _media);
    if (picked != null && mounted) setState(() => _media = picked);
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final thread = context.select<ChatsBloc, ChatThreadEntity?>(
      (bloc) => bloc.state.threadOf(widget.orderNumber),
    );

    return Scaffold(
      appBar: _ChatHeader(orderNumber: widget.orderNumber, thread: thread),
      body: BlocConsumer<ChatBloc, ChatState>(
        listenWhen: (a, b) => a.messages.length != b.messages.length,
        listener: (context, state) => _scrollToEnd(),
        builder: (context, state) {
          if (state.status == RequestStatus.loading && state.messages.isEmpty) {
            return const ChatLoadingSkeleton();
          }
          final quick = [s.chatQuickThanks, s.chatQuickWhen, s.chatQuickAddress];
          return ListView(
            controller: _scroll,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            children: [
              for (final m in state.messages) ...[
                _MessageView(message: m),
                const SizedBox(height: 10),
              ],
              if (thread == null || thread.status != MyOrderStatus.completed)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final q in quick) AppChip(label: q, onTap: () => _send(q)),
                  ],
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: Container(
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
                    onRemove: (i) => setState(() => _media = [..._media]..removeAt(i)),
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
    );
  }
}

/// Sarlavha: ←, avatar va usta ismi (bosilsa — usta profili), qo'ng'iroq.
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
                circle(context.appSvgs.arrowLeft, c.surfaceSecondary, c.textPrimary,
                    () => context.pop()),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: t?.masterId == null
                        ? null
                        : () => context.push(AppRoutes.providerPath(t!.masterId!)),
                    child: Row(
                      children: [
                        ChatAvatar(initials: t?.initials ?? '', size: 40),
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
                  children: [for (final a in media) ChatMediaTile(attachment: a)],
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
                      Text(time, style: timeStyle),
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
              Text(
                time,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: me ? AppColors.cFFFFFF.withValues(alpha: 0.8) : c.hint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
