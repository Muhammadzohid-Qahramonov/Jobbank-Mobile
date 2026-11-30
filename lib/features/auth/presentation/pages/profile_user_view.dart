part of 'profile_page.dart';

/// Kirgan foydalanuvchi profili (Figma v12: 6.2, 6.2b).
///
/// * Tepada yumshoq ko'k nur (`HeaderGlow`), avatar (bosilsa — profilni
///   tahrirlash), ism va › (bosilsa — "Akkauntni almashtirish", 6.15),
///   telefon va "MIJOZ" belgisi.
/// * "Faol buyurtmalar" (soni) va "Tezkor ariza" ("Yuborish ›") kartalari.
/// * Menyu: Buyurtmalar tarixi · Manzillar · Sevimlilar; Ko'rinish ·
///   Ilova tili · AI yordamchi; Biz haqimizda · Foydalanish shartlari ·
///   Maxfiylik siyosati · Qo'llab-quvvatlash.
/// * Qizil "Chiqish" tugmasi va ilova versiyasi.
class _UserProfileView extends StatelessWidget {
  final UserEntity user;
  final VoidCallback onLogout;

  const _UserProfileView({required this.user, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final svgs = context.appSvgs;
    return _ProfileGlowScaffold(
      // Profil, faol buyurtmalar, manzillar va sevimlilar soni birga yangilanadi.
      onRefresh: () => Future.wait([
        refreshAndWait((done) => context.read<AuthBloc>().add(AuthRefreshed(done: done))),
        refreshAndWait((done) => context.read<MyOrdersBloc>().add(MyOrdersRefreshed(done: done))),
        refreshAndWait((done) => context.read<AddressesBloc>().add(AddressesStarted(done: done))),
        refreshAndWait((done) => context.read<FavoritesBloc>().add(FavoritesStarted(done: done))),
      ]),
      children: [
        _ProfileHeader(user: user),
        const SizedBox(height: 14),
        const _QuickCards(),
        const SizedBox(height: 14),
        _UserMenuCard(
          children: [
            _UserMenuTile(
              icon: svgs.lucideClipboardList,
              title: s.ordersHistory,
              onTap: () => context.go(AppRoutes.myOrders),
            ),
            BlocBuilder<AddressesBloc, AddressesState>(
              buildWhen: (a, b) => a.items.length != b.items.length,
              builder: (context, state) => _UserMenuTile(
                icon: svgs.lucideMap,
                title: s.addressesShort,
                count: state.items.length,
                onTap: () => context.push(AppRoutes.addresses),
              ),
            ),
            BlocBuilder<FavoritesBloc, FavoritesState>(
              buildWhen: (a, b) => a.count != b.count,
              builder: (context, fav) => _UserMenuTile(
                icon: svgs.lucideHeart,
                title: s.favorites,
                count: fav.count,
                onTap: () => context.push(AppRoutes.favorites),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const _PreferencesMenuCard(),
        const SizedBox(height: 14),
        const _InfoMenuCard(),
        const SizedBox(height: 14),
        _LogoutButton(onTap: onLogout),
        const SizedBox(height: 14),
        const _AppVersionText(),
      ],
    );
  }
}

/// Profil sahifalari karkasi (6.1, 6.2): `#EEF3FA` fon, tepada 340 px
/// yumshoq ko'k nur (`HeaderGlow`) va `Content` (pad 14/16/24/16).
class _ProfileGlowScaffold extends StatelessWidget {
  final List<Widget> children;

  /// Pastga tortib yangilash (faqat kirgan foydalanuvchi profilida).
  final Future<void> Function()? onRefresh;

  const _ProfileGlowScaffold({required this.children, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final dark = context.isDarkMode;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final list = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, 14, 16, 24 + bottomInset),
      children: children,
    );
    return Scaffold(
      backgroundColor: dark ? c.background : AppColors.cEEF3FA,
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 340,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: dark
                      ? [
                          AppColors.c1E3A8A.withValues(alpha: 0.75),
                          AppColors.c1E3A8A.withValues(alpha: 0),
                        ]
                      : [AppColors.cC7DBFB, AppColors.cEEF3FA.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: onRefresh == null
                ? list
                : AppRefresh(onRefresh: onRefresh!, child: list),
          ),
        ],
      ),
    );
  }
}

/// 64 px avatar doirasi: `primaryLight` fon, 3 px oq hoshiya va soya.
class _ProfileAvatarFrame extends StatelessWidget {
  final ImageProvider? image;
  final Widget? child;

  const _ProfileAvatarFrame({this.image, this.child});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final dark = context.isDarkMode;
    return Container(
      width: 64,
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c.primaryLight,
        border: Border.all(
          color: dark ? AppColors.cFFFFFF.withValues(alpha: 0.18) : AppColors.cFFFFFF,
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.c1F4099.withValues(alpha: dark ? 0.40 : 0.18),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
        image: image == null ? null : DecorationImage(image: image!, fit: BoxFit.cover),
      ),
      child: image != null ? null : child,
    );
  }
}

/// `MenuCard/Preferences`: Ko'rinish · Ilova tili · AI yordamchi.
class _PreferencesMenuCard extends StatelessWidget {
  const _PreferencesMenuCard();

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final svgs = context.appSvgs;
    return _UserMenuCard(
      children: [
        BlocBuilder<ThemeBloc, ThemeState>(
          builder: (context, theme) => _UserMenuTile(
            icon: context.isDarkMode ? svgs.lucideMoon : svgs.lucideSun,
            title: s.appearance,
            value: ThemeSheet.labelOf(context, theme.mode),
            onTap: () => ThemeSheet.show(context),
          ),
        ),
        _UserMenuTile(
          icon: svgs.lucideLanguages,
          title: s.appLanguage,
          value: LanguageSheet.labelOf(context.lang),
          onTap: () => LanguageSheet.show(context),
        ),
        BlocBuilder<AssistantVisibilityBloc, AssistantVisibilityState>(
          builder: (context, ai) {
            void toggle(bool value) =>
                context.read<AssistantVisibilityBloc>().add(AssistantVisibilityChanged(value));
            return _UserMenuTile(
              leading: Image.asset(context.appPngs.robot, width: 24, height: 24),
              title: s.aiAssistant,
              onTap: () => toggle(!ai.visible),
              trailing: Switch(value: ai.visible, onChanged: toggle),
            );
          },
        ),
      ],
    );
  }
}

/// `MenuCard/Info`: Biz haqimizda · Foydalanish shartlari · Maxfiylik
/// siyosati · Qo'llab-quvvatlash.
class _InfoMenuCard extends StatelessWidget {
  const _InfoMenuCard();

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final svgs = context.appSvgs;
    final urls = sl<UrlLauncherService>();
    return _UserMenuCard(
      children: [
        _UserMenuTile(
          icon: svgs.lucideUsers,
          title: s.about,
          onTap: () => context.push(AppRoutes.about),
        ),
        _UserMenuTile(
          icon: svgs.lucideFileText,
          title: s.terms,
          onTap: () => urls.launchInBrowser(AppConfig.termsUrl),
        ),
        _UserMenuTile(
          icon: svgs.lucideShieldCheck,
          title: s.privacyPolicy,
          // Server matni (`/public/pages/privacy`); bo'lmasa — saytdagi sahifa.
          onTap: () => StaticPage.open(
            context,
            slug: AppPages.privacy,
            title: s.privacyPolicy,
            fallbackUrl: AppConfig.privacyUrl,
          ),
        ),
        _UserMenuTile(
          icon: svgs.lucideHeadset,
          title: s.supportShort,
          onTap: () => urls.makePhoneCall(AppConfig.supportPhone),
        ),
      ],
    );
  }
}

/// `AppVersionWrap`: "Jobbank · Versiya 1.0.0 (12)".
class _AppVersionText extends StatelessWidget {
  const _AppVersionText();

  @override
  Widget build(BuildContext context) {
    return Text(
      context.s.appVersion(AppConstants.appVersion),
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: AppTextStyles.fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: context.color.hint,
      ),
    );
  }
}

/// Avatar (64), ism + ›, telefon va "MIJOZ" belgisi (Figma `ProfileHeader`).
class _ProfileHeader extends StatelessWidget {
  final UserEntity user;

  const _ProfileHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final path = sl<ProfileExtrasStore>().read().avatarPath;
    final localAvatar = path != null && File(path).existsSync() ? path : null;
    final ImageProvider? raw = localAvatar != null
        ? FileImage(File(localAvatar))
        : (user.hasAvatar ? CachedNetworkImageProvider(user.avatarUrl) : null);
    // Kamera fotosi (4000 px) 64 px doirada — avatar o'lchamida dekodlanadi.
    final image = raw == null ? null : avatarImage(context, raw, 64);

    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 0, 4, 4),
      child: Row(
        children: [
          // Avatar — profilni tahrirlash.
          GestureDetector(
            onTap: () => context.push(AppRoutes.editProfile),
            child: _ProfileAvatarFrame(
              image: image,
              child: Text(
                user.initials,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: c.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Ism va › — akkauntni almashtirish (6.15).
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => AccountSwitchSheet.show(context, current: user),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          user.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppTextStyles.fontFamily,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      AppSvgIcon(context.appSvgs.lucideChevronRight, size: 20, color: c.hint),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          PhoneUtils.pretty(user.phone),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppTextStyles.fontFamily,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: c.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: c.primaryLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          // Kirill yozuvida ham o'giriladi (katta harfli so'z qisqartma deb qolmaydi).
                          s.roleClient.toUpperCase(),
                          style: TextStyle(
                            fontFamily: AppTextStyles.fontFamily,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: c.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Faol buyurtmalar" va "Tezkor ariza" kartalari (Figma `QuickCards`).
class _QuickCards extends StatelessWidget {
  const _QuickCards();

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final svgs = context.appSvgs;
    final dark = context.isDarkMode;
    return SizedBox(
      height: 96,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: BlocBuilder<MyOrdersBloc, MyOrdersState>(
              buildWhen: (a, b) => a.active.length != b.active.length,
              builder: (context, orders) => _QuickCard(
                colors: dark
                    ? const [AppColors.c3B82F6, AppColors.c1E40AF]
                    : const [AppColors.c3B82F6, AppColors.c1D4ED8],
                icon: svgs.lucideClipboardList,
                bigIconSize: 84,
                bigIconRight: -24,
                bigIconBottom: -26,
                bigIconAlpha: 0.18,
                title: s.activeOrders,
                onTap: () => context.go(AppRoutes.myOrders),
                body: Text(
                  '${orders.active.length}',
                  style: const TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 30,
                    height: 37 / 30,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cFFFFFF,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _QuickCard(
              colors: dark
                  ? const [AppColors.c38BDF8, AppColors.c2563EB]
                  : const [AppColors.c4AA8F8, AppColors.c93CDFC],
              icon: svgs.lucideZap,
              bigIconSize: 88,
              bigIconRight: -22,
              bigIconBottom: -20,
              bigIconAlpha: 0.30,
              title: s.quickRequest,
              onTap: () => context.push(AppRoutes.quickOrder),
              body: Container(
                padding: const EdgeInsets.fromLTRB(14, 7, 10, 7),
                decoration: BoxDecoration(
                  color: AppColors.cFFFFFF,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      s.send,
                      style: const TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.c0F172A,
                      ),
                    ),
                    const SizedBox(width: 4),
                    AppSvgIcon(svgs.lucideChevronRight, size: 16, color: AppColors.c0F172A),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  final List<Color> colors;
  final String icon;
  final double bigIconSize;
  final double bigIconRight;
  final double bigIconBottom;
  final double bigIconAlpha;
  final String title;
  final Widget body;
  final VoidCallback onTap;

  const _QuickCard({
    required this.colors,
    required this.icon,
    required this.bigIconSize,
    required this.bigIconRight,
    required this.bigIconBottom,
    required this.bigIconAlpha,
    required this.title,
    required this.body,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const white = AppColors.cFFFFFF;
    const radius = BorderRadius.all(Radius.circular(22));
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.c1A4DCC.withValues(alpha: context.isDarkMode ? 0.30 : 0.22),
            blurRadius: 18,
            spreadRadius: -6,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              // Katta xira ikonka (o'ng pastda, qisman kesilgan).
              Positioned(
                right: bigIconRight,
                bottom: bigIconBottom,
                child: AppSvgIcon(
                  icon,
                  size: bigIconSize,
                  color: white.withValues(alpha: bigIconAlpha),
                ),
              ),
              Positioned(
                left: 14,
                top: 14,
                child: Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: white.withValues(alpha: 0.22),
                    shape: BoxShape.circle,
                  ),
                  child: AppSvgIcon(icon, size: 16, color: white),
                ),
              ),
              Positioned(
                left: 50,
                right: 8,
                top: 20,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: white,
                  ),
                ),
              ),
              Positioned(left: 14, top: 50, child: body),
            ],
          ),
        ),
      ),
    );
  }
}

/// Oq menyu kartasi: r24, yumshoq soya (tunda — hoshiya).
class _UserMenuCard extends StatelessWidget {
  final List<Widget> children;

  const _UserMenuCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final dark = context.isDarkMode;
    const radius = BorderRadius.all(Radius.circular(24));
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: radius,
        border: dark ? Border.all(color: c.border) : null,
        boxShadow: dark
            ? null
            : [
                BoxShadow(
                  color: AppColors.c0F1F4D.withValues(alpha: 0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0)
                  Padding(
                    padding: const EdgeInsets.only(left: 58),
                    child: Divider(height: 1, thickness: 1, color: c.border),
                  ),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Menyu qatori: ko'k lucide ikonka (24), 16/600 sarlavha, o'ngda son
/// (doira), qiymat (kulrang pill) yoki boshqa widget va ›.
class _UserMenuTile extends StatelessWidget {
  final String? icon;
  final Widget? leading;
  final String title;
  final int? count;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _UserMenuTile({
    this.icon,
    this.leading,
    required this.title,
    this.count,
    this.value,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 13, 16, 13),
          child: Row(
            children: [
              SizedBox(
                width: 26,
                height: 26,
                child: Center(
                  child: leading ?? AppSvgIcon(icon!, size: 24, color: c.primary),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
              ),
              if (trailing != null)
                trailing!
              else ...[
                if (count != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: c.surfaceSecondary, shape: BoxShape.circle),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ],
                if (value != null) ...[
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 170),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: c.surfaceSecondary,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        value!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 8),
                AppSvgIcon(context.appSvgs.lucideChevronRight, size: 20, color: c.hint),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Qizil "Chiqish" tugmasi (Figma `LogoutButton`): 52 px, r20.
class _LogoutButton extends StatelessWidget {
  final VoidCallback onTap;

  const _LogoutButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final dark = context.isDarkMode;
    const radius = BorderRadius.all(Radius.circular(20));
    return Material(
      color: dark ? c.danger.withValues(alpha: 0.12) : AppColors.cFDECEC,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppSvgIcon(context.appSvgs.lucideLogOut, size: 20, color: c.danger),
              const SizedBox(width: 8),
              Text(
                context.s.logout,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: c.danger,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
