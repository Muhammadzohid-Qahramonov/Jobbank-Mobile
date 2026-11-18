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

        void onTap() {
          context.read<FavoritesBloc>().add(FavoriteToggled(service));
          isFavorite
              ? AppToast.info(context, context.s.removedFromFavorites)
              : AppToast.success(context, context.s.addedToFavorites);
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
