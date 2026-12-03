import '../../../../src.dart';

/// Buyurtmalarim app bar'idagi 💬 tugmasi — barcha suhbatlardagi o'qilmagan
/// xabarlar soni bilan (dizayn 5.1, `Messages`).
class ChatsButton extends StatelessWidget {
  const ChatsButton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return BlocBuilder<ChatsBloc, ChatsState>(
      buildWhen: (a, b) => a.unreadMessages != b.unreadMessages,
      builder: (context, state) {
        final count = state.unreadMessages;
        return IconButton(
          tooltip: context.s.messages,
          onPressed: () => context.push(AppRoutes.chats),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              AppSvgIcon(context.appSvgs.chat, size: 24, color: c.textPrimary),
              if (count > 0)
                Positioned(
                  left: 12,
                  top: -5,
                  // Ko'p xonali son ham sig'adi: doira → kapsula, 99 dan ko'pi "99+".
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 16),
                    height: 16,
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.danger,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: c.surfaceSecondary, width: 2),
                    ),
                    child: Text(
                      unreadBadgeLabel(count),
                      style: const TextStyle(
                        fontSize: 9,
                        height: 1,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cFFFFFF,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Badge matni: 1…99, ko'pi "99+".
String unreadBadgeLabel(int count) => count > 99 ? '99+' : '$count';

/// Suhbat holati: "Mutaxassis biriktirildi", "Ish boshlandi", "Bajarildi".
class ChatStatusChip extends StatelessWidget {
  final MyOrderStatus status;

  const ChatStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final color = status.colorOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.labelOf(context.s),
        style: TextStyle(fontSize: 10, height: 12 / 10, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}

/// Initsiallar bilan dumaloq avatar (52 — ro'yxatda, 40 — chat sarlavhasida).
class ChatAvatar extends StatelessWidget {
  final String initials;
  final double size;

  /// Usta rasmi (bo'lmasa yoki yuklanmasa — bosh harflar).
  final String? imageUrl;

  const ChatAvatar({super.key, required this.initials, this.size = 52, this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url == null || url.isEmpty) return _initials(context);
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        memCacheWidth: imageDecodeWidth(context, width: size, height: size),
        placeholder: (context, _) => _initials(context),
        errorWidget: (context, _, _) => _initials(context),
      ),
    );
  }

  Widget _initials(BuildContext context) {
    final c = context.color;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.primaryLight, shape: BoxShape.circle),
      child: Text(
        initials,
        style: TextStyle(
          fontSize: size >= 52 ? 16 : 15,
          fontWeight: FontWeight.w700,
          color: c.primary,
        ),
      ),
    );
  }
}
