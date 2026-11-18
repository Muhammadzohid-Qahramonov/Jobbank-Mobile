import '../../../../../src.dart';

part 'register_event.dart';
part 'register_state.dart';

@injectable
class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  final RegisterUseCase _register;
  final VerifyRegisterUseCase _verify;

  RegisterBloc(this._register, this._verify) : super(const RegisterState()) {
    on<RegisterSubmitted>(_onSubmitted);
    on<RegisterCodeSubmitted>(_onCodeSubmitted);
    on<RegisterCodeResent>(_onCodeResent);
    on<RegisterEditRequested>(_onEditRequested);
  }

  Future<void> _onSubmitted(
    RegisterSubmitted event,
    Emitter<RegisterState> emit,
  ) async {
    if (state.isLoading) return;
    emit(state.copyWith(status: RequestStatus.loading, params: event.params));
    await _sendCode(event.params, emit);
  }

  Future<void> _onCodeResent(
    RegisterCodeResent event,
    Emitter<RegisterState> emit,
  ) async {
    final params = state.params;
    if (params == null || state.isLoading) return;
    emit(state.copyWith(status: RequestStatus.loading));
    await _sendCode(params, emit);
  }

  Future<void> _sendCode(RegisterParams params, Emitter<RegisterState> emit) async {
    final result = await _register(params);
    result.fold(
      (failure) => emit(
        state.copyWith(status: RequestStatus.failure, error: failure.message),
      ),
      (_) => emit(
        state.copyWith(status: RequestStatus.initial, step: RegisterStep.code),
      ),
    );
  }

  Future<void> _onCodeSubmitted(
    RegisterCodeSubmitted event,
    Emitter<RegisterState> emit,
  ) async {
    final params = state.params;
    if (params == null || state.isLoading) return;
    emit(state.copyWith(status: RequestStatus.loading));

    final result = await _verify(
      VerifyRegisterParams(register: params, code: event.code),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(status: RequestStatus.failure, error: failure.message),
      ),
      (_) => emit(
        state.copyWith(status: RequestStatus.success),
      ),
    );
  }

  void _onEditRequested(RegisterEditRequested event, Emitter<RegisterState> emit) {
    emit(state.copyWith(step: RegisterStep.form, status: RequestStatus.initial));
  }
}
