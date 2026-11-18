part of 'register_bloc.dart';

sealed class RegisterEvent extends Equatable {
  const RegisterEvent();

  @override
  List<Object?> get props => [];
}

/// Forma to'ldirildi — SMS kod so'raladi.
class RegisterSubmitted extends RegisterEvent {
  final RegisterParams params;

  const RegisterSubmitted(this.params);

  @override
  List<Object?> get props => [params];
}

class RegisterCodeSubmitted extends RegisterEvent {
  final String code;

  const RegisterCodeSubmitted(this.code);

  @override
  List<Object?> get props => [code];
}

class RegisterCodeResent extends RegisterEvent {
  const RegisterCodeResent();
}

class RegisterEditRequested extends RegisterEvent {
  const RegisterEditRequested();
}
