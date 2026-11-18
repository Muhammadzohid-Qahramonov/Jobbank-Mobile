import '../../../../src.dart';

/// O'qilgan bildirishnomalar kalitlari (qurilmada).
abstract interface class NotificationsLocalDataSource {
  Set<String> readKeys();

  Future<void> markRead(Iterable<String> keys);
}

@LazySingleton(as: NotificationsLocalDataSource)
class NotificationsLocalDataSourceImpl implements NotificationsLocalDataSource {
  static const String _key = 'notifications_read_keys';

  /// Saqlanadigan kalitlar soni (eskilari tashlab yuboriladi).
  static const int _limit = 300;

  final SharedPreferencesService _prefs;

  NotificationsLocalDataSourceImpl(this._prefs);

  @override
  Set<String> readKeys() => (_prefs.getStringList(key: _key) ?? const []).toSet();

  @override
  Future<void> markRead(Iterable<String> keys) async {
    final fresh = keys.toList();
    final merged = [...fresh, ...readKeys().where((k) => !fresh.contains(k))];
    await _prefs.setStringList(key: _key, value: merged.take(_limit).toList());
  }
}
