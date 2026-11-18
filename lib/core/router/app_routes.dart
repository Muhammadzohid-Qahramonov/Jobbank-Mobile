abstract class AppRoutes {
  // ==================== PASTKI NAVIGATSIYA (tablar) ====================
  static const String home = "/";
  static const String services = "/services";
  static const String quickOrder = "/quick-order";
  static const String myOrders = "/orders";
  static const String profile = "/profile";

  // ==================== TO'LIQ EKRAN SAHIFALAR ====================
  static const String category = "/category/:id";
  static String categoryPath(int id) => "/category/$id";
  static const String search = "/search";
  static const String serviceDetail = "/service-detail";

  /// "Buyurtma berish" — xizmat va uning sharhlari (dizayn 2.8).
  static const String serviceOrder = "/service-order";

  /// Splash (0.1–0.4) va tanishtiruv (0.5–0.8).
  static const String splash = "/splash";
  static const String onboarding = "/onboarding";

  /// Ustalar bilan suhbatlar (dizayn 5.8 / 5.9).
  static const String chats = "/chats";
  static const String chat = "/chat/:number";
  static String chatPath(String number) => "/chat/$number";
  static const String order = "/order";
  static const String login = "/login";
  static const String register = "/register";
  static const String about = "/about";
  static const String contact = "/contact";
  static const String notifications = "/notifications";
  static const String provider = "/provider/:id";
  static String providerPath(int id) => "/provider/$id";
  static const String favorites = "/favorites";
  static const String settings = "/settings";
  static const String editProfile = "/edit-profile";
  static const String myOrderDetail = "/my-order/:number";
  static String myOrderDetailPath(String number) => "/my-order/$number";
  static const String rateOrder = "/rate-order/:number";
  static String rateOrderPath(String number) => "/rate-order/$number";

  // ==================== MANZILLAR ====================
  static const String addresses = "/addresses";
  static const String addressForm = "/address-form";
  static const String mapPicker = "/map-picker";
}
