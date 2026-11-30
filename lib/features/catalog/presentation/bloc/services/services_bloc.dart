import 'dart:async';

import '../../../../../src.dart';

part 'services_event.dart';
part 'services_state.dart';

@injectable
class ServicesBloc extends Bloc<ServicesEvent, ServicesState> {
  final GetServicesUseCase _getServices;

  /// Har yangi ro'yxat (qidiruv / filtr) uchun oshadi: eski so'rov javobi
  /// yangi ro'yxat ustiga yozilmasligi uchun.
  int _generation = 0;

  ServicesBloc(this._getServices) : super(const ServicesState()) {
    on<ServicesStarted>(_onStarted);
    on<ServicesNextPageRequested>(_onNextPage);
    on<ServicesRefreshed>(_onRefreshed);
  }

  Future<void> _onStarted(
    ServicesStarted event,
    Emitter<ServicesState> emit,
  ) async {
    // Xuddi shu ro'yxat allaqachon yuklanayotgan bo'lsa — takroriy so'rov yo'q.
    if (state.status == ServicesStatus.loading &&
        state.categoryId == event.categoryId &&
        state.keywords == event.keywords &&
        state.filter == event.filter) {
      return;
    }
    _generation++;
    emit(
      ServicesState(
        status: ServicesStatus.loading,
        categoryId: event.categoryId,
        keywords: event.keywords,
        filter: event.filter,
      ),
    );
    await _fetch(emit, page: 1, replace: true);
  }

  Future<void> _onRefreshed(
    ServicesRefreshed event,
    Emitter<ServicesState> emit,
  ) async {
    _generation++;
    try {
      await _fetch(emit, page: 1, replace: true);
    } finally {
      event.done.finish();
    }
  }

  Future<void> _onNextPage(
    ServicesNextPageRequested event,
    Emitter<ServicesState> emit,
  ) async {
    // Keyingi sahifa xato bo'lgan bo'lsa — avtomatik qayta so'ralmaydi,
    // faqat "Qayta urinish" (retry) bilan.
    if (!state.hasMore ||
        state.loadingMore ||
        state.status == ServicesStatus.loading ||
        (state.loadMoreFailed && !event.retry)) {
      return;
    }
    emit(state.copyWith(loadingMore: true, loadMoreFailed: false));
    await _fetch(emit, page: state.page + 1, replace: false);
  }

  Future<void> _fetch(
    Emitter<ServicesState> emit, {
    required int page,
    required bool replace,
  }) async {
    final generation = _generation;
    final result = await _getServices(
      GetServicesParams(
        categoryId: state.categoryId,
        keywords: state.keywords,
        page: page,
        filter: state.filter,
      ),
    );

    if (generation != _generation) return; // eskirgan javob

    result.fold(
      (failure) => emit(
        replace
            ? state.copyWith(
                status: ServicesStatus.failure,
                loadingMore: false,
                error: failure.message,
              )
            // Keyingi sahifa xatosi: ro'yxat joyida qoladi, pastda "Qayta urinish".
            : state.copyWith(loadingMore: false, loadMoreFailed: true, error: failure.message),
      ),
      (data) => emit(
        state.copyWith(
          status: ServicesStatus.success,
          services: replace
              ? data.services
              : [...state.services, ...data.services],
          hasMore: data.hasMore,
          totalCount: data.totalCount,
          page: page,
          loadingMore: false,
          loadMoreFailed: false,
        ),
      ),
    );
  }
}
