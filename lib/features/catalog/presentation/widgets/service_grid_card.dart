import '../../../../src.dart';

/// 2 ustunli grid kartasi (dizayn: `ServiceGridCard`):
/// rasm (kategoriya belgisi va ♡ bilan) → nom → usta → narx → "Buyurtma qilish".
///
/// Usta biriktirilmagan xizmat (`!service.isAvailable`) — "Hozircha mavjud
/// emas" holati: rasm xira, "Hozircha usta yo'q" va "Xabar berish" tugmasi.
class ServiceGridCard extends StatelessWidget {
  final ServiceEntity service;

  /// Usta profilida o'z xizmatlari ko'rsatilganda ham usta qatori ko'rinadi
  /// (dizayn 2.4), lekin uni o'chirib qo'yish mumkin.
  final bool showProvider;

  const ServiceGridCard({
    super.key,
    required this.service,
    this.showProvider = true,
  });

  static const double _padding = 8;
  static const double _border = 1;
  static const double _gap = 8;
  static const double _imageRatio = 127 / 155; // rasm balandligi / kengligi
  static const double _titleHeight = 38; // 2 qator (14/19)
  static const double _providerHeight = 18;
  static const double _priceHeight = 34; // narx (20) + birlik (14)
  static const double _buttonHeight = 36;

  static double _bodyHeight(bool showProvider) =>
      _gap + _titleHeight + (showProvider ? _gap + _providerHeight : 0) + _gap +
      _priceHeight + _gap + _buttonHeight + _padding;

  /// 2 ustunli grid sozlamasi — karta balandligi ekran kengligiga moslanadi.
  static SliverGridDelegate delegate(
    double maxWidth, {
    double spacing = 12,
    double horizontalPadding = 16,
    bool showProvider = true,
  }) {
    final itemWidth = (maxWidth - horizontalPadding * 2 - spacing) / 2;
    final innerWidth = itemWidth - _border * 2 - _padding * 2;
    final imageHeight = innerWidth * _imageRatio;
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisSpacing: spacing,
      crossAxisSpacing: spacing,
      mainAxisExtent: _border * 2 + _padding + imageHeight + _bodyHeight(showProvider),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final colors = context.color;
    final lang = context.lang;
    final radius = context.radius.card;
    final provider = service.provider;
    final available = service.isAvailable;
    final unit = PriceLabel.unitOf(context, service.priceType);

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: radius,
        border: Border.all(color: colors.border, width: _border),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: () => context.push(AppRoutes.serviceDetail, extra: service),
          child: Padding(
            padding: const EdgeInsets.all(_padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ---------- Rasm ----------
                // Expanded: qolgan joyni egallaydi — karta balandligi
                // (delegate'dagi hisob) bilan har doim aniq mos keladi.
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Opacity(
                          // Foto bo'lsa to'liq ko'rinadi (dizayn 2.1); 3D ikonka — xira.
                          opacity: available || (service.image ?? '').isNotEmpty ? 1 : 0.35,
                          child: ServiceImage(
                            service: service,
                            borderRadius: context.radius.button,
                            background: available ? null : colors.surfaceSecondary,
                          ),
                        ),
                      ),
                      if (service.category != null)
                        Positioned(
                          left: 6,
                          bottom: 6,
                          right: 40,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: _OverlayPill(
                              radius: context.radius.small,
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                              child: Text(
                                service.category!.titleOf(lang),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.appTextTheme.labelSmall.copyWith(
                                  color: AppColors.cFFFFFF,
                                  height: 14 / 11,
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (!available)
                        Positioned.fill(
                          child: Center(
                            child: _OverlayPill(
                              radius: BorderRadius.circular(20),
                              padding: const EdgeInsets.fromLTRB(8, 5, 10, 5),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AppSvgIcon(context.appSvgs.timeCircle,
                                      size: 12, color: AppColors.cFFFFFF),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      s.notAvailable,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: AppTextStyles.fontFamily,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.cFFFFFF,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: FavoriteButton(service: service, size: 30),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: _gap),

                // ---------- Nomi ----------
                SizedBox(
                  height: _titleHeight,
                  child: Text(
                    service.titleOf(lang),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.appTextTheme.titleSmall.copyWith(
                      height: 19 / 14,
                      color: available ? colors.textPrimary : colors.textSecondary,
                    ),
                  ),
                ),

                // ---------- Usta ----------
                if (showProvider) ...[
                  const SizedBox(height: _gap),
                  SizedBox(
                    height: _providerHeight,
                    // Usta yo'q — sariq fonli nishon: matn to'q (o'qiladigan) va
                    // to'liq ko'rinadi (joy tor bo'lsa kesilmaydi, kichrayadi).
                    child: !available
                        ? _NoMasterBadge(text: s.noMasterYet)
                        : Row(
                            children: [
                              ProviderAvatar(provider: provider!, size: 18),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  provider.fullName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.appTextTheme.caption.copyWith(height: 16 / 12),
                                ),
                              ),
                              if (provider.isVerified) ...[
                                const SizedBox(width: 6),
                                AppSvgIcon(context.appSvgs.verified,
                                  size: 14,
                                  tint: false,
                                ),
                              ],
                            ],
                          ),
                  ),
                ],
                const SizedBox(height: _gap),

                // ---------- Narx ----------
                SizedBox(
                  height: _priceHeight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        formatApproxSum(service.price, currency: s.sum),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.appTextTheme.price.copyWith(
                          fontSize: 15,
                          height: 20 / 15,
                          color: available ? colors.primary : colors.hint,
                        ),
                      ),
                      if (unit.isNotEmpty)
                        Text(
                          unit,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.appTextTheme.labelSmall.copyWith(height: 14 / 11),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: _gap),

                // ---------- Buyurtma qilish / Xabar berish ----------
                if (available)
                  AppButton.tonal(
                    label: s.bookNow,
                    icon: context.appSvgs.calendar,
                    height: _buttonHeight,
                    expand: true,
                    onPressed: () => context.push(AppRoutes.serviceOrder, extra: service),
                  )
                else
                  AppButton(
                    label: s.notifyMe,
                    icon: context.appSvgs.notification,
                    variant: AppButtonVariant.neutral,
                    height: _buttonHeight,
                    expand: true,
                    // Serverga obuna (usta bo'shaganda bildirishnoma).
                    onPressed: () => notifyWhenServiceAvailable(context, service),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Rasm ustidagi to'q shaffof belgi (`imageOverlay`).
class _OverlayPill extends StatelessWidget {
  final Widget child;
  final BorderRadius radius;
  final EdgeInsets padding;

  const _OverlayPill({required this.child, required this.radius, required this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(color: context.color.imageOverlay, borderRadius: radius),
      child: child,
    );
  }
}

/// "Hozircha mutaxassis yo'q": sariq fonli nishon, to'q sariq matn.
class _NoMasterBadge extends StatelessWidget {
  final String text;

  const _NoMasterBadge({required this.text});

  @override
  Widget build(BuildContext context) {
    final warning = context.color.warning;
    // Yorug' rejimda och sariq oq fonda o'qilmaydi — to'qroq ohang.
    final fg = context.isDarkMode ? warning : Color.lerp(warning, AppColors.c000000, 0.45)!;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: warning.withValues(alpha: context.isDarkMode ? 0.20 : 0.16),
          borderRadius: BorderRadius.circular(6),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppSvgIcon(context.appSvgs.infoBold, size: 12, color: fg),
              const SizedBox(width: 4),
              Text(
                text,
                maxLines: 1,
                style: context.appTextTheme.labelMedium.copyWith(
                  color: fg,
                  fontSize: 11,
                  height: 18 / 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
