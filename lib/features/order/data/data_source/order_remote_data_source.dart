import '../../../../src.dart';

abstract interface class OrderRemoteDataSource {
  Future<OrderStartResultModel> startOrder(ServiceOrderParams params);

  /// Mehmon buyurtmasi: kod bilan yaratadi va server ID sini qaytaradi.
  Future<int?> verifyOrder(VerifyServiceOrderParams params);
}

/// Xizmatga buyurtma — `POST /api/mobile/v1/user/services/{id}/order`
/// (Bearer token). Buyurtma darhol yaratiladi va mutaxassisga yuboriladi.
///
/// * Mehmon: SMS kod → kod bilan buyurtma; javobdagi token saqlanadi
///   (mehmon avtomatik tizimga kiradi).
/// * `preferred_date` (YYYY-MM-DD), `time_slot`, manzil nuqtasi (`lat`, `lng`)
///   va xonadon (`apartment`, `entrance`, `floor`) alohida maydonlarda.
/// * Javobda `data.order.id` — buyurtma raqami `JB-{id}`.
@LazySingleton(as: OrderRemoteDataSource)
class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  final Dio _dio;
  final AuthTokenStore _tokens;

  OrderRemoteDataSourceImpl(this._dio, this._tokens);

  @override
  Future<OrderStartResultModel> startOrder(ServiceOrderParams params) async {
    // Mehmon: avval SMS kod (`POST /public/services/{id}/order/send-code`),
    // buyurtma kod tasdiqlangach yaratiladi ([verifyOrder]).
    if (!await _tokens.hasToken()) {
      return dioGuard(() async {
        final response = await _dio.post(
          ApiConst.guestOrderSendCode(params.serviceId),
          data: {'phone': PhoneUtils.to998(params.phone)},
        );
        _ensureSuccess(response.data);
        return OrderStartResultModel(needsVerification: true, phone: params.phone);
      });
    }
    return dioGuard(() async {
      final response = await _dio.post(
        ApiConst.serviceOrderApi(params.serviceId),
        data: _body(params),
      );
      final map = _ensureSuccess(response.data);
      final order = jsonMap(jsonMap(map['data'])['order']);
      return OrderStartResultModel(
        needsVerification: false,
        phone: params.phone,
        orderId: jsonIntOrNull(order['id']),
      );
    });
  }

  /// Mehmon buyurtmasi: `POST /public/services/{id}/order {code, ...}`.
  /// Server telefon bo'yicha foydalanuvchini topadi / yaratadi va token
  /// qaytaradi — u saqlanadi, ya'ni mehmon shu zahoti tizimga kirgan bo'ladi.
  @override
  Future<int?> verifyOrder(VerifyServiceOrderParams params) {
    final order = params.order;
    return dioGuard(() async {
      final response = await _dio.post(
        ApiConst.guestOrder(order.serviceId),
        data: {..._body(order), 'code': params.code},
      );
      final data = jsonMap(_ensureSuccess(response.data)['data']);
      final token = jsonStringOrNull(data['token']);
      if (token != null && token.isNotEmpty) await _tokens.save(token);
      return jsonIntOrNull(jsonMap(data['order'])['id']);
    });
  }

  /// Kun va vaqt yuborilmaydi — backend bu qismini keyinroq o'zgartiradi.
  Map<String, dynamic> _body(ServiceOrderParams params) => {
        'name': params.name.trim(),
        'phone': PhoneUtils.to998(params.phone),
        'address': params.address.trim(),
        if ((params.comment ?? '').trim().isNotEmpty) 'notes': params.comment!.trim(),
        if (params.lat != null) 'lat': params.lat,
        if (params.lng != null) 'lng': params.lng,
        if (_filled(params.apartment)) 'apartment': params.apartment!.trim(),
        if (_filled(params.entrance)) 'entrance': params.entrance!.trim(),
        if (_filled(params.floor)) 'floor': params.floor!.trim(),
      };

  Map<String, dynamic> _ensureSuccess(dynamic body) {
    final map = jsonMap(body);
    if (map['success'] == false) {
      throw ServerException(jsonStringOrNull(map['message']) ?? AppErrors.server);
    }
    return map;
  }

  static bool _filled(String? v) => v != null && v.trim().isNotEmpty;
}
