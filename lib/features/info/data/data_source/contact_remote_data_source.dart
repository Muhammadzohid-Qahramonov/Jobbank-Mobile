import '../../../../src.dart';

abstract interface class ContactRemoteDataSource {
  Future<void> sendMessage(ContactMessageParams params);
}

/// "Bog'lanish" formasi — `POST /public/contact {name, phone, message}`.
/// Token ixtiyoriy: kirgan foydalanuvchida xabar uning hisobiga bog'lanadi
/// (interceptor tokenni o'zi qo'shadi). Server daqiqasiga 10 ta qabul qiladi.
@LazySingleton(as: ContactRemoteDataSource)
class ContactRemoteDataSourceImpl implements ContactRemoteDataSource {
  final Dio _dio;

  ContactRemoteDataSourceImpl(this._dio);

  @override
  Future<void> sendMessage(ContactMessageParams params) {
    return dioGuard(() async {
      final response = await _dio.post(
        ApiConst.publicContact,
        data: {
          'name': params.name.trim(),
          'phone': PhoneUtils.to998(params.phone),
          'message': params.message.trim(),
        },
      );
      final map = jsonMap(response.data);
      if (map['success'] == false) {
        throw ServerException(jsonStringOrNull(map['message']) ?? AppErrors.server);
      }
    });
  }
}
