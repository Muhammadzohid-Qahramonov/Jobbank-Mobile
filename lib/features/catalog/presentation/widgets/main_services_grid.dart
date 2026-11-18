import '../../../../src.dart';

/// 3×2 fotosuratli asosiy xizmatlar (`HomeCategoryCard`). Bosh sahifada va
/// qidiruvning bo'sh holatida (Figma 1.1, 1.3) ishlatiladi. Bosilganda shu
/// kategoriya xizmatlari ochiladi — kategoriya [categories] ichidan slug
/// bo'yicha topiladi, topilmasa "Xizmatlar" sahifasi ochiladi.
class MainServicesGrid extends StatelessWidget {
  final List<CategoryEntity> categories;
  final double spacing;
  final double runSpacing;

  const MainServicesGrid({
    super.key,
    required this.categories,
    this.spacing = 12,
    this.runSpacing = 10,
  });

  void _open(BuildContext context, String key) {
    CategoryEntity? category;
    for (final c in categories) {
      if (c.slug.contains(key)) {
        category = c;
        break;
      }
    }
    if (category == null) {
      context.go(AppRoutes.services);
    } else {
      context.push(AppRoutes.categoryPath(category.id), extra: category);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final svgs = context.appSvgs;
    final pngs = context.appPngs;
    final tiles = [
      (s.tilePlumbing, pngs.catPlumbing, svgs.pipe, 'santex'),
      (s.tileElectrical, pngs.catElectrical, svgs.lightning, 'elektr'),
      (s.tileAppliances, pngs.catAppliances, svgs.washer, 'maishiy'),
      (s.tileCleaning, pngs.catCleaning, svgs.spray, 'tozala'),
      (s.tileRepair, pngs.catRepair, svgs.roller, 'tamir'),
      (s.tileDisinfection, pngs.catDisinfection, svgs.shieldPlus, 'dezinf'),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - spacing * 2) / 3;
        return Wrap(
          spacing: spacing,
          runSpacing: runSpacing,
          children: [
            for (final t in tiles)
              SizedBox(
                width: width,
                child: HomeCategoryCard(
                  label: t.$1,
                  photo: t.$2,
                  icon: t.$3,
                  onTap: () => _open(context, t.$4),
                ),
              ),
          ],
        );
      },
    );
  }
}
