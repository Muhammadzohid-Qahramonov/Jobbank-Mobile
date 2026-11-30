import 'dart:async';

import '../../../../../src.dart';

part 'addresses_event.dart';
part 'addresses_state.dart';

/// Saqlangan manzillar. main.dart'da beriladi — "Manzillarim" sahifasi va
/// buyurtma sahifasi bir xil ro'yxatni ko'radi.
@injectable
class AddressesBloc extends Bloc<AddressesEvent, AddressesState> {
  final GetAddressesUseCase _get;
  final SaveAddressUseCase _save;
  final DeleteAddressUseCase _delete;
  final SetDefaultAddressUseCase _setDefault;

  AddressesBloc(this._get, this._save, this._delete, this._setDefault)
      : super(const AddressesState()) {
    on<AddressesStarted>(_onStarted);
    on<AddressSaved>(_onSaved);
    on<AddressDeleted>(_onDeleted);
    on<AddressDefaultSet>(_onDefaultSet);
  }

  Future<void> _onStarted(AddressesStarted event, Emitter<AddressesState> emit) async {
    try {
      final result = await _get(const NoParams());
      result.fold(
        (failure) => emit(state.copyWith(loaded: true, error: failure.message)),
        (items) => emit(state.copyWith(items: items, loaded: true)),
      );
    } finally {
      event.done.finish();
    }
  }

  Future<void> _onSaved(AddressSaved event, Emitter<AddressesState> emit) async {
    emit(state.copyWith(actionStatus: RequestStatus.loading));
    final result = await _save(event.address);
    _emitResult(result.fold((f) => (null, f.message), (items) => (items, null)), emit);
  }

  Future<void> _onDeleted(AddressDeleted event, Emitter<AddressesState> emit) async {
    final result = await _delete(event.id);
    _emitResult(result.fold((f) => (null, f.message), (items) => (items, null)), emit);
  }

  /// Optimistik: asosiy manzil darhol almashadi (bosh sahifadagi joylashuv
  /// ham), so'ng saqlanadi. Xato bo'lsa — avvalgi holatga qaytadi.
  Future<void> _onDefaultSet(AddressDefaultSet event, Emitter<AddressesState> emit) async {
    final before = state.items;
    if (!before.any((e) => e.id == event.id)) return;
    emit(state.copyWith(
      items: [for (final e in before) e.copyWith(isDefault: e.id == event.id)],
      actionStatus: RequestStatus.loading,
    ));
    final result = await _setDefault(event.id);
    result.fold(
      (failure) => emit(state.copyWith(
        items: before,
        actionStatus: RequestStatus.failure,
        error: failure.message,
      )),
      (items) => emit(state.copyWith(
        items: items,
        loaded: true,
        actionStatus: RequestStatus.success,
      )),
    );
  }

  void _emitResult(
    (List<AddressEntity>?, String?) result,
    Emitter<AddressesState> emit,
  ) {
    final (items, error) = result;
    if (items == null) {
      emit(state.copyWith(actionStatus: RequestStatus.failure, error: error));
    } else {
      emit(state.copyWith(
        items: items,
        loaded: true,
        actionStatus: RequestStatus.success,
      ));
    }
  }
}
