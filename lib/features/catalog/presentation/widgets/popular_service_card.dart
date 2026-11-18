import '../../../../src.dart';

/// "Ommabop xizmatlar" elementi: 1:1 kartada kategoriyaning 3D ikonkasi,
/// ostida nomi.
class PopularServiceCard extends StatelessWidget {
  final CategoryEntity item;
  final double size;
  final bool selected;
  final VoidCallback onTap;

  const PopularServiceCard({
    super.key,
    required this.item,
    required this.size,
    required this.onTap,
    this.selected = false,
  });

  /// Karta ostidagi nom uchun joy (2 qator).
  static const double labelHeight = 34;
  static const double labelGap = 6;

  static double heightFor(double size) => size + labelGap + labelHeight;

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    final radius = context.radius.card;
    final image = Image.asset(
      CategoryVisuals.pngOf(context, item),
      fit: BoxFit.contain,
    );

    return SizedBox(
      width: size,
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: selected ? colors.primaryLight : colors.surface,
              borderRadius: radius,
              border: Border.all(
                color: selected ? colors.primary : colors.border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: radius,
                onTap: onTap,
                child: Padding(
                  padding: EdgeInsets.all(size * 0.16),
                  child: image,
                ),
              ),
            ),
          ),
          const SizedBox(height: labelGap),
          SizedBox(
            height: labelHeight,
            child: Text(
              item.titleOf(context.lang),
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: context.appTextTheme.caption.copyWith(
                color: selected ? colors.primary : colors.textPrimary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
