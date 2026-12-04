import '../../../../src.dart';

abstract interface class QuickOrderRemoteDataSource {
  /// `POST /tezkor/orders` — ariza yaratadi.
  Future<QuickOrderResult> create(QuickOrderParams params);

  /// `GET /public/regions/regions` — viloyatlar va shaharlar.
  Future<List<QuickOrderPlace>> getRegions();

  /// `GET /public/regions/districts?region_id=` — viloyat tumanlari.
  Future<List<QuickOrderPlace>> getDistricts(int regionId);
}

/// Tezkor ariza (mijoz) — `POST /api/mobile/v1/tezkor/orders` (ochiq, token
/// ixtiyoriy; `QUICK_ORDER_FLOW.md`). SMS tasdiqlash bosqichi yo'q — ariza
/// darhol yaratilib, mos ustalarga real vaqtda tarqatiladi.
///
/// * Majburiy: `phone, category_id, sub_category_id, region_id, notes`;
///   ixtiyoriy: `district_id, address, price_range` ("100000-200000").
/// * Token bilan yuborilsa (interceptor qo'shadi) ariza "Buyurtmalarim" da
///   ham chiqadi.
/// * Bir mijoz + kategoriya bo'yicha 10 daqiqa ichida takror yuborilsa —
///   yangisi yaratilmaydi, avvalgisi `data.duplicate = true` bilan qaytadi.
/// * Limitlar: IP — 5/daqiqa, telefon — 5/kun (429); bloklangan raqam — 403.
@LazySingleton(as: QuickOrderRemoteDataSource)
class QuickOrderRemoteDataSourceImpl implements QuickOrderRemoteDataSource {
  final Dio _dio;

  QuickOrderRemoteDataSourceImpl(this._dio);

  /// Hududlar kamdan-kam o'zgaradi — ilova ishlab turgan vaqtda bir marta.
  static List<QuickOrderPlace>? _regions;
  static final Map<int, List<QuickOrderPlace>> _districts = {};

  @override
  Future<QuickOrderResult> create(QuickOrderParams params) {
    return dioGuard(() async {
      final notes = params.notes.trim();
      final address = params.address.trim();
      final response = await _dio.post(
        ApiConst.quickOrders,
        data: {
          'phone': params.phone,
          'category_id': params.categoryId,
          'sub_category_id': params.subCategoryId,
          'region_id': params.regionId,
          if (params.districtId != null) 'district_id': params.districtId,
          if (address.isNotEmpty) 'address': address,
          // `notes` majburiy — bo'sh bo'lsa umumiy izoh.
          'notes': notes.isEmpty ? 'Tezkor ariza (mobil ilova)' : notes,
          if (params.priceRange.isNotEmpty) 'price_range': params.priceRange,
        },
      );
      final map = jsonMap(response.data);
      if (map['success'] == false) {
        throw ServerException(jsonStringOrNull(map['message']) ?? AppErrors.server);
      }
      final data = jsonMap(map['data']);
      return QuickOrderResult(
        orderId: jsonIntOrNull(data['order_id'] ?? data['id']),
        groupKey: jsonStringOrNull(data['group_key']),
        duplicate: jsonBool(data['duplicate']),
        message: jsonString(map['message']),
      );
    });
  }

  @override
  Future<List<QuickOrderPlace>> getRegions() async {
    final cached = _regions;
    if (cached != null) return cached;
    return dioGuard(() async {
      final response = await _dio.get(ApiConst.publicRegions);
      final list = _places(response.data);
      if (list.isNotEmpty) _regions = list;
      return list;
    });
  }

  @override
  Future<List<QuickOrderPlace>> getDistricts(int regionId) async {
    final cached = _districts[regionId];
    if (cached != null) return cached;
    return dioGuard(() async {
      final response = await _dio.get(
        ApiConst.publicDistricts,
        queryParameters: {'region_id': regionId},
      );
      final list = _places(response.data);
      _districts[regionId] = list;
      return list;
    });
  }

  static List<QuickOrderPlace> _places(dynamic body) {
    final map = jsonMap(body);
    final data = map['data'];
    final raw = data is List ? data : jsonList(jsonMap(data)['items'] ?? jsonMap(data)['data']);
    return [
      for (final item in raw)
        if (jsonIntOrNull(jsonMap(item)['id']) case final id?)
          QuickOrderPlace(
            id: id,
            nameUz: jsonString(jsonMap(item)['name_uz'] ?? jsonMap(item)['name']),
            nameRu: jsonString(jsonMap(item)['name_ru']),
            nameEn: jsonString(jsonMap(item)['name_en']),
          ),
    ];
  }
}
