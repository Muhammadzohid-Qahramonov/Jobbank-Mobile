import 'dart:convert';

import '../../../../src.dart';

abstract interface class AddressLocalDataSource {
  List<AddressModel> getAddresses();

  Future<void> saveAddresses(List<AddressModel> items);
}

/// Manzillar qurilmada saqlanadi. Mobil API'da manzillar ro'yxati yo'q —
/// faqat asosiy manzil profilda (`my_address`) sinxronlanadi
/// (`AddressRepositoryImpl`).
@LazySingleton(as: AddressLocalDataSource)
class AddressLocalDataSourceImpl implements AddressLocalDataSource {
  static const String _key = 'saved_addresses';

  final SharedPreferencesService _prefs;

  AddressLocalDataSourceImpl(this._prefs);

  @override
  List<AddressModel> getAddresses() {
    final stored = _prefs.getStringList(key: _key);
    if (stored == null) return [];
    final raw = stored;
    final result = <AddressModel>[];
    for (final item in raw) {
      try {
        final map = jsonDecode(item);
        if (map is Map) {
          result.add(AddressModel.fromJson(Map<String, dynamic>.from(map)));
        }
      } catch (_) {
        // buzilgan yozuvni o'tkazib yuboramiz
      }
    }
    return result;
  }

  @override
  Future<void> saveAddresses(List<AddressModel> items) async {
    final ok = await _prefs.setStringList(
      key: _key,
      value: items.map((e) => jsonEncode(e.toJson())).toList(),
    );
    if (!ok) throw const CacheException();
  }
}
