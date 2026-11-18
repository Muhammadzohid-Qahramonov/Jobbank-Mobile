import '../../../../src.dart';

/// Ilova ishga tushishi bilan bog'liq lokal holat: tanishtiruv (0.5–0.8)
/// ko'rilganmi.
@lazySingleton
class AppLaunchStore {
  static const String _onboardingKey = 'onboarding_seen';

  final SharedPreferencesService _prefs;

  AppLaunchStore(this._prefs);

  bool get onboardingSeen => _prefs.getBool(key: _onboardingKey) ?? false;

  Future<void> markOnboardingSeen() =>
      _prefs.setBool(key: _onboardingKey, value: true);
}
