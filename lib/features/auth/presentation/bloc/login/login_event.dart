part of 'login_bloc.dart';

sealed class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => [];
}

/// Telefon raqami kiritildi — SMS kod so'raladi.
class LoginSubmitted extends LoginEvent {
  final String phone;

  const LoginSubmitted(this.phone);

  @override
  List<Object?> get props => [phone];
}

class LoginCodeSubmitted extends LoginEvent {
  final String code;

  const LoginCodeSubmitted(this.code);

  @override
  List<Object?> get props => [code];
}

class LoginCodeResent extends LoginEvent {
  const LoginCodeResent();
}

/// "Raqamni o'zgartirish".
class LoginEditRequested extends LoginEvent {
  const LoginEditRequested();
}
