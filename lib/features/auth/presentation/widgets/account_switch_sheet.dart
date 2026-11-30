import '../../../../src.dart';

/// "Akkauntni almashtirish" oynasi (Figma v12, 6.15): joriy akkaunt (ko'k
/// hoshiya, "Joriy" belgisi), shu qurilmada saqlangan boshqa akkauntlar
/// ([SavedAccountsStore], Hive) va "Boshqa akkaunt qo'shish" (uzuq-uzuq
/// hoshiya). Boshqa akkaunt bosilsa — unga o'tiladi; chapga surilsa —
/// ro'yxatdan olib tashlanadi.
abstract final class AccountSwitchSheet {
  static Future<void> show(BuildContext context, {required UserEntity current}) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        minimum: const EdgeInsets.only(bottom: 26),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SheetHeader(title: sheetContext.s.switchAccount, showClose: true),
              const SizedBox(height: 16),
              _AccountTile(user: current, current: true),
              _OtherAccounts(
                currentId: current.id,
                onSelect: (account) {
                  Navigator.of(sheetContext).pop();
                  context.read<AuthBloc>().add(AuthAccountSwitched(account.id));
                },
              ),
              const SizedBox(height: 10),
              _AddAccountTile(
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.login);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Saqlangan boshqa akkauntlar (joriydan tashqari).
class _OtherAccounts extends StatefulWidget {
  final int currentId;
  final ValueChanged<SavedAccount> onSelect;

  const _OtherAccounts({required this.currentId, required this.onSelect});

  @override
  State<_OtherAccounts> createState() => _OtherAccountsState();
}

class _OtherAccountsState extends State<_OtherAccounts> {
  final SavedAccountsStore _store = sl<SavedAccountsStore>();
  List<SavedAccount> _accounts = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await _store.all();
    if (!mounted) return;
    setState(() => _accounts = [for (final a in all) if (a.id != widget.currentId) a]);
  }

  Future<void> _remove(SavedAccount account) async {
    setState(() => _accounts = [for (final a in _accounts) if (a.id != account.id) a]);
    await _store.remove(account.id);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final account in _accounts) ...[
          const SizedBox(height: 10),
          Dismissible(
            key: ValueKey('account-${account.id}'),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => _remove(account),
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                color: c.danger.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: AppSvgIcon(context.appSvgs.delete, size: 22, color: c.danger),
            ),
            child: _AccountTile(
              user: account.asUser,
              current: false,
              onTap: () => widget.onSelect(account),
            ),
          ),
        ],
      ],
    );
  }
}

class _AccountTile extends StatelessWidget {
  final UserEntity user;
  final bool current;
  final VoidCallback? onTap;

  const _AccountTile({required this.user, required this.current, this.onTap});

  @override
  Widget build(BuildContext context) {
    final tile = _content(context);
    if (onTap == null) return tile;
    return GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: tile);
  }

  Widget _content(BuildContext context) {
    final s = context.s;
    final c = context.color;
    // Rasm: joriy akkaunt uchun profilda tanlangan mahalliy rasm, aks holda serverdagi.
    final localPath = current ? sl<ProfileExtrasStore>().read().avatarPath : null;
    final localAvatar =
        localPath != null && localPath.isNotEmpty && File(localPath).existsSync() ? localPath : null;
    final ImageProvider? raw = localAvatar != null
        ? FileImage(File(localAvatar))
        : (user.hasAvatar ? CachedNetworkImageProvider(user.avatarUrl) : null);
    final image = raw == null ? null : avatarImage(context, raw, 46);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: current ? c.primary.withValues(alpha: 0.08) : c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: current ? c.primary : c.border,
          width: current ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: current ? c.primary : c.primary.withValues(alpha: 0.16),
              shape: BoxShape.circle,
              image: image == null ? null : DecorationImage(image: image, fit: BoxFit.cover),
            ),
            child: image != null
                ? null
                : Text(
              user.initials,
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: current ? AppColors.cFFFFFF : c.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  PhoneUtils.pretty(user.phone),
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 13,
                    color: c.textSecondary,
                  ),
                ),
                if (current) ...[
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: c.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      s.currentAccount,
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: c.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Radio: tanlangan — ko'k doira ichida oq nuqta.
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: current ? c.primary : null,
              border: current ? null : Border.all(color: c.border, width: 2),
            ),
            child: current
                ? Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      color: AppColors.cFFFFFF,
                      shape: BoxShape.circle,
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

class _AddAccountTile extends StatelessWidget {
  final VoidCallback onTap;

  const _AddAccountTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: CustomPaint(
        foregroundPainter: DashedBorderPainter(color: c.primary, radius: 16, strokeWidth: 1.5),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: AppSvgIcon(context.appSvgs.lucideUserPlus, size: 22, color: c.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.addAnotherAccount,
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: c.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.addAnotherAccountHint,
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 12,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
