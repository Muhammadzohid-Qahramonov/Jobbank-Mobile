import '../../../../src.dart';

abstract interface class QuickOrderRemoteDataSource {
  Future<void> sendCode(QuickOrderParams params);

  Future<void> verifyCode(QuickOrderParams params, String code);

  Future<void> submit(QuickOrderParams params);
}

@LazySingleton(as: QuickOrderRemoteDataSource)
class QuickOrderRemoteDataSourceImpl implements QuickOrderRemoteDataSource {
  // API ulanganda ishlatiladi (hozir statik rejim).
  // ignore: unused_field
  final Dio _dio;

  QuickOrderRemoteDataSourceImpl(this._dio);

  @override
  Future<void> sendCode(QuickOrderParams params) async {
    // API: backend ulanganda quyidagini yoqing va statik qismni olib tashlang.
    // return dioGuard(() async {
    //   await _dio.post(
    //     ApiConst.sendSms,
    //     data: FormData.fromMap(params.toMap()),
    //     options: WebRequestOptions.multipart(),
    //   );
    // });

    // STATIK:
    await StaticMode.delay();
  }

  @override
  Future<void> verifyCode(QuickOrderParams params, String code) async {
    // API: backend ulanganda quyidagini yoqing va statik qismni olib tashlang.
    // return dioGuard(() async {
    //   await _dio.post(
    //     ApiConst.verifySms,
    //     data: FormData.fromMap({...params.toMap(), 'code': code}),
    //     options: WebRequestOptions.multipart(),
    //   );
    // });

    // STATIK: istalgan kod qabul qilinadi.
    await StaticMode.delay(400);
  }

  @override
  Future<void> submit(QuickOrderParams params) async {
    // API: backend ulanganda quyidagini yoqing va statik qismni olib tashlang.
    // return dioGuard(() async {
    //   await _dio.post(
    //     ApiConst.quickOrder,
    //     data: params.toMap(),
    //     options: WebRequestOptions.json(),
    //   );
    // });

    // STATIK:
    await StaticMode.delay(400);
  }
}
