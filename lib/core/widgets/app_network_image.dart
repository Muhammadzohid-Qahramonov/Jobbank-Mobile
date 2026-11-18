import '../../src.dart';

/// Placeholder va xato holati bilan tarmoq rasmi.
class AppNetworkImage extends StatelessWidget {
  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  /// Rasm bo'lmasa ko'rsatiladigan SVG. Berilmasa — `context.appSvgs.wrench`.
  final String? fallbackIcon;

  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.fallbackIcon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    final fallback = fallbackIcon ?? context.appSvgs.wrench;
    if (url.isEmpty) return _fallback(colors, fallback);
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      width: width,
      height: height,
      placeholder: (_, __) => Container(
        width: width,
        height: height,
        color: colors.primaryLight.withValues(alpha: 0.5),
      ),
      errorWidget: (_, __, ___) => _fallback(colors, fallback),
    );
  }

  Widget _fallback(AppThemeColors colors, String icon) => Container(
        width: width,
        height: height,
        color: colors.primaryLight,
        alignment: Alignment.center,
        child: AppSvgIcon(icon, color: colors.primary, size: 36),
      );
}
