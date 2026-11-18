part of 'register_bloc.dart';

enum RegisterStep { form, code }

class RegisterState extends Equatable {
  final RegisterStep step;
  final RequestStatus status;
  final RegisterParams? params;
  final String? error;

  const RegisterState({
    this.step = RegisterStep.form,
    this.status = RequestStatus.initial,
    this.params,
    this.error,
  });

  bool get isLoading => status == RequestStatus.loading;

  RegisterState copyWith({
    RegisterStep? step,
    RequestStatus? status,
    RegisterParams? params,
    String? error,
  }) {
    return RegisterState(
      step: step ?? this.step,
      status: status ?? this.status,
      params: params ?? this.params,
      error: error,
    );
  }

  @override
  List<Object?> get props => [step, status, params, error];
}
