import 'package:flutter/services.dart';

import '../../../../src.dart';

/// Liquid Glass navigation bar (iOS 26 uslubi): panel shisha (ortidan
/// o'tayotgan kontent xiralashadi), "orqaga" tugmasi — shisha doira, o'ngdagi
/// tugmalar — bitta shisha kapsulada.
///
/// Kontent panel ortidan o'tishi uchun sahifada
/// `Scaffold(extendBodyBehindAppBar: true)` va ro'yxatning yuqori
/// bo'shlig'iga [JobbankAppBar.topInset] qo'shiladi (scroll bo'lmaydigan
/// holatlar — [BelowAppBar] ichida).
class JobbankAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// Berilsa logo o'rniga sarlavha ko'rsatiladi.
  final String? title;

  /// Sarlavhali rejimda o'ng tomondagi tugmalar (masalan "Barchasini o'qish").
  final List<Widget>? actions;

  /// Berilsa — chap tomonda ← tugmasi shu amalni bajaradi (masalan tab
  /// sahifasida SMS koddan formaga qaytish).
  final VoidCallback? onBack;

  const JobbankAppBar({super.key, this.title, this.actions, this.onBack});

  /// Panel egallagan balandlik (status bar + panel): kontent shu masofadan
  /// boshlanadi. Sahifaning `context`i bilan ham, body ichidagi `context`
  /// (BlocBuilder, LayoutBuilder) bilan ham bir xil qiymat beradi:
  ///
  /// * Scaffold tashqarisida `padding.top` = status bar, shuning uchun
  ///   status bar + [kToolbarHeight] olinadi;
  /// * appBar'li Scaffold body ichida esa Flutter yuqori `padding` va
  ///   `viewPadding`ni nolga tushiradi (`MediaQuery.removePadding`), keyin
  ///   `extendBodyBehindAppBar` `padding.top`ga panelning to'liq
  ///   balandligini yozadi — shu qiymat olinadi. (Faqat `viewPadding`ga
  ///   tayanilsa, body ichida status bar balandligi yo'qolib, birinchi
  ///   element panel ostida qolardi.)
  static double topInset(BuildContext context) {
    final padding = MediaQuery.paddingOf(context).top;
    final view = MediaQuery.viewPaddingOf(context).top;
    return padding > view ? padding : padding + kToolbarHeight;
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final route = ModalRoute.of(context);
    final canPop = onBack != null || (route?.impliesAppBarDismissal ?? false);
    final items = title != null
        ? [...?actions]
        : <Widget>[
            IconButton(
              tooltip: context.s.search,
              icon: AppSvgIcon(context.appSvgs.search),
              onPressed: () => context.push(AppRoutes.search),
            ),
            // Qidiruv va bildirishnomalar faqat bosh sahifada (logo rejimida).
            const NotificationButton(),
          ];

    return AppBar(
      centerTitle: title != null,
      // Shisha fon flexibleSpace'da; AppBar'ning o'z rangi va soyasi yo'q.
      backgroundColor: AppColors.transparent,
      surfaceTintColor: AppColors.transparent,
      shadowColor: AppColors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      flexibleSpace: _GlassBarBackground(dividerColor: c.border),
      // Fon shaffof bo'lgani uchun status bar ikonkalari rangini Flutter
      // o'zi to'g'ri aniqlay olmaydi — mavzuga qarab aniq beriladi.
      systemOverlayStyle: (context.isDarkMode
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: AppColors.transparent),
      leadingWidth: canPop ? 60 : null,
      leading: !canPop
          ? null
          : Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Center(
                child: GlassBackButton(onTap: onBack),
              ),
            ),
      title: title == null ? const JobbankLogo() : Text(title!),
      actions: items.isEmpty
          ? null
          : [
              Center(
                child: GlassSurface(
                  borderRadius: BorderRadius.circular(22),
                  opacity: context.isDarkMode ? 0.45 : 0.55,
                  blur: 0,
                  shadow: false,
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: SizedBox(
                    height: 44,
                    child: Row(mainAxisSize: MainAxisSize.min, children: items),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
    );
  }
}

/// Panel foni: blur + yarim shaffof rang, pastda ingichka chiziq.
class _GlassBarBackground extends StatelessWidget {
  final Color dividerColor;

  const _GlassBarBackground({required this.dividerColor});

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      opacity: context.isDarkMode ? 0.55 : 0.62,
      blur: 20,
      shadow: false,
      rim: false,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: dividerColor.withValues(alpha: 0.6), width: 0.5),
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

/// Shisha doira tugma (← orqaga).
/// Ilova bo'ylab yagona "orqaga" tugmasi: 44 px shisha doira, bir xil
/// shaffoflik (AppBar, chat sarlavhasi, qidiruv, xarita). Boshqa joyda
/// o'zicha orqaga tugmasi yasalmaydi — shu ishlatiladi.
class GlassBackButton extends StatelessWidget {
  /// Bo'lmasa — `Navigator.maybePop`.
  final VoidCallback? onTap;

  const GlassBackButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    final icon = context.appSvgs.arrowLeft;
    return Tooltip(
      message: MaterialLocalizations.of(context).backButtonTooltip,
      child: Pressable(
        scale: 0.9,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap ?? () => Navigator.maybePop(context),
          child: GlassSurface(
            circle: true,
            opacity: context.isDarkMode ? 0.45 : 0.55,
            blur: 0,
            shadow: false,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: AppSvgIcon(icon, size: 22, color: context.color.textPrimary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// AppBar ortiga o'tmaydigan kontent (yuklanish, bo'sh holat, xato,
/// qotirilgan sarlavha) — panel ostidan boshlanadi.
/// `Scaffold(extendBodyBehindAppBar: true)` bilan ishlatiladi.
class BelowAppBar extends StatelessWidget {
  final Widget child;

  const BelowAppBar({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: JobbankAppBar.topInset(context)),
        child: child,
      );
}

class JobbankLogo extends StatelessWidget {
  const JobbankLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [context.color.logoGradientStart, context.color.primary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
          ),
          child: AppSvgIcon(context.appSvgs.locationBold, color: context.color.onPrimary, size: 20),
        ),
        const SizedBox(width: 8),
        Text(
          'Jobbank',
          style: context.appTextTheme.headlineMedium.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}
