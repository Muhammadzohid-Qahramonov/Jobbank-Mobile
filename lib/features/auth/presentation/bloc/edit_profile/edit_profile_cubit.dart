import '../../../../../src.dart';

/// Profilni tahrirlash: qo'shimcha ma'lumotlar (email, tug'ilgan sana, jins,
/// rasm), ism (bosh harflar uchun), saqlash va hisobni o'chirish holati.
/// [saved] — muvaffaqiyatli saqlangan foydalanuvchi; [error] — xato
/// ([errorSeq] oshadi).
class EditProfileState extends Equatable {
  final ProfileExtras extras;
  final String name;

  /// Yangi tanlangan rasm (saqlashda serverga yuklanadi).
  final String? pickedAvatar;

  /// Rasm o'chirildi (saqlashda serverdan ham o'chiriladi).
  final bool removeAvatar;
  final bool saving;
  final bool deleting;
  final UserEntity? saved;
  final String? error;
  final int errorSeq;

  const EditProfileState({
    required this.extras,
    this.name = '',
    this.pickedAvatar,
    this.removeAvatar = false,
    this.saving = false,
    this.deleting = false,
    this.saved,
    this.error,
    this.errorSeq = 0,
  });

  EditProfileState copyWith({
    ProfileExtras? extras,
    String? name,
    String? Function()? pickedAvatar,
    bool? removeAvatar,
    bool? saving,
    bool? deleting,
    UserEntity? saved,
    String? error,
    int? errorSeq,
  }) {
    return EditProfileState(
      extras: extras ?? this.extras,
      name: name ?? this.name,
      pickedAvatar: pickedAvatar != null ? pickedAvatar() : this.pickedAvatar,
      removeAvatar: removeAvatar ?? this.removeAvatar,
      saving: saving ?? this.saving,
      deleting: deleting ?? this.deleting,
      saved: saved ?? this.saved,
      error: error ?? this.error,
      errorSeq: errorSeq ?? this.errorSeq,
    );
  }

  @override
  List<Object?> get props =>
      [extras, name, pickedAvatar, removeAvatar, saving, deleting, saved, error, errorSeq];
}

class EditProfileCubit extends Cubit<EditProfileState> {
  final UpdateProfileUseCase _update;
  final SendDeleteAccountCodeUseCase _sendDeleteCode;
  final ProfileExtrasStore _store;

  EditProfileCubit(
    this._update,
    this._sendDeleteCode,
    this._store, {
    required ProfileExtras extras,
    required String name,
  }) : super(EditProfileState(extras: extras, name: name));

  void nameChanged(String name) => emit(state.copyWith(name: name));

  void removeAvatar() => emit(state.copyWith(
        extras: state.extras.copyWith(clearAvatar: true),
        pickedAvatar: () => null,
        removeAvatar: true,
      ));

  void pickAvatar(String path) => emit(state.copyWith(
        extras: state.extras.copyWith(avatarPath: path),
        pickedAvatar: () => path,
        removeAvatar: false,
      ));

  void birthDate(DateTime date) => emit(state.copyWith(extras: state.extras.copyWith(birthDate: date)));

  void gender(String value) => emit(state.copyWith(extras: state.extras.copyWith(gender: value)));

  /// Hammasi serverga (`PUT /user/profile`); qurilmada ham nusxa qoladi.
  Future<void> save({required String fullName, required String email}) async {
    if (state.saving) return;
    emit(state.copyWith(saving: true));
    final result = await _update(UpdateProfileParams(
      fullName: fullName,
      avatarPath: state.pickedAvatar,
      removeAvatar: state.removeAvatar,
      email: email.isEmpty ? null : email,
      birthDate: state.extras.birthDate,
      gender: state.extras.gender,
    ));
    if (isClosed) return;
    await result.fold(
      (failure) async => emit(state.copyWith(
        saving: false,
        error: failure.message,
        errorSeq: state.errorSeq + 1,
      )),
      (user) async {
        await _store.save(state.extras.copyWith(email: email));
        if (isClosed) return;
        emit(state.copyWith(saving: false, saved: user));
      },
    );
  }

  /// Hisobni o'chirish, 1-qadam: SMS kod (`POST /user/security/account/send-code`).
  Future<bool> sendDeleteCode() async {
    emit(state.copyWith(deleting: true));
    final sent = await _sendDeleteCode(const NoParams());
    if (isClosed) return false;
    return sent.fold(
      (failure) {
        emit(state.copyWith(deleting: false, error: failure.message, errorSeq: state.errorSeq + 1));
        return false;
      },
      (_) {
        emit(state.copyWith(deleting: false));
        return true;
      },
    );
  }
}
