import 'dart:io';

import '../../../../src.dart';

part 'profile_user_view.dart';

/// Pastki navigatsiyadagi "Profil" tabi (Figma v13).
///
/// * Kirgan foydalanuvchi (6.2, 6.2b) — `profile_user_view.dart`.
/// * Mehmon (6.1) — xuddi shu karkas (`HeaderGlow`), lekin profil
///   sarlavhasi (avatar / ism) ko'rsatilmaydi: "Hisobingizga kiring"
///   kartasi (Kirish / Ro'yxatdan o'tish), Ko'rinish · Ilova tili ·
///   AI yordamchi va ma'lumot bo'limlari.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final s = context.s;
    final ok = await AppConfirmSheet.show(
      context,
      title: s.logoutConfirm,
      message: s.logoutMessage,
      confirmLabel: s.logout,
    );
    if (ok && context.mounted) {
      context.read<AuthBloc>().add(const AuthLogoutRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (a, b) => a.isAuthenticated != b.isAuthenticated || a.user != b.user,
      builder: (context, state) {
        final user = state.isAuthenticated ? state.user : null;
        if (user != null) {
          return _UserProfileView(user: user, onLogout: () => _confirmLogout(context));
        }
        return const _GuestProfileView();
      },
    );
  }
}

/// Mehmon (Figma 6.1).
class _GuestProfileView extends StatelessWidget {
  const _GuestProfileView();

  @override
  Widget build(BuildContext context) {
    return const _ProfileGlowScaffold(
      children: [
        _GuestCard(),
        SizedBox(height: 14),
        _PreferencesMenuCard(),
        SizedBox(height: 14),
        _InfoMenuCard(),
        SizedBox(height: 14),
        _AppVersionText(),
      ],
    );
  }
}

/// `GuestCard`: ko'k gradient (r22), o'ng tomonda katta xira lucide-user-round,
/// oq doirada log-in ikonka, sarlavha + izoh va ikki tugma (h41–43, r14).
class _GuestCard extends StatelessWidget {
  const _GuestCard();

  @override
  Widget build(BuildContext context) {
    const white = AppColors.cFFFFFF;
    final s = context.s;
    final dark = context.isDarkMode;
    const radius = BorderRadius.all(Radius.circular(22));
    const buttonRadius = BorderRadius.all(Radius.circular(14));

    Widget button(String label, {required bool solid, required VoidCallback onTap}) {
      return Material(
        color: solid ? white : white.withValues(alpha: 0.16),
        shape: RoundedRectangleBorder(
          borderRadius: buttonRadius,
          side: solid ? BorderSide.none : BorderSide(color: white.withValues(alpha: 0.45)),
        ),
        child: InkWell(
          borderRadius: buttonRadius,
          onTap: onTap,
          child: SizedBox(
            height: 43,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: solid ? AppColors.c1D4ED8 : white,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [AppColors.c3B82F6, AppColors.c1E40AF]
              : const [AppColors.c3B82F6, AppColors.c1D4ED8],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.c1A4DCC.withValues(alpha: dark ? 0.30 : 0.22),
            blurRadius: 18,
            spreadRadius: -6,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            // Katta xira ikonka (120 px, o'ng yuqorida, qisman kesilgan).
            Positioned(
              right: -12,
              top: -6,
              child: AppSvgIcon(
                context.appSvgs.lucideUserRound,
                size: 120,
                color: white.withValues(alpha: 0.14),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: white.withValues(alpha: 0.22),
                          shape: BoxShape.circle,
                        ),
                        child: AppSvgIcon(context.appSvgs.lucideLogIn, size: 20, color: white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.guestLoginTitle,
                              style: const TextStyle(
                                fontFamily: AppTextStyles.fontFamily,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: white,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              s.guestLoginHint,
                              style: TextStyle(
                                fontFamily: AppTextStyles.fontFamily,
                                fontSize: 12,
                                height: 15 / 12,
                                fontWeight: FontWeight.w500,
                                color: white.withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: button(s.login,
                            solid: true, onTap: () => context.push(AppRoutes.login)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: button(s.register,
                            solid: false, onTap: () => context.push(AppRoutes.register)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
