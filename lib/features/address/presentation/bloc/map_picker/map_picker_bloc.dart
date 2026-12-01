import '../../../../../src.dart';

part 'map_picker_event.dart';
part 'map_picker_state.dart';

/// Xaritadan manzil tanlash: markazdagi pin ostidagi joy manzilini aniqlaydi.
@injectable
class MapPickerBloc extends Bloc<MapPickerEvent, MapPickerState> {
  final GetCurrentLocationUseCase _getLocation;
  final ReverseGeocodeUseCase _reverseGeocode;
  final SearchAddressUseCase _searchAddress;

  /// Eskirgan geokod javoblarini e'tiborsiz qoldirish uchun.
  int _requestId = 0;

  /// Natijadan tanlangan nuqta — kamera shu yerga to'xtaganda tanlangan
  /// manzil saqlanadi (qayta geokod qilinmaydi).
  GeoPoint? _selected;

  MapPickerBloc(this._getLocation, this._reverseGeocode, this._searchAddress)
      : super(const MapPickerState()) {
    on<MapPickerStarted>(_onStarted);
    on<MapPickerCameraMoving>(_onMoving);
    on<MapPickerCameraIdle>(_onIdle);
    on<MapPickerMyLocationRequested>(_onMyLocation);
    on<MapPickerSearchSubmitted>(_onSearch);
    on<MapPickerQueryChanged>(
      _onQueryChanged,
      transformer: (events, mapper) =>
          events.debounceTime(const Duration(milliseconds: 350)).switchMap(mapper),
    );
    on<MapPickerSuggestionSelected>(_onSelected);
    on<MapPickerSearchTextChanged>(
      (event, emit) => emit(state.copyWith(searchText: event.text)),
    );
    on<MapPickerSearchFocusChanged>(
      (event, emit) => emit(state.copyWith(searchFocused: event.focused)),
    );
    on<MapPickerSearchClosed>(
      (event, emit) => emit(state.copyWith(
        suggestions: const [],
        searchStatus: AddressSearchStatus.idle,
      )),
    );
  }

  Future<void> _onQueryChanged(
    MapPickerQueryChanged event,
    Emitter<MapPickerState> emit,
  ) async {
    final query = event.query.trim();
    if (query.length < 2) {
      emit(state.copyWith(
        query: query,
        suggestions: const [],
        searchStatus: AddressSearchStatus.idle,
      ));
      return;
    }
    emit(state.copyWith(query: query, searchStatus: AddressSearchStatus.loading));
    final result = await _searchAddress(SearchAddressParams(query, near: state.center));
    if (state.query != query) return; // yangiroq so'rov bor
    final items = result.getOrElse((_) => const <AddressSuggestion>[]);
    emit(state.copyWith(
      suggestions: items,
      searchStatus: items.isEmpty ? AddressSearchStatus.empty : AddressSearchStatus.results,
    ));
  }

  Future<void> _onSelected(
    MapPickerSuggestionSelected event,
    Emitter<MapPickerState> emit,
  ) async {
    final item = event.suggestion;
    var point = item.point;
    if (point == null) {
      // Taklifda nuqta yo'q — to'liq matn bo'yicha aniqlaymiz.
      emit(state.copyWith(searching: true));
      final result = await _searchAddress.resolvePoint(
        item.searchText.isNotEmpty ? item.searchText : item.title,
      );
      point = result.getOrElse((_) => null);
      if (point == null) {
        emit(state.copyWith(searching: false, searchStatus: AddressSearchStatus.empty));
        return;
      }
    }
    _selected = point;
    _requestId++; // jarayondagi geokod javobini bekor qilamiz
    emit(state.copyWith(
      searching: false,
      center: point,
      address: item.fullAddress,
      resolving: false,
      moveTarget: point,
      moveId: state.moveId + 1,
      suggestions: const [],
      searchStatus: AddressSearchStatus.idle,
    ));
  }

  Future<void> _onSearch(
    MapPickerSearchSubmitted event,
    Emitter<MapPickerState> emit,
  ) async {
    final query = event.query.trim();
    if (query.isEmpty) return;
    // "Qidirish" bosilganda — birinchi natija tanlanadi.
    if (state.query == query && state.suggestions.isNotEmpty) {
      add(MapPickerSuggestionSelected(state.suggestions.first));
      return;
    }
    emit(state.copyWith(searching: true, query: query));
    final result = await _searchAddress(SearchAddressParams(query, near: state.center));
    final items = result.getOrElse((_) => const <AddressSuggestion>[]);
    if (items.isEmpty) {
      emit(state.copyWith(
        searching: false,
        suggestions: const [],
        searchStatus: AddressSearchStatus.empty,
      ));
    } else {
      emit(state.copyWith(searching: false));
      add(MapPickerSuggestionSelected(items.first));
    }
  }

  Future<void> _onStarted(MapPickerStarted event, Emitter<MapPickerState> emit) async {
    final initial = event.initial;
    if (initial != null) {
      emit(state.copyWith(
        center: initial,
        moveTarget: initial,
        moveId: state.moveId + 1,
      ));
      return;
    }
    await _locate(emit, silent: true);
  }

  void _onMoving(MapPickerCameraMoving event, Emitter<MapPickerState> emit) {
    if (_selected != null) return; // tanlangan natijaga uchib bormoqda
    if (!state.resolving) emit(state.copyWith(resolving: true));
  }

  Future<void> _onIdle(MapPickerCameraIdle event, Emitter<MapPickerState> emit) async {
    final selected = _selected;
    if (selected != null) {
      _selected = null;
      // Tanlangan natija nuqtasida to'xtadi — tanlangan manzil qoladi.
      if (selected.distanceTo(event.point) < 30) {
        emit(state.copyWith(center: event.point, resolving: false));
        return;
      }
    }
    final requestId = ++_requestId;
    emit(state.copyWith(center: event.point, resolving: true));

    final result = await _reverseGeocode(event.point);
    if (requestId != _requestId) return; // yangiroq so'rov bor

    result.fold(
      (_) => emit(state.copyWith(address: '', resolving: false)),
      (address) => emit(state.copyWith(address: address, resolving: false)),
    );
  }

  Future<void> _onMyLocation(
    MapPickerMyLocationRequested event,
    Emitter<MapPickerState> emit,
  ) async {
    await _locate(emit, silent: false);
  }

  /// [silent] — sahifa ochilganda ruxsat bo'lmasa xato ko'rsatmaymiz.
  Future<void> _locate(Emitter<MapPickerState> emit, {required bool silent}) async {
    emit(state.copyWith(locating: true));
    final result = await _getLocation(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(
        locating: false,
        locationError: (!silent && failure is LocationFailure) ? failure.reason : null,
      )),
      (point) => emit(state.copyWith(
        locating: false,
        center: point,
        moveTarget: point,
        moveId: state.moveId + 1,
      )),
    );
  }
}
