abstract class AppConstants {
  static const String appName = 'Jobbank';

  // Qo'llab-quvvatlash (saytdagi kontaktlar)
  static const String supportPhone = '+998884455544';
  static const String supportPhoneLabel = '+998 88 445 55 44';
  static const String email = 'info@jobbank.uz';

  static const String termsUrl = 'https://jobbank.uz/terms';
  static const String privacyUrl = 'https://jobbank.uz/privacy';

  /// Profil pastidagi "Jobbank · Versiya 1.0.0 (12)". Reliz qilganda yangilang.
  static const String appVersion = '1.0.0 (12)';

  /// Splash'dagi "Versiya 1.0.0" (build raqamisiz).
  static String get appVersionShort => appVersion.split(' ').first;

  /// Majburiy yangilanish (dizayn 0.4) — do'kon sahifalari.
  static const String appStoreUrl = 'https://apps.apple.com/app/jobbank';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=uz.jobbank.app';
  static const String websiteUrl = 'https://jobbank.uz';

  /// Saytdagi bosh sahifa banneri.
  static const String bannerImage = 'https://jobbank.uz/front/img/1.png';

  /// Ro'yxatdan o'tishda yuboriladigan rol: 1 = xizmat ko'rsatuvchi (usta).
  static const String providerRole = '1';

  /// Mijoz (xizmat buyurtma beruvchi) — mobil ilova shu rol bilan ro'yxatdan o'tkazadi.
  static const String clientRole = '0';

  /// SMS kod uzunligi.
  static const int otpLength = 6;

  /// Mijoz buyurtmani bekor qila oladimi. Mobil API'da mijoz uchun bekor
  /// qilish endpointi yo'q — qo'shilganda `true` qiling
  /// (`MyOrdersRemoteDataSourceImpl.cancel`).
  static const bool clientCanCancelOrders = false;

  /// Kirish / ro'yxatdan o'tish SMS kodi (mobil API: 4 xona).
  static const int authOtpLength = 4;
}
