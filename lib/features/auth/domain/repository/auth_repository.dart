import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class AuthRepository {
  /// Kirish — telefon raqamiga SMS kod yuboriladi.
  Future<Either<Failure, Unit>> login(LoginParams params);

  /// SMS kodni tekshirib, tizimga kiritadi.
  Future<Either<Failure, UserEntity>> verifyLogin(VerifyLoginParams params);

  /// Ro'yxatdan o'tish — SMS kod yuboriladi.
  Future<Either<Failure, Unit>> register(RegisterParams params);

  /// SMS kodni tasdiqlab, akkauntni yaratadi.
  Future<Either<Failure, Unit>> verifyRegister(VerifyRegisterParams params);

  /// Sessiya bo'lsa foydalanuvchi, bo'lmasa `null`.
  Future<Either<Failure, UserEntity?>> getCurrentUser();

  Future<Either<Failure, Unit>> logout();

  /// Ism va profil rasmini yangilaydi, yangilangan foydalanuvchini qaytaradi.
  Future<Either<Failure, UserEntity>> updateProfile(UpdateProfileParams params);

  /// Hisobni o'chiradi (server bloklaydi) va sessiyani tozalaydi.
  Future<Either<Failure, Unit>> sendDeleteAccountCode();

  Future<Either<Failure, Unit>> deleteAccount(String code);
}
