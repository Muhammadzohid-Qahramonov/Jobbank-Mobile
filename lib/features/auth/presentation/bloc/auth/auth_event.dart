part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Ilova ochilganda / ro'yxatdan o'tgandan keyin sessiyani tekshirish.
class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

/// Profil sahifasida pastga tortib yangilash: foydalanuvchi serverdan
/// qayta olinadi (sessiya "noma'lum" holatiga tushmaydi).
class AuthRefreshed extends AuthEvent {
  /// Yangilash tugaganini bildiradi ([refreshAndWait]).
  final Completer<void>? done;

  const AuthRefreshed({this.done});
}

/// Login muvaffaqiyatli bo'ldi.
class AuthUserChanged extends AuthEvent {
  final UserEntity user;

  const AuthUserChanged(this.user);

  @override
  List<Object?> get props => [user];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

/// Saqlangan boshqa akkauntga o'tish ("Akkauntni almashtirish").
class AuthAccountSwitched extends AuthEvent {
  final int userId;

  const AuthAccountSwitched(this.userId);

  @override
  List<Object?> get props => [userId];
}
