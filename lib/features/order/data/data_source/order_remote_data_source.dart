import '../../../../src.dart';

abstract interface class OrderRemoteDataSource {
  Future<OrderStartResultModel> startOrder(ServiceOrderParams params);

  Future<void> verifyOrder(VerifyServiceOrderParams params);
}

@LazySingleton(as: OrderRemoteDataSource)
class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  // API ulanganda ishlatiladi (hozir statik rejim).
  // ignore: unused_field
  final Dio _dio;

  OrderRemoteDataSourceImpl(this._dio);

  @override
  Future<OrderStartResultModel> startOrder(ServiceOrderParams params) async {
    // API: backend ulanganda quyidagini yoqing va statik qismni olib tashlang.
    // return dioGuard(() async {
    //   final response = await _dio.post(
    //     ApiConst.serviceOrder(params.serviceId),
    //     data: {
    //       'name': params.name,
    //       'address': params.address,
    //       'phone': params.phone,
    //       if (params.date != null)
    //         'date': DateFormat('yyyy-MM-dd').format(params.date!),
    //       if (params.timeSlot != null) 'time': params.timeSlot,
    //       if (params.comment != null) 'comment': params.comment,
    //     },
    //     options: WebRequestOptions.form(),
    //   );
    //   return OrderStartResultModel.fromJson(jsonMap(response.data));
    // });

    // STATIK: mehmonga SMS kod "yuboriladi", kirgan foydalanuvchi buyurtmasi
    // darhol qabul qilinadi.
    await StaticMode.delay();
    return OrderStartResultModel(needsVerification: params.guest, phone: params.phone);
  }

  @override
  Future<void> verifyOrder(VerifyServiceOrderParams params) async {
    // API: backend ulanganda quyidagini yoqing va statik qismni olib tashlang.
    // return dioGuard(() async {
    //   await _dio.post(
    //     ApiConst.verifyOrderPhone,
    //     data: {
    //       'phone': params.phone,
    //       'code': params.code,
    //       'service_id': params.order.serviceId,
    //       'name': params.order.name,
    //       'address': params.order.address,
    //       if (params.order.date != null)
    //         'date': DateFormat('yyyy-MM-dd').format(params.order.date!),
    //       if (params.order.timeSlot != null) 'time': params.order.timeSlot,
    //       if (params.order.comment != null) 'comment': params.order.comment,
    //     },
    //     options: WebRequestOptions.form(),
    //   );
    // });

    // STATIK: istalgan kod qabul qilinadi.
    await StaticMode.delay();
  }
}
