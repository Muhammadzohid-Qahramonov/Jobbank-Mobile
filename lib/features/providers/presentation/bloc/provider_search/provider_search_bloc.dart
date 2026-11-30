import 'dart:async';

import '../../../../../src.dart';

part 'provider_search_event.dart';
part 'provider_search_state.dart';

/// Qidiruv sahifasidagi "Xodimlar" natijalari.
@injectable
class ProviderSearchBloc extends Bloc<ProviderSearchEvent, ProviderSearchState> {
  final SearchProvidersUseCase _search;
  int _requestId = 0;

  ProviderSearchBloc(this._search) : super(const ProviderSearchState()) {
    on<ProviderSearchRequested>(_onRequested);
  }

  Future<void> _onRequested(
    ProviderSearchRequested event,
    Emitter<ProviderSearchState> emit,
  ) async {
    final keywords = event.keywords.trim();
    final requestId = ++_requestId;
    // Yangilashda (done) eski natijalar skeleton bilan almashtirilmaydi.
    if (event.done == null) {
      emit(ProviderSearchState(status: RequestStatus.loading, keywords: keywords));
    }
    try {
      final result = await _search(keywords);
      if (requestId != _requestId) return; // eskirgan javob

      result.fold(
        (failure) => emit(state.copyWith(
          status: RequestStatus.failure,
          error: failure.message,
        )),
        (items) => emit(state.copyWith(status: RequestStatus.success, items: items)),
      );
    } finally {
      event.done.finish();
    }
  }
}
