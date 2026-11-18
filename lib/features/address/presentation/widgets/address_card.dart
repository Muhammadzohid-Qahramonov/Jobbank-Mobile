import '../../../../src.dart';

enum AddressMenuAction { edit, makeDefault, delete }

/// Manzil nomiga qarab ikonka: Uy → 🏠, Ish → 💼, boshqalar → 📍.
String addressIconOf(BuildContext context, AddressEntity address) {
  final t = address.title.toLowerCase();
  if (t == 'uy' || t.contains('дом') || t.contains('home')) return context.appSvgs.home;
  if (t == 'ish' || t.contains('работ') || t.contains('work')) return context.appSvgs.bag;
  return context.appSvgs.location;
}

/// "Mening manzillarim" ro'yxatidagi karta (dizayn 7.1): ikonka, nom va
/// "Asosiy" belgisi, manzil, tafsilotlar. O'ng yuqoridagi ⋯ tugmasi amallar
/// menyusini ochadi (7.1b): Tahrirlash / Asosiy qilish / O'chirish.
/// Asosiy manzil ko'k hoshiya bilan ajralib turadi.
class AddressCard extends StatelessWidget {
  final AddressEntity address;
  final VoidCallback onTap;
  final ValueChanged<AddressMenuAction>? onMenu;
  final bool selected;

  const AddressCard({
    super.key,
    required this.address,
    required this.onTap,
    this.onMenu,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final details = AddressTexts.details(context, address).replaceAll(', ', ' · ');
    final comment = (address.comment ?? '').trim();
    final highlighted = selected || address.isDefault;

    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: context.radius.card,
        side: BorderSide(
          color: highlighted ? c.primary : c.border,
          width: highlighted ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: c.primary.withValues(alpha: 0.12),
                      borderRadius: context.radius.iconButton,
                    ),
                    child: AppSvgIcon(addressIconOf(context, address), size: 22, color: c.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                address.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.titleSmall,
                              ),
                            ),
                            if (address.isDefault) ...[
                              const SizedBox(width: 8),
                              const AddressDefaultBadge(),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          address.address,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodySmall?.copyWith(color: c.textPrimary),
                        ),
                        if (details.isNotEmpty || comment.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            [if (details.isNotEmpty) details, if (comment.isNotEmpty) comment]
                                .join(' · '),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.appTextTheme.labelSmall.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (onMenu != null)
                    _AddressMenuButton(address: address, onSelected: onMenu!),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ⋯ tugmasi va uning ochiladigan menyusi (Figma 7.1b): 216 px kenglik,
/// 46 px qatorlar, ikonka 20 + matn 14.5/500, O'chirish — qizil.
class _AddressMenuButton extends StatelessWidget {
  final AddressEntity address;
  final ValueChanged<AddressMenuAction> onSelected;

  const _AddressMenuButton({required this.address, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;

    PopupMenuItem<AddressMenuAction> item(
      AddressMenuAction value,
      String icon,
      String label, {
      bool danger = false,
    }) =>
        PopupMenuItem<AddressMenuAction>(
          value: value,
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              AppSvgIcon(icon, size: 20, color: danger ? c.danger : c.textSecondary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    color: danger ? c.danger : c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        );

    return SizedBox(
      width: 34,
      height: 34,
      child: PopupMenuButton<AddressMenuAction>(
        tooltip: s.addressActions,
        padding: EdgeInsets.zero,
        position: PopupMenuPosition.under,
        offset: const Offset(0, 2),
        color: c.surface,
        surfaceTintColor: AppColors.transparent,
        elevation: 8,
        constraints: const BoxConstraints.tightFor(width: 216),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: c.border),
        ),
        shadowColor: AppColors.c0F1733.withValues(alpha: 0.18),
        icon: AppSvgIcon(context.appSvgs.moreCircle, size: 22, color: c.hint),
        onSelected: onSelected,
        itemBuilder: (_) => [
          item(AddressMenuAction.edit, context.appSvgs.edit, s.edit),
          if (!address.isDefault)
            item(AddressMenuAction.makeDefault, context.appSvgs.home, s.makeDefaultShort),
          const PopupMenuDivider(height: 1),
          item(AddressMenuAction.delete, context.appSvgs.delete, s.delete, danger: true),
        ],
      ),
    );
  }
}
