import '../../../../src.dart';

/// Usta avatari: rasm bo'lsa rasm, bo'lmasa ism bosh harfi.
class ProviderAvatar extends StatelessWidget {
  final ProviderEntity provider;
  final double size;
  final bool showVerified;

  const ProviderAvatar({
    super.key,
    required this.provider,
    this.size = 52,
    this.showVerified = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    final initial =
        provider.fullName.trim().isEmpty ? '?' : provider.fullName.trim()[0].toUpperCase();
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: size / 2,
            backgroundColor: colors.primaryLight,
            backgroundImage: provider.hasAvatar
                ? avatarImage(context, CachedNetworkImageProvider(provider.avatarUrl), size)
                : null,
            child: provider.hasAvatar
                ? null
                : Text(
                    initial,
                    style: context.appTextTheme.headlineMedium.copyWith(
                      color: colors.primary,
                      // Dizayn: 88 → 28, 52 → 20, 30 → 12, 18 → 9.
                      fontSize: size >= 80 ? size * 0.32 : (size <= 24 ? size * 0.5 : size * 0.39),
                      fontWeight: size <= 24 ? FontWeight.w500 : FontWeight.w700,
                    ),
                  ),
          ),
          if (showVerified && provider.isVerified)
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(color: colors.surface, shape: BoxShape.circle),
                child: AppSvgIcon(context.appSvgs.verified,
                  size: size * 0.32,
                  tint: false,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// ★★★★☆ — yulduzlar (yarim baho yaxlitlanadi).
class RatingStars extends StatelessWidget {
  final double rating;
  final double size;

  const RatingStars({super.key, required this.rating, this.size = 14});

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    final rounded = rating.round();
    final filled = rounded < 0 ? 0 : (rounded > 5 ? 5 : rounded);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++)
          Padding(
            padding: const EdgeInsets.only(right: 1),
            child: AppSvgIcon(
              context.appSvgs.starBold,
              size: size,
              color: i < filled ? colors.warning : colors.border,
            ),
          ),
      ],
    );
  }
}
