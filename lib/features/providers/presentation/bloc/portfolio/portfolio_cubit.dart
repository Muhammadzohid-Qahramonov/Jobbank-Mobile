import '../../../../../src.dart';

/// Ustaning portfoliosi (sahifalab). [error] — ro'yxat bo'sh paytdagi xato
/// (ekranda); ro'yxat bor paytdagi yangilash xatosi — [toast] ([toastSeq]
/// oshadi).
class PortfolioState extends Equatable {
  final List<PortfolioItemEntity> items;
  final int page;
  final bool hasMore;
  final bool loading;
  final String? error;
  final String? toast;
  final int toastSeq;

  const PortfolioState({
    this.items = const [],
    this.page = 0,
    this.hasMore = true,
    this.loading = false,
    this.error,
    this.toast,
    this.toastSeq = 0,
  });

  PortfolioState copyWith({
    List<PortfolioItemEntity>? items,
    int? page,
    bool? hasMore,
    bool? loading,
    String? Function()? error,
    String? toast,
    int? toastSeq,
  }) {
    return PortfolioState(
      items: items ?? this.items,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      loading: loading ?? this.loading,
      error: error != null ? error() : this.error,
      toast: toast ?? this.toast,
      toastSeq: toastSeq ?? this.toastSeq,
    );
  }

  @override
  List<Object?> get props => [items, page, hasMore, loading, error, toast, toastSeq];
}

/// `GET /public/providers/{id}/portfolio` — 12 tadan.
class PortfolioCubit extends Cubit<PortfolioState> {
  final GetProviderPortfolioUseCase _get;
  final int providerId;

  PortfolioCubit(this._get, this.providerId) : super(const PortfolioState());

  /// Keyingi sahifa ([retry] — xatodan keyin qayta urinish).
  Future<void> loadMore({bool retry = false}) async {
    if (state.loading || !state.hasMore) return;
    emit(state.copyWith(loading: true, error: retry ? () => null : null));
    final next = state.page + 1;
    final result = await _get(PortfolioParams(providerId, next));
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(loading: false, error: () => failure.message)),
      (page) {
        final known = {for (final e in state.items) e.id};
        emit(state.copyWith(
          loading: false,
          error: () => null,
          page: next,
          hasMore: page.hasMore,
          items: [...state.items, ...page.items.where((e) => !known.contains(e.id))],
        ));
      },
    );
  }

  /// Pastga tortib yangilash: birinchi sahifa qayta olinadi va ro'yxat
  /// almashadi (eskisi yangisi kelguncha ko'rinib turadi).
  Future<void> refresh() async {
    if (state.loading) return;
    emit(state.copyWith(loading: true));
    final result = await _get(PortfolioParams(providerId, 1));
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.items.isEmpty
          ? state.copyWith(loading: false, error: () => failure.message)
          : state.copyWith(loading: false, toast: failure.message, toastSeq: state.toastSeq + 1)),
      (page) => emit(state.copyWith(
        loading: false,
        error: () => null,
        page: 1,
        hasMore: page.hasMore,
        items: page.items,
      )),
    );
  }
}
