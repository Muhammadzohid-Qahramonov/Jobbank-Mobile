import '../../../../src.dart';

class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    super.parentId,
    required super.titleUz,
    required super.titleRu,
    required super.titleEn,
    required super.slug,
    super.descriptionUz,
    super.descriptionRu,
    super.descriptionEn,
    super.image,
    super.price,
    super.isFeatured,
    super.servicesCount,
    super.children,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: jsonInt(json['id']),
      parentId: jsonIntOrNull(json['parent_id']),
      titleUz: jsonString(json['title_uz'] ?? json['title']),
      titleRu: jsonString(json['title_ru']),
      titleEn: jsonString(json['title_en']),
      slug: jsonString(json['slug']),
      descriptionUz: jsonString(json['description_uz']),
      descriptionRu: jsonString(json['description_ru']),
      descriptionEn: jsonString(json['description_en']),
      image: jsonStringOrNull(json['image']),
      price: jsonDoubleOrNull(json['price']),
      isFeatured: jsonBool(json['is_featured']),
      servicesCount: jsonInt(json['services_count']),
      children: (json['children'] as List<dynamic>?)
              ?.whereType<Map>()
              .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          const [],
    );
  }

  factory CategoryModel.fromEntity(CategoryEntity entity) {
    if (entity is CategoryModel) return entity;
    return CategoryModel(
      id: entity.id,
      parentId: entity.parentId,
      titleUz: entity.titleUz,
      titleRu: entity.titleRu,
      titleEn: entity.titleEn,
      slug: entity.slug,
      descriptionUz: entity.descriptionUz,
      descriptionRu: entity.descriptionRu,
      descriptionEn: entity.descriptionEn,
      image: entity.image,
      price: entity.price,
      isFeatured: entity.isFeatured,
      servicesCount: entity.servicesCount,
      children: entity.children,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'parent_id': parentId,
        'title_uz': titleUz,
        'title_ru': titleRu,
        'title_en': titleEn,
        'slug': slug,
        'description_uz': descriptionUz,
        'description_ru': descriptionRu,
        'description_en': descriptionEn,
        'image': image,
        'price': price,
        'is_featured': isFeatured ? 1 : 0,
        'services_count': servicesCount,
      };
}
