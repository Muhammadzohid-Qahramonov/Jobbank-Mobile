import '../../../../src.dart';

/// Profil menyusi qatori (dizayn: `ProfileMenuTile`): 38px rangli ikonka
/// qutisi (duotone ikonka 22px), 16/500 sarlavha, o'ngda qiymat va ›.
class ProfileMenuTile extends StatelessWidget {
  final String? icon;

  /// [icon] o'rniga — masalan AI yordamchining 3D rasmi.
  final Widget? leading;
  final String title;
  final String? trailingText;

  /// Sarlavha ostidagi kichik matn (masalan, qo'llab-quvvatlash raqami).
  final String? subtitle;
  final VoidCallback? onTap;

  /// Ikonka va sarlavha rangi (standart — ko'k ikonka, qora matn).
  final Color? color;

  /// Ikonka rangi (sarlavha rangiga ta'sir qilmaydi).
  final Color? iconColor;

  /// Berilsa `trailingText` va strelka o'rniga ko'rsatiladi (masalan, Switch).
  final Widget? trailing;

  const ProfileMenuTile({
    super.key,
    this.icon,
    this.leading,
    required this.title,
    this.onTap,
    this.trailingText,
    this.subtitle,
    this.color,
    this.iconColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final tint = iconColor ?? color ?? c.primary;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                // Figma v10: rangli quti (kunduzi 12%, tunda 16%).
                color: tint.withValues(alpha: context.isDarkMode ? 0.16 : 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              alignment: Alignment.center,
              child: leading ?? AppSvgIcon(icon!, color: tint, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: context.textTheme.bodyLarge?.copyWith(
                      color: color ?? c.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(fontSize: 12, height: 16 / 12, color: c.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else ...[
              if (trailingText != null) ...[
                const SizedBox(width: 8),
                Text(trailingText!, style: context.textTheme.bodySmall),
              ],
              const SizedBox(width: 12),
              AppSvgIcon(context.appSvgs.duoChevron, size: 18, color: c.hint),
            ],
          ],
        ),
      ),
    );
  }
}

/// Profil menyusi kartasi: oq fon, hoshiya, qatorlar orasida chiziq.
class ProfileMenuCard extends StatelessWidget {
  final List<Widget> children;

  const ProfileMenuCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: context.radius.card,
        border: Border.all(color: c.border),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                // Chiziq matn boshidan boshlanadi (Figma: chapdan 66px).
                Padding(
                  padding: const EdgeInsets.only(left: 66),
                  child: Divider(height: 1, thickness: 1, color: c.border),
                ),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}
