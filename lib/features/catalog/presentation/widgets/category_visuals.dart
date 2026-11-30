import '../../../../src.dart';

/// Kategoriya → 3D ikonka. Backend kategoriya `slug`'i bo'yicha tanlanadi,
/// yangi (noma'lum) kategoriyalar uchun umumiy 🧰 ikonka.
abstract class CategoryVisuals {
  static String pngOf(BuildContext context, CategoryEntity? category) {
    final pngs = context.appPngs;
    final slug = category?.slug ?? '';
    if (slug.contains('santex')) return pngs.plumbing;
    if (slug.contains('elektr')) return pngs.electrical;
    if (slug.contains('maishiy') || slug.contains('texnika') || slug.contains('konditsioner')) {
      return pngs.appliances;
    }
    if (slug.contains('tozala')) return pngs.cleaning;
    if (slug.contains('dezinf')) return pngs.disinfection;
    if (slug.contains('tamir') || slug.contains('remont')) return pngs.homeRepair;
    return pngs.defaultService;
  }
}

/// Xizmat rasmi. Rasm bo'lmasa yoki yuklanmasa — kategoriyaning 3D ikonkasi.
class ServiceImage extends StatelessWidget {
  final ServiceEntity service;
  final BorderRadius? borderRadius;

  /// 3D ikonka ortidagi fon (standart — `primaryLight`).
  final Color? background;

  const ServiceImage({
    super.key,
    required this.service,
    this.borderRadius,
    this.background,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    Widget fallback() => ColoredBox(
          color: background ?? colors.primaryLight,
          child: FractionallySizedBox(
            widthFactor: 0.42,
            heightFactor: 0.5,
            child: Image.asset(
              CategoryVisuals.pngOf(context, service.category),
              fit: BoxFit.contain,
            ),
          ),
        );

    final path = service.image ?? '';
    final url = service.imageUrl;
    final image = path.startsWith('assets/')
        // Statik rejim: ilova ichidagi foto.
        ? Image.asset(path, fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback())
        : url.isEmpty
        ? fallback()
        // Karta o'lchamida dekodlanadi (to'liq o'lchamdagi rasm gridni qotiradi).
        : LayoutBuilder(
            builder: (context, constraints) => CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              memCacheWidth: imageDecodeWidth(context, constraints: constraints),
              fadeInDuration: const Duration(milliseconds: 200),
              placeholder: (_, __) => ColoredBox(color: colors.surfaceSecondary),
              errorWidget: (_, __, ___) => fallback(),
            ),
          );
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: SizedBox.expand(child: image),
    );
  }
}
