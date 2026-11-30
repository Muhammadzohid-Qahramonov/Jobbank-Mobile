import 'dart:async';

import '../../../../../src.dart';

part 'favorites_event.dart';
part 'favorites_state.dart';

/// Ilova darajasida (main.dart'da) bitta nusxada beriladi — shunda ♡ va
/// pastki navigatsiyadagi son hamma joyda bir xil yangilanadi.
@injectable
class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  final GetFavoritesUseCase _getFavorites;
  final ToggleFavoriteUseCase _toggleFavorite;

  FavoritesBloc(this._getFavorites, this._toggleFavorite)
      : super(const FavoritesState()) {
    on<FavoritesStarted>(_onStarted);
    on<FavoriteToggled>(_onToggled);
    on<FavoritesCleared>(_onCleared);
  }

  /// "Tozalash" — barcha sevimlilarni olib tashlash. Ro'yxat darhol
  /// tozalanadi; o'chmay qolganlari xato bilan qaytariladi.
  Future<void> _onCleared(
    FavoritesCleared event,
    Emitter<FavoritesState> emit,
  ) async {
    final removed = List.of(state.items);
    emit(state.copyWith(items: const [], loaded: true));
    final failed = <ServiceEntity>[];
    String? error;
    for (final service in removed) {
      final result = await _toggleFavorite(SetFavoriteParams(service: service, favorite: false));
      result.fold((failure) {
        failed.add(service);
        error = failure.message;
      }, (_) {});
    }
    if (failed.isNotEmpty) {
      emit(state.copyWith(
        items: [...failed, ...state.items],
        error: error,
        errorSeq: state.errorSeq + 1,
      ));
    }
  }

  Future<void> _onStarted(
    FavoritesStarted event,
    Emitter<FavoritesState> emit,
  ) async {
    try {
      final result = await _getFavorites(const NoParams());
      result.fold(
        (_) => emit(state.copyWith(loaded: true)),
        (items) => emit(state.copyWith(items: items, loaded: true)),
      );
    } finally {
      event.done.finish();
    }
  }

  /// ♡ bosildi: avval holat darhol o'zgaradi (optimistik), so'ng so'rov
  /// yuboriladi. Muvaffaqiyatda ekran o'zgarmaydi; xatoda ♡ avvalgi holatiga
  /// qaytadi va xato ko'rsatiladi.
  Future<void> _onToggled(
    FavoriteToggled event,
    Emitter<FavoritesState> emit,
  ) async {
    final service = event.service;
    final id = service.id;
    if (state.pending.contains(id)) return;

    final favorite = !state.contains(id);
    final before = state.items;
    final originalIndex = before.indexWhere((e) => e.id == id);
    emit(state.copyWith(
      items: favorite ? [service, ...before] : before.where((e) => e.id != id).toList(),
      pending: {...state.pending, id},
    ));

    final result = await _toggleFavorite(SetFavoriteParams(service: service, favorite: favorite));
    final pending = {...state.pending}..remove(id);

    result.fold(
      (failure) {
        final current = state.items.where((e) => e.id != id).toList();
        if (!favorite) {
          final index = originalIndex < 0 ? 0 : originalIndex.clamp(0, current.length);
          current.insert(index, service);
        }
        emit(state.copyWith(
          items: current,
          pending: pending,
          error: failure.message,
          errorSeq: state.errorSeq + 1,
        ));
      },
      (_) => emit(state.copyWith(pending: pending)),
    );
  }
}
