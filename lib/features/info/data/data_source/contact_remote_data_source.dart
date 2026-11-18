import '../../../../src.dart';

abstract interface class ContactRemoteDataSource {
  Future<void> sendMessage(ContactMessageParams params);
}

@LazySingleton(as: ContactRemoteDataSource)
class ContactRemoteDataSourceImpl implements ContactRemoteDataSource {
  // API ulanganda ishlatiladi (hozir statik rejim).
  // ignore: unused_field
  final Dio _dio;

  ContactRemoteDataSourceImpl(this._dio);

  @override
  Future<void> sendMessage(ContactMessageParams params) async {
    // API: backend ulanganda quyidagini yoqing va statik qismni olib tashlang.
    // return dioGuard(() async {
    //   await _dio.post(
    //     ApiConst.contactMessage,
    //     data: FormData.fromMap({
    //       'name': params.name,
    //       'phone': params.phone,
    //       'notes': params.message,
    //     }),
    //     options: WebRequestOptions.multipart(),
    //   );
    // });

    // STATIK:
    await StaticMode.delay();
  }
}
