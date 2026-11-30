import 'package:flutter/services.dart';

import '../../../../src.dart';

/// Pastki menyu (dizayn: `BottomNav`) — suzib turuvchi yumaloq panel va
/// markazda ko'tarilgan ⚡ Tezkor tugmasi:
/// Bosh sahifa · Xizmatlar · ⚡ Tezkor · Buyurtmalar · Profil.
///
/// `Scaffold(extendBody: true)` bilan ishlatiladi — kontent panel ortidan
/// ko'rinib turadi, FAB esa panel ustidan 16px chiqib turadi.
class JobbankBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const JobbankBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  /// FAB panel ustidan qancha chiqib turadi.
  static const double fabOverflow = 16;
  static const double _barHeight = 64;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final colors = context.color;
    final isDark = context.isDarkMode;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    // Dizaynda panel ostida 18px (home indicator joyi) qoladi.
    final bottomGap = safeBottom > 0 ? (safeBottom - 16).clamp(10.0, 40.0) : 12.0;

    return SizedBox(
      height: fabOverflow + 6 + _barHeight + bottomGap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Fon (kontent panel ostidan ko'rinmasligi uchun).
          Positioned.fill(
            top: fabOverflow,
            child: ColoredBox(color: colors.background),
          ),
          Positioned(
            left: 12,
            right: 12,
            top: fabOverflow + 6,
            height: _barHeight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: colors.border),
                boxShadow: [
                  // Figma: yorug' — #0F1729 8% / 4%, tungi — qora 32% / 20%.
                  BoxShadow(
                    color: isDark
                        ? AppColors.c000000.withValues(alpha: 0.32)
                        : AppColors.c0F1729.withValues(alpha: 0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: isDark
                        ? AppColors.c000000.withValues(alpha: 0.20)
                        : AppColors.c0F1729.withValues(alpha: 0.04),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                children: [
                  _NavItem(
                    icon: context.appSvgs.home,
                    activeIcon: context.appSvgs.homeBold,
                    label: s.home,
                    selected: currentIndex == 0,
                    onTap: () => onTap(0),
                  ),
                  _NavItem(
                    icon: context.appSvgs.category,
                    activeIcon: context.appSvgs.categoryBold,
                    label: s.services,
                    selected: currentIndex == 1,
                    onTap: () => onTap(1),
                  ),
                  _NavItem(
                    label: s.quick,
                    selected: currentIndex == 2,
                    onTap: () => onTap(2),
                  ),
                  _NavItem(
                    icon: context.appSvgs.document,
                    activeIcon: context.appSvgs.document,
                    label: s.orders,
                    selected: currentIndex == 3,
                    onTap: () => onTap(3),
                  ),
                  _NavItem(
                    icon: context.appSvgs.profile,
                    activeIcon: context.appSvgs.profileBold,
                    label: s.profile,
                    selected: currentIndex == 4,
                    onTap: () => onTap(4),
                  ),
                ],
              ),
            ),
          ),
          // Markazdagi ⚡ Tezkor tugmasi.
          // Figma `Quick FAB`: 56 px doira + tashqi 4 px halqa (jami 64).
          Positioned(
            top: -4,
            left: 0,
            right: 0,
            child: Center(
              child: _QuickFab(onTap: () => onTap(2)),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  /// `null` — markazdagi Tezkor joyi (ikonka o'rnida bo'sh joy, FAB ustida turadi).
  final String? icon;
  final String? activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    this.icon,
    this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    final color = selected ? colors.primary : colors.textSecondary;
    final iconPath = selected ? activeIcon : icon;
    return Expanded(
      child: Pressable(
        scale: 0.9,
        child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          // Boshqa bo'limga o'tishda yengil tebranish.
          if (!selected) HapticFeedback.selectionClick();
          onTap();
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 48,
              height: 28,
              decoration: BoxDecoration(
                color: selected && iconPath != null
                    ? AppColors.c2563EB.withValues(alpha: 0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: iconPath == null
                  ? null
                  : AppSvgIcon(iconPath, color: color, size: 22),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.appTextTheme.navLabel.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

/// Gradientli dumaloq ⚡ tugma (56×56, oq 4px hoshiya).
class _QuickFab extends StatelessWidget {
  final VoidCallback onTap;

  const _QuickFab({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    return Pressable(
      scale: 0.92,
      child: GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        width: 64,
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: const Alignment(-0.71, -0.71),
            end: const Alignment(0.71, 0.71),
            colors: context.isDarkMode
                ? const [AppColors.c3B82F6, AppColors.c1E40AF]
                : const [AppColors.c60A5FA, AppColors.c1D4ED8],
          ),
          border: Border.all(color: colors.background, width: 4),
          boxShadow: [
            BoxShadow(
              color: AppColors.c2563EB.withValues(alpha: 0.32),
              blurRadius: 18,
              spreadRadius: -2,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: AppSvgIcon(context.appSvgs.quickBolt, color: AppColors.cFFFFFF, size: 26),
      ),
      ),
    );
  }
}
