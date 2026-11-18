/// `.env` dagi qiymatlar (kompilyatsiya vaqtida beriladi):
///
/// ```sh
/// flutter run --dart-define-from-file=.env     # yoki: make run
/// ```
///
/// Flag berilmasa (masalan, IDE'dan oddiy "Run") standart qiymatlar
/// ishlatiladi. Maxfiy kalitlar (Yandex MapKit, imzo) Dart'da emas —
/// native tomonda o'qiladi (qarang: `.env.example`).
abstract class Env {
  /// production | staging | development
  static const String appEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'production',
  );

  /// Backend bazaviy manzili, oxirida "/" siz.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://jobbank.uz',
  );

  static const bool isProduction = appEnv == 'production';
}
