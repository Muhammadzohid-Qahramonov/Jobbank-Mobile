import 'dart:ui';

/// Ilovaning joriy tili. Backend ma'lumotlari uch tilda keladi
/// (title_uz / title_ru / title_en), shu sabab entity'lar matnni
/// shu qiymatga qarab tanlaydi.
///
/// Til `LanguageBloc` da saqlanadi va easy_localization'ga uzatiladi
/// ([toLocale], `main.dart`).
class AppLocale {
  AppLocale._();

  static const String uz = 'uz';
  static const String ru = 'ru';
  static const String en = 'en';

  /// O'zbek tili, kirill yozuvi (dizayn 6.4). Matnlar lotindan o'giriladi.
  static const String uzCyrl = 'uz_cyrl';

  static String current = uz;

  /// easy_localization uchun: 'uz' → uz, 'uz_cyrl' → uz-Cyrl, 'ru', 'en'.
  static Locale toLocale(String code) => switch (code) {
        uzCyrl => const Locale.fromSubtags(languageCode: 'uz', scriptCode: 'Cyrl'),
        ru => const Locale('ru'),
        en => const Locale('en'),
        _ => const Locale('uz'),
      };

  static const List<Locale> locales = [
    Locale('uz'),
    Locale.fromSubtags(languageCode: 'uz', scriptCode: 'Cyrl'),
    Locale('ru'),
    Locale('en'),
  ];
}
