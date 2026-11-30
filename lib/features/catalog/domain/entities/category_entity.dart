import '../../../../src.dart';

class CategoryEntity extends Equatable {
  final int id;
  final int? parentId;
  final String titleUz;
  final String titleRu;
  final String titleEn;
  final String slug;
  final String descriptionUz;
  final String descriptionRu;
  final String descriptionEn;
  final String? image;
  final double? price;
  final bool isFeatured;

  /// Faol xizmatlar soni (`services_count`; filtrdagi "14 ta").
  final int servicesCount;
  final List<CategoryEntity> children;

  const CategoryEntity({
    required this.id,
    this.parentId,
    required this.titleUz,
    required this.titleRu,
    required this.titleEn,
    required this.slug,
    this.descriptionUz = '',
    this.descriptionRu = '',
    this.descriptionEn = '',
    this.image,
    this.price,
    this.isFeatured = false,
    this.servicesCount = 0,
    this.children = const [],
  });

  /// Berilgan tildagi sarlavha (widgetlarda `titleOf(context.lang)`).
  String titleOf(String lang) => _pick(lang, titleUz, titleRu, titleEn);

  /// Qisqa nom: "Santexnik xizmati" → "Santexnik" (usta yo'nalishi uchun).
  /// "Santexnika Xizmati" → "Santexnika" (katta-kichik harf farqsiz).
  String shortTitleOf(String lang) {
    final title = titleOf(lang).trim();
    final lower = title.toLowerCase();
    for (final suffix in const [
      ' xizmatlari',
      ' xizmati',
      ' ustasi',
      ' mutaxassisi',
      ' services',
      ' service',
    ]) {
      if (lower.endsWith(suffix) && lower.length > suffix.length) {
        return title.substring(0, title.length - suffix.length);
      }
    }
    return title;
  }

  String descriptionOf(String lang) =>
      _pick(lang, descriptionUz, descriptionRu, descriptionEn);

  /// Joriy tildagi sarlavha.
  String get title => titleOf(AppLocale.current);

  String get description => descriptionOf(AppLocale.current);

  /// Rasmning to'liq URL manzili.
  String get imageUrl => ApiConst.imageUrl(image);

  bool get hasChildren => children.isNotEmpty;

  static String _pick(String lang, String uz, String ru, String en) {
    switch (lang) {
      case AppLocale.ru:
        return ru.isNotEmpty ? ru : uz;
      case AppLocale.en:
        return en.isNotEmpty ? en : uz;
      case AppLocale.uzCyrl:
        return UzCyrillic.convert(uz.isNotEmpty ? uz : ru);
      default:
        return uz.isNotEmpty ? uz : ru;
    }
  }

  @override
  List<Object?> get props => [
        id,
        parentId,
        titleUz,
        titleRu,
        titleEn,
        slug,
        image,
        price,
        isFeatured,
        children,
      ];
}
