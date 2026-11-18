import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class SettingsRepository {
  /// Saqlangan til kodi (yo'q bo'lsa 'uz').
  Future<Either<Failure, String>> getLanguage();

  Future<Either<Failure, Unit>> saveLanguage(String code);

  /// Saqlangan ko'rinish rejimi (yo'q bo'lsa tizimniki).
  Future<Either<Failure, AppThemeMode>> getThemeMode();

  Future<Either<Failure, Unit>> saveThemeMode(AppThemeMode mode);

  /// AI yordamchi tugmasi ko'rinadimi (standart: ha).
  Future<Either<Failure, bool>> getAssistantVisible();

  Future<Either<Failure, Unit>> saveAssistantVisible(bool visible);
}
