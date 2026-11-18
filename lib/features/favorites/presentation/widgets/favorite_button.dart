import '../../../../src.dart';

/// ♡ tugmasi. [filled] = true — rasm ustida doira fonda (kartalarda),
/// false — oddiy ikon (AppBar'da).
class FavoriteButton extends StatelessWidget {
  final ServiceEntity service;
  final bool filled;

  /// Doira o'lchami ([filled] rejimida). Dizayn: 30px doira, 18px yurak.
  final double size;

  const FavoriteButton({
    super.key,
    required this.service,
    this.filled = true,
    this.size = 38,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavoritesBloc, FavoritesState>(
      buildWhen: (a, b) =>
          a.contains(service.id) != b.contains(service.id),
      builder: (context, state) {
        final isFavorite = state.contains(service.id);
        final icon = AppSvgIcon(
          isFavorite ? context.appSvgs.heartBold : context.appSvgs.heart,
          color: isFavorite ? context.color.favorite : context.color.textPrimary,
          size: filled ? size * 0.6 : 22,
        );

        Future<void> onTap() async {
          // Mehmon: avval tizimga kirish kerak.
          if (!context.read<AuthBloc>().state.isAuthenticated) {
            final s = context.s;
            final login = await AppConfirmSheet.show(
              context,
              title: s.favoritesLoginTitle,
              message: s.favoritesLoginMessage,
              confirmLabel: s.login,
              destructive: false,
            );
            if (login && context.mounted) context.push(AppRoutes.login);
            return;
          }
          if (!context.mounted) return;
          // ♡ darhol o'zgaradi; xato bo'lsa qaytadi va xabar chiqadi (main.dart).
          context.read<FavoritesBloc>().add(FavoriteToggled(service));
        }

        if (!filled) {
          return IconButton(icon: icon, onPressed: onTap);
        }
        return GestureDetector(
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: AppColors.cFFFFFF,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.c000000.withValues(alpha: 0.12),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: AppSvgIcon(
              isFavorite ? context.appSvgs.heartBold : context.appSvgs.heart,
              color: isFavorite ? context.color.favorite : AppColors.c111827,
              size: size * 0.6,
            ),
          ),
        );
      },
    );
  }
}
