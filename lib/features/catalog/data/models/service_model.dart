import '../../../../src.dart';

class ServiceModel extends ServiceEntity {
  const ServiceModel({
    required super.id,
    required super.categoryId,
    super.subCategoryId,
    super.providerId,
    required super.titleUz,
    required super.titleRu,
    required super.titleEn,
    required super.slug,
    super.descriptionUz,
    super.descriptionRu,
    super.descriptionEn,
    super.image,
    super.images,
    super.typePrice,
    super.price,
    super.isTop,
    super.durationHours,
    super.isActive,
    super.views,
    super.ordersCount,
    super.rating,
    super.category,
    super.subCategory,
    super.provider,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    final category = json['category'];
    final subCategory = json['sub_category'];
    final provider = json['provider'];
    return ServiceModel(
      id: jsonInt(json['id']),
      // Mobil API ID larni ichki obyektlarda beradi (`category.id` va h.k.).
      categoryId: jsonInt(json['category_id'] ?? jsonMap(category)['id']),
      subCategoryId: jsonIntOrNull(json['sub_category_id'] ?? jsonMap(subCategory)['id']),
      providerId: jsonIntOrNull(json['provider_id'] ?? jsonMap(provider)['id']),
      // Mobil API ba'zi javoblarda bitta `title` qaytaradi.
      titleUz: jsonString(json['title_uz'] ?? json['title']),
      titleRu: jsonString(json['title_ru']),
      titleEn: jsonString(json['title_en']),
      slug: jsonString(json['slug']),
      descriptionUz: jsonString(json['description_uz']),
      descriptionRu: jsonString(json['description_ru']),
      descriptionEn: jsonString(json['description_en']),
      image: jsonStringOrNull(json['image']),
      // `images[]` — galereya (tafsilotda, to'liq URL).
      images: jsonStringList(json['images']),
      typePrice: jsonString(json['type_price']),
      price: jsonDouble(json['price']),
      isTop: jsonBool(json['is_top']),
      durationHours: jsonIntOrNull(json['duration_hours']),
      // `is_available` — hozir bo'sh usta bormi (mobil API).
      isActive: jsonBool(json['is_available'] ?? json['is_active'], true),
      views: jsonInt(json['views']),
      // Xizmat necha marta buyurtma qilingani (`orders_count`).
      ordersCount: jsonInt(json['orders_count'] ?? jsonMap(jsonMap(json['provider'])['statistics'])['orders_count']),
      rating: jsonDoubleOrNull(json['rating'] ?? json['average_rating']),
      category: category is Map
          ? CategoryModel.fromJson(Map<String, dynamic>.from(category))
          : null,
      subCategory: subCategory is Map
          ? CategoryModel.fromJson(Map<String, dynamic>.from(subCategory))
          : null,
      provider: provider is Map
          ? ProviderModel.fromJson(Map<String, dynamic>.from(provider))
          : null,
    );
  }

  factory ServiceModel.fromEntity(ServiceEntity entity) {
    if (entity is ServiceModel) return entity;
    return ServiceModel(
      id: entity.id,
      categoryId: entity.categoryId,
      subCategoryId: entity.subCategoryId,
      providerId: entity.providerId,
      titleUz: entity.titleUz,
      titleRu: entity.titleRu,
      titleEn: entity.titleEn,
      slug: entity.slug,
      descriptionUz: entity.descriptionUz,
      descriptionRu: entity.descriptionRu,
      descriptionEn: entity.descriptionEn,
      image: entity.image,
      images: entity.images,
      typePrice: entity.typePrice,
      price: entity.price,
      isTop: entity.isTop,
      durationHours: entity.durationHours,
      isActive: entity.isActive,
      views: entity.views,
      ordersCount: entity.ordersCount,
      rating: entity.rating,
      category: entity.category,
      subCategory: entity.subCategory,
      provider: entity.provider,
    );
  }

  /// Sevimlilarni lokal saqlash uchun.
  Map<String, dynamic> toJson() => {
        'id': id,
        'category_id': categoryId,
        'sub_category_id': subCategoryId,
        'provider_id': providerId,
        'title_uz': titleUz,
        'title_ru': titleRu,
        'title_en': titleEn,
        'slug': slug,
        'description_uz': descriptionUz,
        'description_ru': descriptionRu,
        'description_en': descriptionEn,
        'image': image,
        'images': images,
        'type_price': typePrice,
        'price': price,
        'is_top': isTop ? 1 : 0,
        'duration_hours': durationHours,
        'is_active': isActive ? 1 : 0,
        'views': views,
        'orders_count': ordersCount,
        'rating': rating,
        'category':
            category == null ? null : CategoryModel.fromEntity(category!).toJson(),
        'sub_category': subCategory == null
            ? null
            : CategoryModel.fromEntity(subCategory!).toJson(),
        'provider':
            provider == null ? null : ProviderModel.fromEntity(provider!).toJson(),
      };
}
