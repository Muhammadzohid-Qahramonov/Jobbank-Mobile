import '../../../../src.dart';

/// AI yordamchi chat oynasi (pastdan ochiladi, navigatsiya ustidan).
class AssistantChatSheet extends StatelessWidget {
  const AssistantChatSheet({super.key});

  static Future<void> show(BuildContext context) {
    final greeting = context.s.aiGreeting;
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BlocProvider(
        create: (_) => sl<AssistantChatBloc>()..add(AssistantChatStarted(greeting)),
        child: const AssistantChatSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: context.h * 0.75,
        child: const _ChatView(),
      ),
    );
  }
}

class _ChatView extends StatefulWidget {
  const _ChatView();

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send([String? preset]) {
    final text = (preset ?? _input.text).trim();
    if (text.isEmpty) return;
    context.read<AssistantChatBloc>().add(
          AssistantMessageSent(text: text, lang: context.lang),
        );
    _input.clear();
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

  /// Sheet yopilgach root router orqali navigatsiya.
  void _navigate(String location, {bool go = false}) {
    Navigator.of(context).pop();
    final router = sl<AppRouter>().router;
    go ? router.go(location) : router.push(location);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final colors = context.color;

    return Column(
      children: [
        // Sarlavha
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(
            children: [
              const AssistantAvatar(size: 44, showOnline: false),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.aiAssistant, style: context.textTheme.titleMedium),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: colors.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(s.aiOnline, style: context.textTheme.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(),
        // Xabarlar
        Expanded(
          child: BlocConsumer<AssistantChatBloc, AssistantChatState>(
            listener: (_, __) => _scrollToEnd(),
            builder: (context, state) {
              return ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.all(16),
                itemCount: state.messages.length + (state.typing ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index >= state.messages.length) {
                    return const _TypingBubble();
                  }
                  final message = state.messages[index];
                  return _MessageBubble(
                    message: message,
                    onOpenCategory: message.categoryId == null
                        ? null
                        : () => _navigate(AppRoutes.categoryPath(message.categoryId!)),
                    onQuickOrder: message.suggestQuickOrder
                        ? () => _navigate(AppRoutes.quickOrder, go: true)
                        : null,
                  );
                },
              );
            },
          ),
        ),
        // Kiritish
        SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: TextField(
                      controller: _input,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(hintText: s.aiInputHint),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _send,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
                    child: AppSvgIcon(
                      context.appSvgs.sendBold,
                      size: 20,
                      color: context.color.onPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final AssistantMessage message;
  final VoidCallback? onOpenCategory;
  final VoidCallback? onQuickOrder;

  const _MessageBubble({
    required this.message,
    this.onOpenCategory,
    this.onQuickOrder,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final colors = context.color;
    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: context.w * 0.78),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isUser ? colors.primary : colors.primaryLight,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message.text,
              style: TextStyle(
                color: isUser ? context.color.onPrimary : colors.textPrimary,
                height: 1.35,
              ),
            ),
            if (onOpenCategory != null || onQuickOrder != null) ...[
              const SizedBox(height: 10),
              if (onOpenCategory != null)
                AppButton(label: s.services, height: 38, fontSize: 15, onPressed: onOpenCategory),
              if (onQuickOrder != null)
                AppButton(
                  label: s.quickTitle,
                  icon: context.appSvgs.lightning,
                  height: 38,
                  fontSize: 15,
                  onPressed: onQuickOrder,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: context.color.primaryLight,
          borderRadius: BorderRadius.circular(16),
        ),
        child: LoadingAnimationWidget.waveDots(
          color: context.color.primary,
          size: 24,
        ),
      ),
    );
  }
}
