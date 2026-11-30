import 'dart:async';

import '../../../../../src.dart';

part 'home_event.dart';
part 'home_state.dart';

/// Bosh sahifa. Serverdan faqat "Ommabop xizmatlar" olinadi (`GET
/// /public/services`); qolgan bloklar statik, joylashuv — [AddressesBloc],
/// bildirishnomalar soni — [NotificationsBloc] dan.
///
/// "Asosiy xizmatlar" kartasi bosilganda kerakli kategoriya keshdan
/// ([GetCategoriesUseCase]) olinadi — bosh sahifa ochilishida so'rov yo'q.
@injectable
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  /// Bosh sahifada 2×3 karta.
  static const int _topLimit = 6;

  final GetTopServicesUseCase _getTop;

  /// Filtr tez-tez almashtirilganda eski javoblarni tashlab yuborish uchun.
  int _topRequestId = 0;

  HomeBloc(this._getTop) : super(const HomeState()) {
    on<HomeStarted>(_onStarted);
    on<HomeRefreshed>(_onRefreshed);
    on<HomeTopFilterChanged>(_onTopFilterChanged);
  }

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    // Bir martadan ortiq chaqirilsa (masalan, qayta qurilishda) — so'rov takrorlanmaydi.
    if (state.topStatus == RequestStatus.loading ||
        state.topStatus == RequestStatus.success) {
      return;
    }
    await _loadTop(emit, state.selectedId);
  }

  Future<void> _onRefreshed(HomeRefreshed event, Emitter<HomeState> emit) async {
    try {
      await _loadTop(emit, state.selectedId);
    } finally {
      event.done.finish();
    }
  }

  Future<void> _onTopFilterChanged(
    HomeTopFilterChanged event,
    Emitter<HomeState> emit,
  ) async {
    if (event.categoryId == state.selectedId &&
        state.topStatus == RequestStatus.success) {
      return;
    }
    emit(state.copyWith(selectedId: event.categoryId));
    await _loadTop(emit, event.categoryId);
  }

  Future<void> _loadTop(Emitter<HomeState> emit, int? categoryId) async {
    final requestId = ++_topRequestId;
    emit(state.copyWith(topStatus: RequestStatus.loading));
    final result = await _getTop(
      GetTopServicesParams(categoryId: categoryId, limit: _topLimit),
    );
    if (requestId != _topRequestId) return; // eskirgan javob

    result.fold(
      (failure) => emit(state.copyWith(
        topStatus: RequestStatus.failure,
        error: failure.message,
      )),
      (services) => emit(state.copyWith(
        topStatus: RequestStatus.success,
        topServices: services,
      )),
    );
  }
}
