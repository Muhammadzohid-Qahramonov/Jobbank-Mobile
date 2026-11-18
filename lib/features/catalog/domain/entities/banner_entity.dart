import '../../../../src.dart';

/// Banner bosilganda nima bo'ladi.
enum BannerAction { none, category, quickOrder, assistant, url }

/// Bosh sahifadagi reklama/aksiya banneri.
class BannerEntity extends Equatable {
  final int id;
  final String titleUz;
  final String titleRu;
  final String titleEn;
  final String subtitleUz;
  final String subtitleRu;
  final String subtitleEn;

  /// To'liq rasm (URL). Berilsa — banner faqat shu rasmdan iborat.
  final String? image;

  /// Matnli banner yonidagi 3D ikonka (`assets/...` yoki URL).
  final String? icon;

  /// Gradient ranglari (ARGB). Bo'sh bo'lsa — brend gradienti.
  final List<int> colors;
  final BannerAction action;

  /// Masalan: kategoriya id'si yoki havola.
  final String? actionValue;

  const BannerEntity({
    required this.id,
    this.titleUz = '',
    this.titleRu = '',
    this.titleEn = '',
    this.subtitleUz = '',
    this.subtitleRu = '',
    this.subtitleEn = '',
    this.image,
    this.icon,
    this.colors = const [],
    this.action = BannerAction.none,
    this.actionValue,
  });

  String titleOf(String lang) => _pick(lang, titleUz, titleRu, titleEn);

  String subtitleOf(String lang) => _pick(lang, subtitleUz, subtitleRu, subtitleEn);

  static String _pick(String lang, String uz, String ru, String en) => switch (lang) {
        'ru' => ru.isNotEmpty ? ru : uz,
        'en' => en.isNotEmpty ? en : uz,
        AppLocale.uzCyrl => UzCyrillic.convert(uz),
        _ => uz,
      };

  bool get isImageOnly => (image ?? '').isNotEmpty && titleUz.isEmpty;

  @override
  List<Object?> get props =>
      [id, titleUz, subtitleUz, image, icon, colors, action, actionValue];
}
