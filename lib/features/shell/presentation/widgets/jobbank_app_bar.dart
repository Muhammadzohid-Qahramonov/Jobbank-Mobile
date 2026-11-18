import '../../../../src.dart';

/// Saytdagi header: logo, qidiruv (alohida sahifa) va bildirishnomalar tugmasi.
class JobbankAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// Berilsa logo o'rniga sarlavha ko'rsatiladi.
  final String? title;

  /// Sarlavhali rejimda o'ng tomondagi tugmalar (masalan "Barchasini o'qish").
  final List<Widget>? actions;

  /// Berilsa — chap tomonda ← tugmasi shu amalni bajaradi (masalan tab
  /// sahifasida SMS koddan formaga qaytish).
  final VoidCallback? onBack;

  const JobbankAppBar({super.key, this.title, this.actions, this.onBack});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      centerTitle: title != null,
      leading: onBack == null
          ? null
          : IconButton(
              icon: AppSvgIcon(context.appSvgs.arrowLeft),
              onPressed: onBack,
            ),
      title: title == null ? const JobbankLogo() : Text(title!),
      // Qidiruv va bildirishnomalar faqat bosh sahifada (logo rejimida).
      actions: title != null
          ? [...?actions, if (actions != null) const SizedBox(width: 4)]
          : [
              IconButton(
                tooltip: context.s.search,
                icon: AppSvgIcon(context.appSvgs.search),
                onPressed: () => context.push(AppRoutes.search),
              ),
              const NotificationButton(),
              const SizedBox(width: 4),
            ],
    );
  }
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
