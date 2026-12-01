import 'dart:io';

import 'package:flutter/services.dart';

import '../../../../src.dart';

/// Splash (dizayn 0.1–0.4): logo, yuklanish, internet yo'q holati va
/// majburiy yangilanish. Yuklanish paytida sessiya tekshiriladi: token
/// saqlangan bo'lsa `GET /user/profile` so'raladi (AuthBloc). Tayyor
/// bo'lgach — tanishtiruv yoki bosh sahifa. Chiqishdan keyin ham shu
/// sahifaga qaytiladi.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  final _phase = SplashPhaseCubit();
  SplashPhase get _state => _phase.state;

  late final AnimationController _dots =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();
  late final AnimationController _progress =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _phase.close();
    _dots.dispose();
    _progress.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    _phase.set(SplashPhase.intro);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    if (!await _hasInternet()) {
      if (mounted) _phase.set(SplashPhase.offline);
      return;
    }
    if (!mounted) return;
    _phase.set(SplashPhase.loading);

    // Sessiyani tekshirish: login qilingan bo'lsa foydalanuvchi serverdan
    // olinadi. Natija va yuklanish animatsiyasi birga kutiladi.
    final auth = context.read<AuthBloc>();
    final sessionChecked = auth.stream
        .firstWhere((state) => state.status != AuthStatus.unknown)
        .timeout(const Duration(seconds: 15), onTimeout: () => auth.state);
    auth.add(const AuthCheckRequested());

    _progress.reset();
    await Future.wait<void>([
      _progress.forward(),
      sessionChecked,
      // Minimal versiya, kontaktlar va havolalar (`GET /public/app-config`).
      AppConfig.load(sl<Dio>()).timeout(const Duration(seconds: 8), onTimeout: () {}),
    ]);
    if (!mounted) return;

    if (await _needsUpdate()) {
      if (mounted) await ForceUpdateSheet.show(context);
      return;
    }
    if (!mounted) return;
    final seen = sl<AppLaunchStore>().onboardingSeen;
    context.go(seen ? AppRoutes.home : AppRoutes.onboarding);
  }

  /// Avval DNS (tez), o'xshamasa — serverning o'zi (`app-config`). Sekin
  /// tarmoqda DNS 4 soniyadan oshib ketsa ham ilova "internet yo'q" demasin.
  Future<bool> _hasInternet() async {
    try {
      final result = await InternetAddress.lookup('jobbank.uz')
          .timeout(const Duration(seconds: 4));
      if (result.isNotEmpty && result.first.rawAddress.isNotEmpty) return true;
    } catch (_) {}
    await AppConfig.load(sl<Dio>()).timeout(const Duration(seconds: 10), onTimeout: () {});
    return AppConfig.loaded;
  }

  /// `app-config`: `force_update` yoki joriy versiya `min_version` dan past.
  Future<bool> _needsUpdate() async => AppConfig.needsUpdate(AppConstants.appVersionShort);

  @override
  Widget build(BuildContext context) => BlocBuilder<SplashPhaseCubit, SplashPhase>(
        bloc: _phase,
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: context.isDarkMode ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SplashBackground(
          child: Stack(
            children: [
              const Center(child: SplashBrand()),
              Positioned(
                left: 0,
                right: 0,
                bottom: MediaQuery.paddingOf(context).bottom + 34,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_state == SplashPhase.offline)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                        child: _OfflineCard(onRetry: _start),
                      )
                    else ...[
                      SizedBox(
                        height: 40,
                        child: _state == SplashPhase.loading
                            ? _ProgressLoader(animation: _progress)
                            : _DotsLoader(animation: _dots),
                      ),
                      const SizedBox(height: 60),
                      Text(
                        s.versionLabel(AppConstants.appVersionShort),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: c.hint,
                        ),
                      ),
                    ],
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

/// Gradient fon va ikki dekorativ doira (0.1).
class SplashBackground extends StatelessWidget {
  final Widget child;

  const SplashBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final isDark = context.isDarkMode;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: isDark ? const [0, 0.5, 1] : const [0, 0.45, 1],
          colors: isDark
              ? const [AppColors.c15305F, AppColors.c0C1530, AppColors.c0A0F1C]
              : const [AppColors.cC9DCFA, AppColors.cE8F0FD, AppColors.cF5F8FE],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: -120,
            top: -90,
            child: _circle(320, c.primary.withValues(alpha: isDark ? 0.10 : 0.06)),
          ),
          Positioned(
            right: -140,
            bottom: -16,
            child: _circle(300, c.primary.withValues(alpha: isDark ? 0.10 : 0.05)),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }

  Widget _circle(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

/// Ilova belgisi (112) + "Jobbank" + "Uy xizmatlari platformasi".
class SplashBrand extends StatelessWidget {
  const SplashBrand({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 112,
          height: 112,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: c.primary.withValues(alpha: 0.30),
                blurRadius: 36,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: SvgPicture.asset(context.appPngs.logoMark, width: 112, height: 112),
        ),
        const SizedBox(height: 26),
        Text.rich(
          TextSpan(
            text: 'Job',
            children: [TextSpan(text: 'bank', style: TextStyle(color: c.primary))],
          ),
          style: TextStyle(
            fontSize: 38,
            height: 46 / 38,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.76,
            color: c.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          context.s.tagline,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: c.textSecondary),
        ),
      ],
    );
  }
}

/// Uchta nuqta (0.1).
class _DotsLoader extends StatelessWidget {
  final Animation<double> animation;

  const _DotsLoader({required this.animation});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final active = (animation.value * 3).floor() % 3;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: c.primary.withValues(
                    alpha: const [1.0, 0.55, 0.25][(i - active) % 3],
                  ),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Progress chizig'i + "Ma'lumotlar yuklanmoqda…" (0.2).
class _ProgressLoader extends StatelessWidget {
  final Animation<double> animation;

  const _ProgressLoader({required this.animation});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 160,
          height: 4,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: AnimatedBuilder(
              animation: animation,
              builder: (context, _) => LinearProgressIndicator(
                value: animation.value,
                minHeight: 4,
                backgroundColor: c.primary.withValues(alpha: 0.15),
                color: c.primary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          context.s.loadingData,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.textSecondary),
        ),
      ],
    );
  }
}

/// "Internet aloqasi yo'q" kartasi (0.3).
class _OfflineCard extends StatelessWidget {
  final VoidCallback onRetry;

  const _OfflineCard({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F1733).withValues(alpha: 0.12),
            blurRadius: 28,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.danger.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: AppSvgIcon(context.appSvgs.wifiOff, size: 26, color: c.danger),
          ),
          const SizedBox(height: 12),
          Text(
            s.noInternetTitle,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.textPrimary),
          ),
          const SizedBox(height: 12),
          Text(
            s.noInternetHint,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: c.textSecondary),
          ),
          const SizedBox(height: 12),
          AppButton(
            label: s.retry,
            icon: context.appSvgs.refresh,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

/// "Yangi versiya mavjud" (0.4) — yopib bo'lmaydigan pastki oyna.
abstract final class ForceUpdateSheet {
  static Future<void> show(BuildContext context, {String version = '1.1.0'}) {
    return showGlassSheet<void>(
      context: context,
      useRootNavigator: true,
      isDismissible: false,
      enableDrag: false,
      showDragHandle: true,
      barrierColor: const Color(0xFF0A0F1F).withValues(alpha: 0.45),
      builder: (sheetContext) {
        final s = sheetContext.s;
        final c = sheetContext.color;
        return PopScope(
          canPop: false,
          child: SafeArea(
            minimum: const EdgeInsets.only(bottom: 34),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: AppSvgIcon(sheetContext.appSvgs.refresh, size: 30, color: c.primary),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s.newVersionTitle,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s.newVersionText(version),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, height: 19 / 13, color: c.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: s.update,
                    onPressed: () => sl<UrlLauncherService>().launchInBrowser(
                      AppConfig.storeUrl,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s.updateRequired,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: c.hint,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
