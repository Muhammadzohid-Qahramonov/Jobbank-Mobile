import '../../../../src.dart';

/// Qidiruv sahifasidagi "So'nggi qidiruvlar" — qurilmada saqlanadi.
@lazySingleton
class RecentSearchesStore {
  static const String _key = 'recent_searches';
  static const int _limit = 6;

  final SharedPreferencesService _prefs;

  RecentSearchesStore(this._prefs);

  /// STATIK: hali hech narsa saqlanmagan bo'lsa — namuna (dizayn 1.3).
  static const List<String> _demo = [
    'Santexnik chaqirish',
    'Konditsioner tozalash',
    "Rozetka o'rnatish",
    "Kir yuvish mashinasi ta'miri",
  ];

  List<String> read() => _prefs.getStringList(key: _key) ?? _demo;

  Future<List<String>> add(String query) async {
    final q = query.trim();
    if (q.isEmpty) return read();
    final items = [q, ...read().where((e) => e.toLowerCase() != q.toLowerCase())];
    final trimmed = items.take(_limit).toList();
    await _prefs.setStringList(key: _key, value: trimmed);
    return trimmed;
  }

  Future<List<String>> remove(String query) async {
    final items = read().where((e) => e != query).toList();
    await _prefs.setStringList(key: _key, value: items);
    return items;
  }

  Future<void> clear() => _prefs.setStringList(key: _key, value: const []);
}
