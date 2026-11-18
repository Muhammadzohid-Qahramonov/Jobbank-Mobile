import '../../../../../src.dart';

part 'home_event.dart';
part 'home_state.dart';

/// Bosh sahifa: bannerlar, "Ommabop xizmatlar" (backend'dagi haqiqiy
/// kategoriyalar) va eng ko'p chaqirilayotgan xizmatlar (filtr bilan).
@injectable
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetBannersUseCase _getBanners;
  final GetCategoriesUseCase _getCategories;
  final GetTopServicesUseCase _getTop;

  /// Filtr tez-tez almashtirilganda eski javoblarni tashlab yuborish uchun.
  int _topRequestId = 0;

  HomeBloc(this._getBanners, this._getCategories, this._getTop)
      : super(const HomeState()) {
    on<HomeStarted>(_onStarted);
    on<HomeRefreshed>(_onRefreshed);
    on<HomeTopFilterChanged>(_onTopFilterChanged);
  }

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    emit(state.copyWith(
      bannersStatus: RequestStatus.loading,
      popularStatus: RequestStatus.loading,
    ));
    await _loadAll(emit);
  }

  Future<void> _onRefreshed(HomeRefreshed event, Emitter<HomeState> emit) =>
      _loadAll(emit);

  Future<void> _loadAll(Emitter<HomeState> emit) async {
    await Future.wait([
      _loadBanners(emit),
      _loadCategories(emit),
      _loadTop(emit, state.selectedId),
    ]);
  }

  Future<void> _loadBanners(Emitter<HomeState> emit) async {
    final result = await _getBanners(const NoParams());
    result.fold(
      // Bannerlar yuklanmasa sahifa ishlayveradi — shunchaki ko'rsatilmaydi.
      (_) => emit(state.copyWith(bannersStatus: RequestStatus.failure)),
      (banners) => emit(state.copyWith(
        bannersStatus: RequestStatus.success,
        banners: banners,
      )),
    );
  }

  Future<void> _loadCategories(Emitter<HomeState> emit) async {
    final result = await _getCategories(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(
        popularStatus: RequestStatus.failure,
        error: failure.message,
      )),
      (items) {
        // Tanlangan kategoriya endi yo'q bo'lsa — "Barchasi"ga qaytamiz.
        final keep = items.any((e) => e.id == state.selectedId);
        emit(state.copyWith(
          popularStatus: RequestStatus.success,
          popular: items,
          selectedId: keep ? state.selectedId : null,
        ));
      },
    );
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
    final result = await _getTop(GetTopServicesParams(categoryId: categoryId));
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
