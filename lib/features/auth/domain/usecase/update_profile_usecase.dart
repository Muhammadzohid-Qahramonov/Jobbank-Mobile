import '../../../../src2.dart';
import '../../../../src.dart';

/// Profilni tahrirlash (dizayn 6.8, 6.9): ism va profil rasmi serverga
/// yuboriladi. Email, tug'ilgan sana va jins hozircha lokal saqlanadi
/// (mobil API'da bu maydonlar yo'q).
class UpdateProfileParams extends Equatable {
  final String fullName;

  /// Yangi tanlangan rasm (lokal fayl yo'li) — yuklanadi.
  final String? avatarPath;

  /// `true` — serverdagi rasm o'chiriladi.
  final bool removeAvatar;

  /// Server bo'sh qiymatni qabul qilmaydi (maydonni tozalab bo'lmaydi) —
  /// faqat to'ldirilganlari yuboriladi.
  final String? email;
  final DateTime? birthDate;

  /// `male` / `female`.
  final String? gender;

  const UpdateProfileParams({
    required this.fullName,
    this.avatarPath,
    this.removeAvatar = false,
    this.email,
    this.birthDate,
    this.gender,
  });

  @override
  List<Object?> get props => [fullName, avatarPath, removeAvatar, email, birthDate, gender];
}

@lazySingleton
class UpdateProfileUseCase extends BaseUseCase<UserEntity, UpdateProfileParams> {
  final AuthRepository _repository;

  UpdateProfileUseCase(this._repository);

  @override
  Future<Either<Failure, UserEntity>> call(UpdateProfileParams params) {
    return _repository.updateProfile(params);
  }
}
