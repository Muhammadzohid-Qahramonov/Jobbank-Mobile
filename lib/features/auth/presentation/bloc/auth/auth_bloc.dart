import '../../../../../src.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Ilova darajasidagi sessiya holati (main.dart'da beriladi).
@injectable
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final GetCurrentUserUseCase _getCurrentUser;
  final LogoutUseCase _logout;

  AuthBloc(this._getCurrentUser, this._logout) : super(const AuthState()) {
    on<AuthCheckRequested>(_onCheck);
    on<AuthUserChanged>(_onUserChanged);
    on<AuthLogoutRequested>(_onLogout);
  }

  /// Token bo'lsa `GET /user/profile` so'raladi. Avval `unknown` holati
  /// chiqariladi — splash natijani kutib turishi uchun.
  Future<void> _onCheck(AuthCheckRequested event, Emitter<AuthState> emit) async {
    emit(const AuthState());
    final result = await _getCurrentUser(const NoParams());
    result.fold(
      (_) => emit(const AuthState.unauthenticated()),
      (user) => emit(
        user == null
            ? const AuthState.unauthenticated()
            : AuthState.authenticated(user),
      ),
    );
  }

  void _onUserChanged(AuthUserChanged event, Emitter<AuthState> emit) {
    emit(AuthState.authenticated(event.user));
  }

  Future<void> _onLogout(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    await _logout(const NoParams());
    emit(const AuthState.unauthenticated());
  }
}
