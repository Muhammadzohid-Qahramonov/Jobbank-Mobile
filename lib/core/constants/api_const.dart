import 'env.dart';

abstract class ApiConst {
  // ==================== BASE ====================
  /// `.env` → `API_BASE_URL` (standart: https://jobbank.uz).
  static const String baseUrl = Env.apiBaseUrl;
  static const String storageUrl = "$baseUrl/storage/";

  // ==================== CATALOG (public JSON API) ====================
  static const String categories = "/api/categories";
  static const String services = "/api/services";

  // ==================== ORDER (web, sessiya + CSRF) ====================
  static String serviceOrder(int serviceId) => "/service/$serviceId/order";
  static const String verifyOrderPhone = "/order/verify-phone";

  // ==================== QUICK ORDER (tezkor) ====================
  static const String sendSms = "/send-sms";
  static const String verifySms = "/verify-sms";
  static const String quickOrder = "/tezkor/order";

  // ==================== MOBILE API (Sanctum Bearer token) ====================
  /// Swagger: https://jobbank.uz/swagger/api-docs.json
  static const String mobileApi = "/api/mobile/v1";

  // ==================== AUTH (mobil API) ====================
  /// Kirish: SMS kod yuborish → `loginOtp` (token qaytaradi).
  static const String sendLoginOtp = "$mobileApi/auth/send-otp";
  static const String loginOtp = "$mobileApi/auth/login-otp";

  /// Ro'yxatdan o'tish: SMS kod yuborish → `register` (token qaytaradi).
  static const String sendRegisterCode = "$mobileApi/auth/send-code";
  static const String register = "$mobileApi/auth/register";

  /// Joriy foydalanuvchi profili (token tekshiruvi ham shu orqali).
  static const String userProfile = "$mobileApi/user/profile";

  // ==================== INFO ====================
  static const String contactMessage = "/contact/order";

  // ==================== QUERY PARAMS ====================
  static const String pCategoryId = "category_id";
  static const String pKeywords = "keywords";
  static const String pPage = "page";

  // ==================== HELPERS ====================
  /// Backend `image` maydoni nisbiy yo'l qaytaradi (masalan
  /// `uploads/categories/1.png`). To'liq URL ga aylantiramiz.
  static String imageUrl(String? path) {
    if (path == null || path.isEmpty) return "";
    if (path.startsWith("http")) return path;
    return "$storageUrl$path";
  }
}
