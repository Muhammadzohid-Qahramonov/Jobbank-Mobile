import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;

  AuthRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, Unit>> login(LoginParams params) {
    return safeCall(() async {
      await _remote.login(params);
      return unit;
    });
  }

  @override
  Future<Either<Failure, UserEntity>> verifyLogin(VerifyLoginParams params) {
    return safeCall(() => _remote.verifyLogin(params));
  }

  @override
  Future<Either<Failure, Unit>> register(RegisterParams params) {
    return safeCall(() async {
      await _remote.register(params);
      return unit;
    });
  }

  @override
  Future<Either<Failure, Unit>> verifyRegister(VerifyRegisterParams params) {
    return safeCall(() async {
      await _remote.verifyRegister(params);
      return unit;
    });
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() {
    return safeCall(() => _remote.getCurrentUser());
  }

  @override
  Future<Either<Failure, Unit>> logout() {
    return safeCall(() async {
      await _remote.logout();
      return unit;
    });
  }

  @override
  Future<Either<Failure, UserEntity>> updateProfile(UpdateProfileParams params) {
    return safeCall(() => _remote.updateProfile(params));
  }

  @override
  Future<Either<Failure, Unit>> sendDeleteAccountCode() {
    return safeCall(() async {
      await _remote.sendDeleteAccountCode();
      return unit;
    });
  }

  @override
  Future<Either<Failure, Unit>> deleteAccount(String code) {
    return safeCall(() async {
      await _remote.deleteAccount(code);
      return unit;
    });
  }
}
