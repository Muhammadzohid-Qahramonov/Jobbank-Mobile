import 'package:easy_localization/easy_localization.dart';

/// Ma'lumot qatlamidagi (`BuildContext` siz) xato matnlari — joriy tilda.
/// UI'da `context.s` ishlating; bu yerdagilar data source / repository va
/// [safeCall] uchun.
abstract final class AppErrors {
  static String get noInternet => tr('errNoInternet');
  static String get server => tr('errServer');
  static String get cache => tr('errCache');
  static String get unknown => tr('errUnknown');
  static String get orderNotFound => tr('errOrderNotFound');
  static String get cancelUnavailable => tr('errCancelUnavailable');
  static String get providerNotFound => tr('errProviderNotFound');
  static String get favoritesLogin => tr('favoritesLoginMessage');
  static String get loginToOrder => tr('errLoginToOrder');
}
