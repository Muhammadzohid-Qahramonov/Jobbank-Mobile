import '../../../../src.dart';

/// Narx birligi (`type_price`): dona / m² / belgilangan narx.
enum PriceType { piece, squareMeter, fixed, other }

class ServiceEntity extends Equatable {
  final int id;
  final int categoryId;
  final int? subCategoryId;
  final int? providerId;
  final String titleUz;
  final String titleRu;
  final String titleEn;
  final String slug;
  final String descriptionUz;
  final String descriptionRu;
  final String descriptionEn;
  final String? image;

  /// Xizmat rasmlari galereyasi (dizayn 2.3 / 2.9). Bo'sh bo'lsa — faqat [image].
  final List<String> images;
  final String typePrice;
  final double price;
  final bool isTop;
  final int? durationHours;
  final bool isActive;
  final int views;

  /// Necha marta buyurtma qilingan (Figma v9, 2.3 "1 248 marta buyurtma qilingan").
  final int ordersCount;

  /// Usta reytingi (filtr va kartalar uchun), bo'lmasa `null`.
  final double? rating;
  final CategoryEntity? category;
  final CategoryEntity? subCategory;
  final ProviderEntity? provider;

  const ServiceEntity({
    required this.id,
    required this.categoryId,
    this.subCategoryId,
    this.providerId,
    required this.titleUz,
    required this.titleRu,
    required this.titleEn,
    required this.slug,
    this.descriptionUz = '',
    this.descriptionRu = '',
    this.descriptionEn = '',
    this.image,
    this.images = const [],
    this.typePrice = '',
    this.price = 0,
    this.isTop = false,
    this.durationHours,
    this.isActive = true,
    this.views = 0,
    this.ordersCount = 0,
    this.rating,
    this.category,
    this.subCategory,
    this.provider,
  });

  String titleOf(String lang) => _pick(lang, titleUz, titleRu, titleEn);

  String descriptionOf(String lang) =>
      _pick(lang, descriptionUz, descriptionRu, descriptionEn);

  String get title => titleOf(AppLocale.current);

  String get description => descriptionOf(AppLocale.current);

  String get imageUrl => ApiConst.imageUrl(image);

  /// Galereyadagi rasmlar (asosiy rasm birinchi).
  /// `image` nisbiy yo'l, `images[]` esa to'liq URL bo'lishi mumkin —
  /// takrorlanmasligi uchun to'liq URL bo'yicha solishtiriladi.
  List<String> get gallery {
    final seen = <String>{};
    return [
      for (final path in [if (image != null && image!.isNotEmpty) image!, ...images])
        if (path.isNotEmpty && seen.add(ApiConst.imageUrl(path))) path,
    ];
  }

  PriceType get priceType {
    switch (typePrice) {
      case 'dona':
        return PriceType.piece;
      case 'm2':
        return PriceType.squareMeter;
      case 'belgilangan':
        return PriceType.fixed;
      default:
        return PriceType.other;
    }
  }

  /// Xizmat ko'rsatiladigan tuman (usta profilidan).
  District? get district => provider?.district;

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

  /// Buyurtma qilish mumkinmi: xizmat faol va unga usta biriktirilgan.
  /// Aks holda kartada "Hozircha mavjud emas" holati ko'rsatiladi.
  bool get isAvailable => isActive && provider != null;

  @override
  List<Object?> get props => [
        id,
        categoryId,
        subCategoryId,
        providerId,
        titleUz,
        titleRu,
        titleEn,
        slug,
        image,
        images,
        typePrice,
        price,
        isTop,
        isActive,
        views,
        ordersCount,
      ];
}
