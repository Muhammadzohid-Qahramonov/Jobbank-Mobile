import '../../../../src.dart';

/// Bosh sahifaning yuqori qismi (dizayn 1.1, `Content` 0..209):
/// logo + "Uy xizmatlari platformasi", 🔔 va til tugmalari, shahar tanlash,
/// sarlavha, usta rasmi va 3 ta afzallik chipi.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final headline = context.appTextTheme.headlineLarge.copyWith(height: 28 / 22);

    return SizedBox(
      height: 209,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Usta rasmi (o'ng tomonda, sarlavha yonida).
          Positioned(
            right: -2,
            top: 58,
            width: 180,
            height: 129,
            child: Image.asset(context.appPngs.heroMaster, fit: BoxFit.cover),
          ),
          // Logo va brend ("Job" + ko'k "bank").
          Positioned(
            left: 16,
            top: 4,
            child: SvgPicture.asset(context.appPngs.logoMark, width: 40, height: 40),
          ),
          Positioned(
            left: 64,
            top: 0,
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'Job'),
                  TextSpan(text: 'bank', style: TextStyle(color: c.primary)),
                ],
              ),
              style: context.appTextTheme.headlineLarge.copyWith(fontSize: 24, height: 29 / 24),
            ),
          ),
          Positioned(
            left: 65,
            top: 30,
            child: Text(
              s.tagline,
              style: context.appTextTheme.labelMedium.copyWith(color: c.primaryDark),
            ),
          ),
          // 🔔
          const Positioned(
            right: 16,
            top: 2, // 44px — logotip (4..44) bilan bir chiziqda
            child: _BellButton(),
          ),
          // Shahar.
          Positioned(
            left: 16,
            top: 58,
            // Bosilganda (▾) — manzillar; tanlangani asosiy bo'ladi.
            child: _CityPill(onTap: () => DefaultAddressPicker.show(context)),
          ),
          // Sarlavha: "Uyingiz uchun ishonchli xizmatlar".
          Positioned(
            left: 16,
            top: 104,
            right: 150,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: s.heroTitle),
                  TextSpan(text: s.heroTitleAccent, style: TextStyle(color: c.primary)),
                ],
              ),
              style: headline,
            ),
          ),
          // Afzalliklar.
          Positioned(
            left: 16,
            right: 12,
            top: 186,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                children: [
                  _FeatureChip(icon: context.appSvgs.lightning, label: s.featureFast),
                  const SizedBox(width: 5),
                  _FeatureChip(icon: context.appSvgs.shieldDoneBold, label: s.featureVerified),
                  const SizedBox(width: 5),
                  _FeatureChip(icon: context.appSvgs.starBold, label: s.featureWarranty),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Yarim shaffof "shisha" tugma (🔔, til) — 36px balandlik.
class _GlassPill extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final double? width;
  final double height;

  const _GlassPill({
    required this.child,
    required this.onTap,
    this.width,
    this.height = 36,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    // Liquid Glass kapsula (sahifa bilan birga aylanadi — blur'siz).
    return Pressable(
      scale: 0.94,
      child: GestureDetector(
        onTap: onTap,
        child: GlassSurface(
          borderRadius: BorderRadius.circular(height / 2),
          tint: isDark ? null : AppColors.cFFFFFF,
          opacity: isDark ? 0.55 : 0.45,
          blur: 0,
          shadow: false,
          child: SizedBox(
            height: height,
            width: width,
            child: Center(widthFactor: width == null ? 1 : null, child: child),
          ),
        ),
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton();

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return BlocBuilder<NotificationsBloc, NotificationsState>(
      buildWhen: (a, b) => a.unreadCount != b.unreadCount,
      // Kattalashtirilgan: 44×44, ikonka 22 (bosish oson).
      builder: (context, state) {
        final count = state.unreadCount;
        // Belgi shisha doiradan TASHQARIDA (doira ichini kesadi — ichida
        // bo'lsa son ko'rinmay qolardi): doiraning o'ng yuqori chetida.
        return Stack(
          clipBehavior: Clip.none,
          children: [
            _GlassPill(
              width: 44,
              height: 44,
              onTap: () => context.push(AppRoutes.notifications),
              child: AppSvgIcon(context.appSvgs.notification, size: 22, color: c.textPrimary),
            ),
            if (count > 0)
              // Dizayn 1.1: qizil belgi, oq 2px chegara, soni bilan.
              Positioned(
                right: -5,
                top: -5,
                child: IgnorePointer(
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    height: 20,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.danger,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: c.surface, width: 2),
                    ),
                    child: Text(
                      count > 99 ? '99+' : '$count',
                      style: const TextStyle(
                        fontSize: 10.5,
                        height: 1,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cFFFFFF,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CityPill extends StatelessWidget {
  final VoidCallback onTap;

  const _CityPill({required this.onTap});

  /// "Toshkent, Chilonzor tumani, 9-kvartal" → "Chilonzor tumani, 9-kvartal".
  static String _short(String address) {
    final parts = address.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    if (parts.length > 1 && RegExp(r'^(Toshkent|Tashkent|Ташкент|Тошкент)', caseSensitive: false).hasMatch(parts.first)) {
      parts.removeAt(0);
    }
    return parts.isEmpty ? address : parts.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 32,
        padding: const EdgeInsets.only(left: 10, right: 12),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.c1F3B8A.withValues(alpha: context.isDarkMode ? 0.24 : 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSvgIcon(context.appSvgs.location, size: 16, color: c.primary),
            const SizedBox(width: 6),
            // Joylashuv — foydalanuvchining asosiy manzili (kirgan bo'lsa
            // profildagi `my_address`). Yuklanguncha "Yuklanmoqda...".
            BlocBuilder<AddressesBloc, AddressesState>(
              buildWhen: (a, b) =>
                  a.loaded != b.loaded || a.defaultAddress != b.defaultAddress,
              builder: (context, state) {
                final address = state.defaultAddress?.address.trim();
                final text = !state.loaded
                    ? context.s.loading
                    : (address == null || address.isEmpty)
                        ? context.s.cityTashkent
                        : _short(address);
                return ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 150),
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.appTextTheme.labelLarge.copyWith(
                      fontSize: 13,
                      color: state.loaded ? null : c.textSecondary,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(width: 6),
            AppSvgIcon(context.appSvgs.chevronDown, size: 14, color: c.textPrimary),
          ],
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final String icon;
  final String label;

  const _FeatureChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Container(
      padding: const EdgeInsets.fromLTRB(7, 5, 9, 5),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.c1F3B8A.withValues(alpha: context.isDarkMode ? 0.18 : 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSvgIcon(icon, size: 12, color: c.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bosh sahifadagi qidiruv maydoni (bosilganda qidiruv sahifasi ochiladi).
class HomeSearchBar extends StatelessWidget {
  final VoidCallback onTap;
  final VoidCallback onFilter;

  const HomeSearchBar({super.key, required this.onTap, required this.onFilter});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    // Liquid Glass qidiruv paneli (sahifa bilan birga aylanadi — blur'siz).
    return GestureDetector(
      onTap: onTap,
      child: GlassSurface(
        borderRadius: BorderRadius.circular(23),
        opacity: context.isDarkMode ? 0.7 : 0.78,
        blur: 0,
        padding: const EdgeInsets.only(left: 16, right: 6),
        child: SizedBox(
          height: 46,
          child: Row(
          children: [
            AppSvgIcon(context.appSvgs.search, size: 20, color: c.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.s.homeSearchHint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: c.hint,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            GestureDetector(
              onTap: onFilter,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: c.primaryLight, shape: BoxShape.circle),
                child: AppSvgIcon(context.appSvgs.filter, size: 18, color: c.primary),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }
}

/// "Tezkor xizmat — 5 daqiqada yaqin ustani toping" banneri.
class QuickServiceBanner extends StatelessWidget {
  final VoidCallback onTap;

  const QuickServiceBanner({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    const white = AppColors.cFFFFFF;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 86,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: context.isDarkMode
                ? const [AppColors.c1D4ED8, AppColors.c3B82F6]
                : const [AppColors.c2563EB, AppColors.c3B82F6],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.c2563EB.withValues(alpha: 0.28),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -4,
              top: -40,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  color: white.withValues(alpha: 0.06),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.only(left: 14, right: 16),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: white.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                        border: Border.all(color: white.withValues(alpha: 0.35)),
                      ),
                      child: AppSvgIcon(context.appSvgs.lightning, size: 18, color: white),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.quickServiceTitle,
                            style: context.appTextTheme.headlineMedium.copyWith(color: white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.quickServiceText,
                            style: TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: 12.5,
                              height: 16 / 12.5,
                              fontWeight: FontWeight.w500,
                              color: white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Text('⏱️', style: TextStyle(fontSize: 42, height: 1)),
                    const SizedBox(width: 26),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(color: white, shape: BoxShape.circle),
                      child: AppSvgIcon(
                        context.appSvgs.arrowRight,
                        size: 16,
                        color: AppColors.c2563EB,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bo'lim sarlavhasi: "Asosiy xizmatlar ……… Barchasi ›".
class HomeSectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const HomeSectionHeader({super.key, required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: SizedBox(
        height: 26,
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.appTextTheme.headlineMedium,
              ),
            ),
            if (action != null)
              GestureDetector(
                onTap: onAction,
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    Text(
                      action!,
                      style: context.appTextTheme.labelLarge.copyWith(
                        fontSize: 13,
                        color: c.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    AppSvgIcon(context.appSvgs.arrowRight, size: 16, color: c.primary),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Fotosuratli kategoriya kartasi (114×116): rasm, ikonka nishoni va nom.
class HomeCategoryCard extends StatelessWidget {
  final String label;
  final String photo;
  final String icon;
  final VoidCallback onTap;

  const HomeCategoryCard({
    super.key,
    required this.label,
    required this.photo,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final radius = BorderRadius.circular(16);
    return Container(
      height: 136,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: context.isDarkMode
                ? Colors.black.withValues(alpha: 0.30)
                : AppColors.c1F3B8A.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
          BoxShadow(
            color: context.isDarkMode
                ? Colors.black.withValues(alpha: 0.35)
                : AppColors.c1F3B8A.withValues(alpha: 0.12),
            blurRadius: 24,
            spreadRadius: -4,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 80,
            child: Image.asset(photo, fit: BoxFit.cover),
          ),
          Positioned(
            left: 8,
            top: 64,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: c.surface,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.c1F3B8A.withValues(alpha: 0.12),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: AppSvgIcon(icon, size: 16, color: c.primary),
            ),
          ),
          Positioned(
            left: 10,
            right: 4,
            top: 100,
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.appTextTheme.labelLarge.copyWith(fontSize: 13, height: 16 / 13),
            ),
          ),
          // On tap effekti: bosilganda karta rangi biroz o'zgaradi (highlight)
          // va to'lqin (ripple) yoyiladi. Rasm ustida ham ko'rinishi uchun
          // eng yuqori qatlamda.
          Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                borderRadius: radius,
                highlightColor: c.primary.withValues(alpha: context.isDarkMode ? 0.16 : 0.10),
                splashColor: c.primary.withValues(alpha: context.isDarkMode ? 0.20 : 0.14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
