import '../../../../src.dart';

abstract interface class QuickOrderRemoteDataSource {
  Future<void> sendCode(QuickOrderParams params);

  Future<void> verifyCode(QuickOrderParams params, String code);

  Future<void> submit(QuickOrderParams params);
}

/// Tezkor ariza — `POST /api/mobile/v1/tezkor/orders` (ochiq, token shart
/// emas). Mobil API'da SMS tasdiqlash bosqichi yo'q: ariza [sendCode] da
/// darhol yaratiladi, [verifyCode] / [submit] hech narsa qilmaydi.
///
/// Majburiy: `phone, category_id, sub_category_id, region_id, notes`.
/// Tuman slug'i [RegionResolver] orqali `region_id` / `district_id` ga
/// aylantiriladi.
@LazySingleton(as: QuickOrderRemoteDataSource)
class QuickOrderRemoteDataSourceImpl implements QuickOrderRemoteDataSource {
  final Dio _dio;

  QuickOrderRemoteDataSourceImpl(this._dio);

  @override
  Future<void> sendCode(QuickOrderParams params) {
    return dioGuard(() async {
      final ids = await RegionResolver.resolve(_dio, params.region);
      final district = Districts.all.where((d) => d.slug == params.region);
      final notes = params.notes.trim();
      final response = await _dio.post(
        ApiConst.quickOrders,
        data: {
          'phone': params.phone,
          'category_id': params.categoryId,
          'sub_category_id': params.subCategoryId,
          if (ids.regionId != null) 'region_id': ids.regionId,
          if (ids.districtId != null) 'district_id': ids.districtId,
          if (district.isNotEmpty) 'address': 'Toshkent shahri, ${district.first.uz}',
          // `notes` majburiy — bo'sh bo'lsa umumiy izoh.
          'notes': notes.isEmpty ? 'Tezkor ariza (mobil ilova)' : notes,
          if (params.priceRange.isNotEmpty) 'price_range': params.priceRange,
        },
      );
      final map = jsonMap(response.data);
      if (map['success'] == false) {
        throw ServerException(jsonStringOrNull(map['message']) ?? AppErrors.server);
      }
    });
  }

  @override
  Future<void> verifyCode(QuickOrderParams params, String code) async {}

  @override
  Future<void> submit(QuickOrderParams params) async {}
}
