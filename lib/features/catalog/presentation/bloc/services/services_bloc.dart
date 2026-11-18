import '../../../../../src.dart';

part 'services_event.dart';
part 'services_state.dart';

@injectable
class ServicesBloc extends Bloc<ServicesEvent, ServicesState> {
  final GetServicesUseCase _getServices;

  ServicesBloc(this._getServices) : super(const ServicesState()) {
    on<ServicesStarted>(_onStarted);
    on<ServicesNextPageRequested>(_onNextPage);
    on<ServicesRefreshed>(_onRefreshed);
  }

  Future<void> _onStarted(
    ServicesStarted event,
    Emitter<ServicesState> emit,
  ) async {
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
    await _fetch(emit, page: 1, replace: true);
  }

  Future<void> _onNextPage(
    ServicesNextPageRequested event,
    Emitter<ServicesState> emit,
  ) async {
    if (!state.hasMore ||
        state.loadingMore ||
        state.status == ServicesStatus.loading) {
      return;
    }
    emit(state.copyWith(loadingMore: true));
    await _fetch(emit, page: state.page + 1, replace: false);
  }

  Future<void> _fetch(
    Emitter<ServicesState> emit, {
    required int page,
    required bool replace,
  }) async {
    final result = await _getServices(
      GetServicesParams(
        categoryId: state.categoryId,
        keywords: state.keywords,
        page: page,
        filter: state.filter,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ServicesStatus.failure,
          loadingMore: false,
          error: failure.message,
        ),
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
        ),
      ),
    );
  }
}
