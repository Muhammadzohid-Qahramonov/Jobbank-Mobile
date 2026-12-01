import '../../../../../src.dart';

/// Push bildirishnomalar yoqilganmi. [error] — serverga yozib bo'lmadi
/// (har xatoda [errorSeq] oshadi, sahifa xabar ko'rsatadi).
class PushSettingState extends Equatable {
  final bool enabled;
  final String? error;
  final int errorSeq;

  const PushSettingState({required this.enabled, this.error, this.errorSeq = 0});

  @override
  List<Object?> get props => [enabled, error, errorSeq];
}

/// Qiymat qurilmada saqlanadi va serverga (`PUT /user/settings`) yoziladi.
class PushSettingCubit extends Cubit<PushSettingState> {
  static const String _key = 'push_notifications_enabled';

  final SharedPreferencesService _prefs;
  final UserSettingsRemoteDataSource _remote;

  PushSettingCubit(SharedPreferencesService prefs, UserSettingsRemoteDataSource remote)
      : _prefs = prefs,
        _remote = remote,
        super(PushSettingState(enabled: prefs.getBool(key: _key) ?? true));

  /// Server qiymati (boshqa qurilmada o'zgargan bo'lishi mumkin).
  Future<void> sync() async {
    final value = await _remote.pushEnabled();
    if (isClosed || value == null || value == state.enabled) return;
    _apply(value);
  }

  /// Optimistik: darhol o'zgaradi, server xato bersa qaytadi.
  Future<void> set(bool value) async {
    _apply(value);
    try {
      await _remote.setPushEnabled(value);
    } on AppException catch (e) {
      if (isClosed) return;
      _prefs.setBool(key: _key, value: !value);
      emit(PushSettingState(enabled: !value, error: e.message, errorSeq: state.errorSeq + 1));
    }
  }

  void _apply(bool value) {
    _prefs.setBool(key: _key, value: value);
    emit(PushSettingState(enabled: value, errorSeq: state.errorSeq));
  }
}
