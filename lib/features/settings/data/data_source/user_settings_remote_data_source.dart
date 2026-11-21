import '../../../../src.dart';

/// Foydalanuvchi sozlamalari serverda — `GET|PUT /user/settings
/// {push_enabled}` (🔒). `push_enabled=false` bo'lsa server push yubormaydi
/// (bildirishnomalar ro'yxatiga baribir yoziladi).
@lazySingleton
class UserSettingsRemoteDataSource {
  final Dio _dio;
  final AuthTokenStore _tokens;

  UserSettingsRemoteDataSource(this._dio, this._tokens);

  /// Mehmonda yoki xatoda `null`.
  Future<bool?> pushEnabled() async {
    if (!await _tokens.hasToken()) return null;
    try {
      final response = await _dio.get(ApiConst.userSettings);
      final data = jsonMap(jsonMap(response.data)['data']);
      return data.containsKey('push_enabled') ? jsonBool(data['push_enabled']) : null;
    } catch (_) {
      return null;
    }
  }

  /// Xatoda [AppException].
  Future<void> setPushEnabled(bool value) async {
    if (!await _tokens.hasToken()) return;
    await dioGuard(() async {
      final response = await _dio.put(ApiConst.userSettings, data: {'push_enabled': value});
      final map = jsonMap(response.data);
      if (map['success'] == false) {
        throw ServerException(jsonStringOrNull(map['message']) ?? AppErrors.server);
      }
    });
  }
}
