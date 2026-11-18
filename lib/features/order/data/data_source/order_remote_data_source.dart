import '../../../../src.dart';

abstract interface class OrderRemoteDataSource {
  Future<OrderStartResultModel> startOrder(ServiceOrderParams params);

  Future<void> verifyOrder(VerifyServiceOrderParams params);
}

/// Xizmatga buyurtma — `POST /api/mobile/v1/user/services/{id}/order`
/// (Bearer token). Buyurtma darhol yaratiladi va mutaxassisga yuboriladi.
///
/// * Mehmon uchun mobil API'da endpoint yo'q — tizimga kirish so'raladi.
/// * Kun va vaqt oralig'i API'da alohida maydon emas — izohga qo'shiladi.
@LazySingleton(as: OrderRemoteDataSource)
class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  final Dio _dio;
  final AuthTokenStore _tokens;

  OrderRemoteDataSourceImpl(this._dio, this._tokens);

  @override
  Future<OrderStartResultModel> startOrder(ServiceOrderParams params) async {
    if (!await _tokens.hasToken()) {
      throw ServerException(AppErrors.loginToOrder, statusCode: 401);
    }
    return dioGuard(() async {
      final response = await _dio.post(
        ApiConst.serviceOrderApi(params.serviceId),
        data: {
          'name': params.name.trim(),
          'phone': PhoneUtils.to998(params.phone),
          'address': params.address.trim(),
          if (_notes(params).isNotEmpty) 'notes': _notes(params),
        },
      );
      final map = jsonMap(response.data);
      if (map['success'] == false) {
        throw ServerException(jsonStringOrNull(map['message']) ?? AppErrors.server);
      }
      return OrderStartResultModel(needsVerification: false, phone: params.phone);
    });
  }

  /// Mobil API'da SMS tasdiqlash yo'q.
  @override
  Future<void> verifyOrder(VerifyServiceOrderParams params) async {}

  /// "18.11.2026 · 09:00–12:00" va mijoz izohi.
  static String _notes(ServiceOrderParams params) {
    final date = params.date;
    final when = [
      if (date != null)
        '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}',
      if ((params.timeSlot ?? '').isNotEmpty) params.timeSlot!,
    ].join(' · ');
    return [
      if (when.isNotEmpty) when,
      if ((params.comment ?? '').trim().isNotEmpty) params.comment!.trim(),
    ].join('\n');
  }
}
