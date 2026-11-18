part of 'login_bloc.dart';

enum LoginStep { phone, code }

class LoginState extends Equatable {
  final LoginStep step;
  final RequestStatus status;

  /// "+998901234567"
  final String? phone;
  final UserEntity? user;
  final String? error;

  const LoginState({
    this.step = LoginStep.phone,
    this.status = RequestStatus.initial,
    this.phone,
    this.user,
    this.error,
  });

  bool get isLoading => status == RequestStatus.loading;

  LoginState copyWith({
    LoginStep? step,
    RequestStatus? status,
    String? phone,
    UserEntity? user,
    String? error,
  }) {
    return LoginState(
      step: step ?? this.step,
      status: status ?? this.status,
      phone: phone ?? this.phone,
      user: user ?? this.user,
      error: error,
    );
  }

  @override
  List<Object?> get props => [step, status, phone, user, error];
}
