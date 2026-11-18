import '../../../../src.dart';

class BannerModel extends BannerEntity {
  const BannerModel({
    required super.id,
    super.titleUz,
    super.titleRu,
    super.titleEn,
    super.subtitleUz,
    super.subtitleRu,
    super.subtitleEn,
    super.image,
    super.icon,
    super.colors,
    super.action,
    super.actionValue,
  });

  /// `GET /api/banners` elementi. Ranglar "#2563EB" ko'rinishida keladi.
  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: jsonInt(json['id']),
      titleUz: jsonString(json['title_uz']),
      titleRu: jsonString(json['title_ru']),
      titleEn: jsonString(json['title_en']),
      subtitleUz: jsonString(json['subtitle_uz']),
      subtitleRu: jsonString(json['subtitle_ru']),
      subtitleEn: jsonString(json['subtitle_en']),
      image: jsonStringOrNull(json['image']),
      icon: jsonStringOrNull(json['icon']),
      colors: (json['colors'] as List<dynamic>?)
              ?.map((e) => _parseHex(e.toString()))
              .whereType<int>()
              .toList() ??
          const [],
      action: switch (jsonString(json['action'])) {
        'category' => BannerAction.category,
        'quick_order' => BannerAction.quickOrder,
        'assistant' => BannerAction.assistant,
        'url' => BannerAction.url,
        _ => BannerAction.none,
      },
      actionValue: jsonStringOrNull(json['action_value']),
    );
  }

  static int? _parseHex(String value) {
    final hex = value.replaceAll('#', '').trim();
    if (hex.length == 6) return int.tryParse('FF$hex', radix: 16);
    if (hex.length == 8) return int.tryParse(hex, radix: 16);
    return null;
  }
}
