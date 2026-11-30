import 'dart:async';

import '../../../../../src.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Ilova darajasidagi sessiya holati (main.dart'da beriladi).
@injectable
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final GetCurrentUserUseCase _getCurrentUser;
  final LogoutUseCase _logout;
  final SavedAccountsStore _accounts;
  final AuthTokenStore _tokens;

  AuthBloc(this._getCurrentUser, this._logout, this._accounts, this._tokens)
      : super(const AuthState()) {
    on<AuthCheckRequested>(_onCheck);
    on<AuthUserChanged>(_onUserChanged);
    on<AuthLogoutRequested>(_onLogout);
    on<AuthAccountSwitched>(_onSwitched);
    on<AuthRefreshed>(_onRefreshed);
  }

  /// Profilni serverdan qayta olish (keshsiz). Xatoda joriy ma'lumot qoladi.
  Future<void> _onRefreshed(AuthRefreshed event, Emitter<AuthState> emit) async {
    try {
      if (!state.isAuthenticated) return;
      ProfileCache.invalidate();
      final result = await _getCurrentUser(const NoParams());
      final user = result.fold((_) => null, (user) => user);
      if (user == null) return;
      emit(AuthState.authenticated(user));
      await _accounts.upsert(user);
    } finally {
      event.done.finish();
    }
  }

  /// Saqlangan boshqa akkauntga o'tish: uning tokeni joriy bo'ladi va profil
  /// serverdan qayta olinadi. Token yaroqsiz bo'lsa akkaunt ro'yxatdan
  /// o'chiriladi va kirish sahifasiga qaytiladi.
  Future<void> _onSwitched(AuthAccountSwitched event, Emitter<AuthState> emit) async {
    if (state.user?.id == event.userId) return;
    final token = await _accounts.tokenOf(event.userId);
    if (token == null || token.isEmpty) {
      // Tokeni yo'q akkaunt — ro'yxatdan olib tashlanadi (oyna yangilanadi).
      await _accounts.remove(event.userId);
      return;
    }
    final previousToken = await _tokens.read();
    // Push tokeni eski akkauntdan uziladi (yangisiga sessiya tinglovchisi ulaydi).
    await sl<PushService>().unregister();
    await _tokens.save(token);
    // Joriy holat (profil sahifasi) o'zgarmay turadi — yangi profil kelguncha.
    final result = await _getCurrentUser(const NoParams());
    // Internet / server xatosi — akkaunt saqlanib qoladi; null — token
    // yaroqsiz (serverda bekor qilingan), akkaunt ro'yxatdan o'chiriladi.
    final failed = result.isLeft();
    final user = result.fold((_) => null, (user) => user);
    if (user == null) {
      if (!failed) await _accounts.remove(event.userId);
      // Oldingi sessiya tiklanadi.
      if (previousToken != null && previousToken.isNotEmpty) {
        await _tokens.save(previousToken);
        sl<PushService>().syncToken();
      } else {
        await _tokens.clear();
        emit(const AuthState.unauthenticated());
      }
      return;
    }
    await _accounts.upsert(user);
    emit(AuthState.authenticated(user));
  }

  /// Token bo'lsa `GET /user/profile` so'raladi. Avval `unknown` holati
  /// chiqariladi — splash natijani kutib turishi uchun.
  Future<void> _onCheck(AuthCheckRequested event, Emitter<AuthState> emit) async {
    emit(const AuthState());
    final result = await _getCurrentUser(const NoParams());
    if (result.isLeft()) {
      // Internet / server xatosi — token saqlangan bo'lsa sessiya saqlanib
      // qoladi: foydalanuvchi oxirgi saqlangan (Hive) ma'lumotlari bilan
      // ko'rsatiladi, mehmon holatiga tushib qolmaydi.
      final cached = await _cachedUser();
      emit(cached == null ? const AuthState.unauthenticated() : AuthState.authenticated(cached));
      return;
    }
    final user = result.fold((_) => null, (user) => user);
    emit(user == null ? const AuthState.unauthenticated() : AuthState.authenticated(user));
    if (user != null) await _accounts.upsert(user);
  }

  /// Joriy tokenga tegishli saqlangan akkaunt (oflayn holat uchun).
  Future<UserEntity?> _cachedUser() async {
    final token = await _tokens.read();
    if (token == null || token.isEmpty) return null;
    for (final account in await _accounts.all()) {
      if (await _accounts.tokenOf(account.id) == token) return account.asUser;
    }
    return null;
  }

  /// Kirish, ro'yxatdan o'tish yoki profil tahriri — saqlangan akkaunt ham
  /// yangilanadi.
  Future<void> _onUserChanged(AuthUserChanged event, Emitter<AuthState> emit) async {
    emit(AuthState.authenticated(event.user));
    await _accounts.upsert(event.user);
  }

  /// Chiqish / hisobni o'chirish: token serverda bekor bo'ladi, shuning uchun
  /// akkaunt saqlanganlar ro'yxatidan ham olib tashlanadi.
  Future<void> _onLogout(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    final id = state.user?.id;
    await _logout(const NoParams());
    if (id != null) await _accounts.remove(id);
    emit(const AuthState.unauthenticated());
  }
}
