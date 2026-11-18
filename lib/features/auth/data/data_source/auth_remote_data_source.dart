import '../../../../src.dart';

abstract interface class AuthRemoteDataSource {
  /// Telefon raqamiga kirish kodini yuboradi.
  Future<void> login(LoginParams params);

  Future<UserModel> verifyLogin(VerifyLoginParams params);

  Future<void> register(RegisterParams params);

  Future<void> verifyRegister(VerifyRegisterParams params);

  Future<UserModel?> getCurrentUser();

  Future<void> logout();
}

/// Mobil API (`/api/mobile/v1/auth/*`, Laravel Sanctum Bearer token).
/// Swagger: https://jobbank.uz/swagger/api-docs.json
///
/// * Kirish (8.1, 8.3): `send-otp` → `login-otp` → `{user, token}`.
/// * Ro'yxatdan o'tish (8.2, 8.4): `send-code` → `register` (mijoz roli,
///   parolsiz) → `{user, token}`.
/// * Sessiya: token [AuthTokenStore] da saqlanadi; joriy foydalanuvchi
///   `GET /user/profile` orqali olinadi (401 — token yaroqsiz).
/// * Chiqish: serverda logout endpointi yo'q — token lokal o'chiriladi.
///
/// Javob formati: `{success, message, data}`; xatoda
/// `{success: false, message, errors}` (400 / 403 / 404 / 422 / 429).
@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio;
  final CookieStore _cookies;
  final AuthTokenStore _tokens;

  AuthRemoteDataSourceImpl(this._dio, this._cookies, this._tokens);

  /// API telefonni istalgan ko'rinishda qabul qiladi; bir xillik uchun
  /// `998XXXXXXXXX` yuboramiz.
  String _phone(String input) => PhoneUtils.to998(input);

  @override
  Future<void> login(LoginParams params) {
    return dioGuard(() async {
      final response = await _dio.post(
        ApiConst.sendLoginOtp,
        data: {'phone': _phone(params.phone)},
      );
      _ensureSuccess(response.data);
    });
  }

  @override
  Future<UserModel> verifyLogin(VerifyLoginParams params) {
    return dioGuard(() async {
      final response = await _dio.post(
        ApiConst.loginOtp,
        data: {'phone': _phone(params.phone), 'code': params.code},
      );
      return _signIn(response.data);
    });
  }

  @override
  Future<void> register(RegisterParams params) {
    return dioGuard(() async {
      final response = await _dio.post(
        ApiConst.sendRegisterCode,
        data: {'phone': _phone(params.phone)},
      );
      _ensureSuccess(response.data);
    });
  }

  @override
  Future<void> verifyRegister(VerifyRegisterParams params) {
    final r = params.register;
    return dioGuard(() async {
      final response = await _dio.post(
        ApiConst.register,
        data: {
          'phone': _phone(r.phone),
          'code': params.code,
          'full_name': r.fullName.trim(),
          'role': AppConstants.clientRole,
        },
      );
      await _signIn(response.data);
    });
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    if (!await _tokens.hasToken()) return null;
    try {
      final response = await _dio.get(ApiConst.userProfile);
      final user = jsonMap(_data(response.data)['user']);
      if (user.isEmpty) return null;
      return UserModel.fromJson(user);
    } on DioException catch (e) {
      // 401 — token yaroqsiz (interceptor uni allaqachon o'chirgan).
      if (e.response?.statusCode == 401) {
        await _tokens.clear();
        return null;
      }
      throw mapDioError(e);
    }
  }

  @override
  Future<void> logout() async {
    // Mobil API'da logout endpointi yo'q: tokenni lokal o'chiramiz.
    await _tokens.clear();
    await _cookies.clear();
  }

  // ==================== HELPERS ====================

  /// `data.token` ni saqlaydi va `data.user` ni qaytaradi. Profil
  /// (avatar, status) uchun `GET /user/profile` ham so'raladi; u o'xshamasa
  /// login javobidagi qisqa ma'lumot bilan kifoyalanamiz.
  Future<UserModel> _signIn(dynamic body) async {
    final data = _data(body);
    final token = jsonStringOrNull(data['token']);
    if (token == null || token.isEmpty) {
      throw ServerException(_message(body) ?? "Server bilan bog'lanishda xatolik");
    }
    await _tokens.save(token);

    final brief = UserModel.fromJson(jsonMap(data['user']));
    try {
      return await getCurrentUser() ?? brief;
    } catch (_) {
      return brief;
    }
  }

  Map<String, dynamic> _data(dynamic body) {
    _ensureSuccess(body);
    return jsonMap(jsonMap(body)['data']);
  }

  void _ensureSuccess(dynamic body) {
    final map = jsonMap(body);
    if (map['success'] == false) {
      throw ServerException(_message(body) ?? "Server bilan bog'lanishda xatolik");
    }
  }

  String? _message(dynamic body) => jsonStringOrNull(jsonMap(body)['message']);
}
