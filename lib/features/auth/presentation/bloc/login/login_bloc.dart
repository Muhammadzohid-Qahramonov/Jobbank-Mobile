import '../../../../../src.dart';

part 'login_event.dart';
part 'login_state.dart';

/// Kirish: telefon (8.1) → SMS kod (8.3) → tizimga kirildi.
@injectable
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final LoginUseCase _login;
  final VerifyLoginUseCase _verify;

  LoginBloc(this._login, this._verify) : super(const LoginState()) {
    on<LoginSubmitted>(_onSubmitted);
    on<LoginCodeSubmitted>(_onCodeSubmitted);
    on<LoginCodeResent>(_onCodeResent);
    on<LoginEditRequested>(_onEditRequested);
  }

  Future<void> _onSubmitted(LoginSubmitted event, Emitter<LoginState> emit) async {
    if (state.isLoading) return;
    final phone = PhoneUtils.toPlus998(event.phone);
    emit(state.copyWith(status: RequestStatus.loading, phone: phone));
    await _sendCode(phone, emit);
  }

  Future<void> _onCodeResent(LoginCodeResent event, Emitter<LoginState> emit) async {
    final phone = state.phone;
    if (phone == null || state.isLoading) return;
    emit(state.copyWith(status: RequestStatus.loading));
    await _sendCode(phone, emit);
  }

  Future<void> _sendCode(String phone, Emitter<LoginState> emit) async {
    final result = await _login(LoginParams(phone: phone));
    result.fold(
      (failure) => emit(
        state.copyWith(status: RequestStatus.failure, error: failure.message),
      ),
      (_) => emit(state.copyWith(status: RequestStatus.initial, step: LoginStep.code)),
    );
  }

  Future<void> _onCodeSubmitted(
    LoginCodeSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    final phone = state.phone;
    if (phone == null || state.isLoading) return;
    emit(state.copyWith(status: RequestStatus.loading));

    final result = await _verify(VerifyLoginParams(phone: phone, code: event.code));
    result.fold(
      (failure) => emit(
        state.copyWith(status: RequestStatus.failure, error: failure.message),
      ),
      (user) => emit(state.copyWith(status: RequestStatus.success, user: user)),
    );
  }

  void _onEditRequested(LoginEditRequested event, Emitter<LoginState> emit) {
    emit(state.copyWith(step: LoginStep.phone, status: RequestStatus.initial));
  }
}
