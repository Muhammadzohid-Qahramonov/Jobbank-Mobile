import '../../../../src.dart';

/// Xizmatlar filtri (dizayn 2.2–2.2d): kategoriya (bittasi) va uning ichidagi
/// yo'nalish, narx oralig'i va minimal reyting.
class ServiceFilter extends Equatable {
  final Set<int> categoryIds;

  /// Kategoriya ichidagi yo'nalish (subkategoriya), `null` — barchasi.
  final int? subCategoryId;
  final int? minPrice;
  final int? maxPrice;
  final double? minRating;

  /// Xizmat nomi bo'yicha qidiruv (usta profilidagi filtr, dizayn 2.7).
  final String? query;

  /// Server tartibi: `popular | price_asc | price_desc | rating | newest`
  /// (`null` — standart). Filtr hisoblanmaydi ([isEmpty] ga ta'sir qilmaydi).
  final String? sort;

  const ServiceFilter({
    this.categoryIds = const {},
    this.subCategoryId,
    this.minPrice,
    this.maxPrice,
    this.minRating,
    this.query,
    this.sort,
  });

  static const ServiceFilter empty = ServiceFilter();

  bool get isEmpty =>
      categoryIds.isEmpty &&
      subCategoryId == null &&
      minPrice == null &&
      maxPrice == null &&
      minRating == null &&
      (query ?? '').trim().isEmpty;

  /// Xizmat shu filtrga mos keladimi (mahalliy filtrlash uchun).
  bool matches(ServiceEntity s) {
    if (categoryIds.isNotEmpty && !categoryIds.contains(s.categoryId)) return false;
    if (subCategoryId != null && s.subCategoryId != subCategoryId) return false;
    if (minPrice != null && s.price < minPrice!) return false;
    if (maxPrice != null && s.price > maxPrice!) return false;
    if (minRating != null && (s.rating ?? 0) < minRating!) return false;
    final q = (query ?? '').trim().toLowerCase();
    if (q.isNotEmpty &&
        ![s.titleUz, s.titleRu, s.titleEn].any((t) => t.toLowerCase().contains(q))) {
      return false;
    }
    return true;
  }

  bool get isNotEmpty => !isEmpty;

  /// Shu filtr, boshqa tartib bilan.
  ServiceFilter withSort(String? value) => ServiceFilter(
        categoryIds: categoryIds,
        subCategoryId: subCategoryId,
        minPrice: minPrice,
        maxPrice: maxPrice,
        minRating: minRating,
        query: query,
        sort: value,
      );

  @override
  List<Object?> get props =>
      [categoryIds.toList()..sort(), subCategoryId, minPrice, maxPrice, minRating, query, sort];
}
