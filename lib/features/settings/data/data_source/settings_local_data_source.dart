import '../../../../src.dart';

abstract interface class SettingsLocalDataSource {
  String? getLanguage();

  Future<void> saveLanguage(String code);

  String? getThemeMode();

  Future<void> saveThemeMode(String mode);

  bool? getAssistantVisible();

  Future<void> saveAssistantVisible(bool visible);
}

@LazySingleton(as: SettingsLocalDataSource)
class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  static const String _languageKey = 'app_language';
  static const String _themeKey = 'app_theme_mode';
  static const String _assistantKey = 'ai_assistant_visible';

  final SharedPreferencesService _prefs;

  SettingsLocalDataSourceImpl(this._prefs);

  @override
  String? getLanguage() => _prefs.getString(key: _languageKey);

  @override
  Future<void> saveLanguage(String code) async {
    final ok = await _prefs.setString(key: _languageKey, value: code);
    if (!ok) throw const CacheException();
  }

  @override
  String? getThemeMode() => _prefs.getString(key: _themeKey);

  @override
  Future<void> saveThemeMode(String mode) async {
    final ok = await _prefs.setString(key: _themeKey, value: mode);
    if (!ok) throw const CacheException();
  }

  @override
  bool? getAssistantVisible() => _prefs.getBool(key: _assistantKey);

  @override
  Future<void> saveAssistantVisible(bool visible) async {
    final ok = await _prefs.setBool(key: _assistantKey, value: visible);
    if (!ok) throw const CacheException();
  }
}
