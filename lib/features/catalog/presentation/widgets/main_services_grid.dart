import '../../../../src.dart';

/// 3×2 fotosuratli asosiy xizmatlar (`HomeCategoryCard`). Bosh sahifada va
/// qidiruvning bo'sh holatida (Figma 1.1, 1.3) ishlatiladi. Bosilganda shu
/// kategoriya xizmatlari ochiladi — kategoriya [categories] ichidan slug
/// bo'yicha topiladi, topilmasa "Xizmatlar" sahifasi ochiladi.
class MainServicesGrid extends StatelessWidget {
  /// Ma'lum kategoriyalar (bo'lsa). Bosilgan kartaning kategoriyasi bu
  /// yerda bo'lmasa — keshdan ([GetCategoriesUseCase]) olinadi, shuning uchun
  /// sahifa ochilishida kategoriyalarni so'rash shart emas.
  final List<CategoryEntity> categories;
  final double spacing;
  final double runSpacing;

  const MainServicesGrid({
    super.key,
    this.categories = const [],
    this.spacing = 12,
    this.runSpacing = 10,
  });

  static CategoryEntity? _find(Iterable<CategoryEntity> items, String key) {
    for (final c in items) {
      if (c.slug.contains(key)) return c;
    }
    return null;
  }

  Future<void> _open(BuildContext context, String key) async {
    var category = _find(categories, key);
    if (category == null) {
      final result = await sl<GetCategoriesUseCase>()(const NoParams());
      category = result.fold((_) => null, (items) => _find(items, key));
    }
    if (!context.mounted) return;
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
