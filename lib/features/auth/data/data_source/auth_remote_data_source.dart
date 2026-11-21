import '../../../../src.dart';

abstract interface class AuthRemoteDataSource {
  /// Telefon raqamiga kirish kodini yuboradi.
  Future<void> login(LoginParams params);

  Future<UserModel> verifyLogin(VerifyLoginParams params);

  Future<void> register(RegisterParams params);

  Future<void> verifyRegister(VerifyRegisterParams params);

  Future<UserModel?> getCurrentUser();

  Future<void> logout();

  Future<UserModel> updateProfile(UpdateProfileParams params);

  /// Hisobni o'chirish uchun SMS kod.
  Future<void> sendDeleteAccountCode();

  /// SMS kod bilan hisobni o'chirish.
  Future<void> deleteAccount(String code);
}

/// Mobil API (`/api/mobile/v1/auth/*`, Laravel Sanctum Bearer token).
/// Swagger: https://jobbank.uz/swagger/api-docs.json
///
/// * Kirish (8.1, 8.3): `send-otp` → `login-otp` → `{user, token}`.
/// * Ro'yxatdan o'tish (8.2, 8.4): `send-code` → `register` (mijoz roli,
///   parolsiz) → `{user, token}`.
/// * Sessiya: token [AuthTokenStore] da saqlanadi; joriy foydalanuvchi
///   `GET /user/profile` orqali olinadi (401 — token yaroqsiz).
/// * Chiqish: `POST /auth/logout` (token serverda bekor qilinadi), so'ng lokal.
/// * Profil (6.8, 6.9): `PUT /user/profile` (ism, email, tug'ilgan sana,
///   jins), `POST|DELETE
///   /user/profile/avatar` (rasm, ≤ 2 MB).
/// * Hisobni o'chirish (6.11): `POST /user/security/account/send-code` →
///   `DELETE /user/security/account {code}` — server akkauntni bloklaydi va
///   tokenlarni bekor qiladi.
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
  Future<UserModel?> getCurrentUser() => _loadUser();

  /// Profil [ProfileCache] orqali: splash, kirish va manzillar bir vaqtda
  /// so'rasa ham server'ga bitta so'rov ketadi. [force] — keshsiz (profil
  /// o'zgartirilgandan keyin).
  Future<UserModel?> _loadUser({bool force = false}) async {
    if (!await _tokens.hasToken()) return null;
    try {
      final user = await ProfileCache.user(_dio, force: force);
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
    // Serverda joriy tokenni bekor qilamiz (`POST /auth/logout`). Internet
    // bo'lmasa ham chiqish to'xtamasligi kerak — xato e'tiborsiz.
    if (await _tokens.hasToken()) {
      // Push tokeni shu akkauntdan uziladi (`DELETE /auth/device-token`).
      await sl<PushService>().unregister();
      try {
        await _dio.post(ApiConst.logout).timeout(const Duration(seconds: 8));
      } catch (_) {}
    }
    await _tokens.clear();
    await _cookies.clear();
  }

  @override
  Future<UserModel> updateProfile(UpdateProfileParams params) {
    return dioGuard(() async {
      if (params.removeAvatar) {
        final response = await _dio.delete(ApiConst.userAvatar);
        _ensureSuccess(response.data);
      }

      final avatarPath = params.avatarPath;
      if (avatarPath != null) {
        final form = FormData.fromMap({
          'avatar': await MultipartFile.fromFile(
            avatarPath,
            filename: avatarPath.split(Platform.pathSeparator).last,
          ),
        });
        final response = await _dio.post(
          ApiConst.userAvatar,
          data: form,
          options: Options(contentType: Headers.multipartFormDataContentType),
        );
        _ensureSuccess(response.data);
      }

      final response = await _dio.put(
        ApiConst.userProfile,
        data: {
          'full_name': params.fullName.trim(),
          if ((params.email ?? '').trim().isNotEmpty) 'email': params.email!.trim(),
          if (params.birthDate != null)
            'birth_date': '${params.birthDate!.year}-'
                '${params.birthDate!.month.toString().padLeft(2, '0')}-'
                '${params.birthDate!.day.toString().padLeft(2, '0')}',
          if (params.gender != null) 'gender': params.gender,
        },
      );
      final updated = UserModel.fromJson(jsonMap(_data(response.data)['user']));

      // PUT javobida status / is_verified bo'lmaydi — to'liq profilni olamiz.
      try {
        return await _loadUser(force: true) ?? updated;
      } catch (_) {
        return updated;
      }
    });
  }

  @override
  Future<void> sendDeleteAccountCode() {
    return dioGuard(() async {
      final response = await _dio.post(ApiConst.deleteAccountSendCode);
      _ensureSuccess(response.data);
    });
  }

  @override
  Future<void> deleteAccount(String code) {
    return dioGuard(() async {
      // Parolsiz hisoblar SMS kod bilan tasdiqlanadi (`send-code`).
      final response = await _dio.delete(ApiConst.deleteAccount, data: {'code': code});
      _ensureSuccess(response.data);
      await _tokens.clear();
      await _cookies.clear();
    });
  }

  // ==================== HELPERS ====================

  /// `data.token` ni saqlaydi va `data.user` ni qaytaradi. Profil
  /// (avatar, status) uchun `GET /user/profile` ham so'raladi; u o'xshamasa
  /// login javobidagi qisqa ma'lumot bilan kifoyalanamiz.
  Future<UserModel> _signIn(dynamic body) async {
    final data = _data(body);
    final token = jsonStringOrNull(data['token']);
    if (token == null || token.isEmpty) {
      throw ServerException(_message(body) ?? AppErrors.server);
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
      throw ServerException(_message(body) ?? AppErrors.server);
    }
  }

  String? _message(dynamic body) => jsonStringOrNull(jsonMap(body)['message']);
}
