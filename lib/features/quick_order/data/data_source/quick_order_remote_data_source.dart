import '../../../../src.dart';

abstract interface class QuickOrderRemoteDataSource {
  /// Ariza yaratadi va server ID sini qaytaradi (`data.order_id`).
  Future<int?> sendCode(QuickOrderParams params);

  Future<void> verifyCode(QuickOrderParams params, String code);

  Future<void> submit(QuickOrderParams params);
}

/// Tezkor ariza — `POST /api/mobile/v1/tezkor/orders` (ochiq, token shart
/// emas; `QUICK_ORDER_FLOW.md`). Mobil API'da SMS tasdiqlash bosqichi yo'q: ariza [sendCode] da
/// darhol yaratiladi, [verifyCode] / [submit] hech narsa qilmaydi.
///
/// Majburiy: `phone, category_id, sub_category_id, region_id, notes`.
/// Tuman slug'i [RegionResolver] orqali `region_id` / `district_id` ga
/// aylantiriladi. Token bilan yuborilsa ariza "Buyurtmalarim" da ham chiqadi
/// (token interceptor orqali avtomatik qo'shiladi).
@LazySingleton(as: QuickOrderRemoteDataSource)
class QuickOrderRemoteDataSourceImpl implements QuickOrderRemoteDataSource {
  /// `GET /public/regions/regions` da Toshkent shahri.
  static const int _tashkentRegionId = 2;

  final Dio _dio;

  QuickOrderRemoteDataSourceImpl(this._dio);

  @override
  Future<int?> sendCode(QuickOrderParams params) {
    return dioGuard(() async {
      final ids = await RegionResolver.resolve(_dio, params.region);
      final district = RegionResolver.districtOf(params.region);
      final notes = params.notes.trim();
      final response = await _dio.post(
        ApiConst.quickOrders,
        data: {
          'phone': params.phone,
          'category_id': params.categoryId,
          'sub_category_id': params.subCategoryId,
          // `region_id` majburiy — topilmasa Toshkent shahri (id 2).
          'region_id': ids.regionId ?? _tashkentRegionId,
          if (ids.districtId != null) 'district_id': ids.districtId,
          if (district != null) 'address': 'Toshkent shahri, ${district.uz}',
          // `notes` majburiy — bo'sh bo'lsa umumiy izoh.
          'notes': notes.isEmpty ? 'Tezkor ariza (mobil ilova)' : notes,
          if (params.priceRange.isNotEmpty) 'price_range': params.priceRange,
        },
      );
      final map = jsonMap(response.data);
      if (map['success'] == false) {
        throw ServerException(jsonStringOrNull(map['message']) ?? AppErrors.server);
      }
      return jsonIntOrNull(jsonMap(map['data'])['order_id']);
    });
  }

  @override
  Future<void> verifyCode(QuickOrderParams params, String code) async {}

  @override
  Future<void> submit(QuickOrderParams params) async {}
}
