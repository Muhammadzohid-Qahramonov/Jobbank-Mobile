import 'dart:convert';

import '../../../../src.dart';

abstract interface class AddressLocalDataSource {
  List<AddressModel> getAddresses();

  Future<void> saveAddresses(List<AddressModel> items);
}

/// Manzillar qurilmada saqlanadi (backendda manzil API'si yo'q).
@LazySingleton(as: AddressLocalDataSource)
class AddressLocalDataSourceImpl implements AddressLocalDataSource {
  static const String _key = 'saved_addresses';

  final SharedPreferencesService _prefs;

  AddressLocalDataSourceImpl(this._prefs);

  @override
  List<AddressModel> getAddresses() {
    final stored = _prefs.getStringList(key: _key);
    // STATIK: hali hech narsa saqlanmagan bo'lsa — namuna manzillar (dizayn 7.1).
    if (stored == null) return _demo;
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

  static const List<AddressModel> _demo = [
    AddressModel(
      id: 'demo-home',
      title: 'Uy',
      address: "Chilonzor tumani, Bunyodkor ko'chasi, 12-uy",
      point: GeoPoint(41.2856, 69.2034),
      apartment: '45',
      entrance: '2',
      floor: '5',
      isDefault: true,
    ),
    AddressModel(
      id: 'demo-work',
      title: 'Ish',
      address: "Mirobod tumani, Amir Temur ko'chasi, 108-uy",
      point: GeoPoint(41.3111, 69.2797),
      floor: '3',
      comment: "Mo'ljal: Hilton mehmonxonasi",
    ),
    AddressModel(
      id: 'demo-mother',
      title: 'Onamning uyi',
      address: 'Yunusobod tumani, 4-kvartal, 17-uy',
      point: GeoPoint(41.3650, 69.2870),
      apartment: '12',
      entrance: '2',
      comment: 'Domofon: 12K',
    ),
  ];

  @override
  Future<void> saveAddresses(List<AddressModel> items) async {
    final ok = await _prefs.setStringList(
      key: _key,
      value: items.map((e) => jsonEncode(e.toJson())).toList(),
    );
    if (!ok) throw const CacheException();
  }
}
