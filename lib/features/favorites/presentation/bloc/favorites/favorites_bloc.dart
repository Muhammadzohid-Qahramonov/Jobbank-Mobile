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

  /// "Tozalash" — barcha sevimlilarni olib tashlash.
  Future<void> _onCleared(
    FavoritesCleared event,
    Emitter<FavoritesState> emit,
  ) async {
    var items = state.items;
    for (final service in List.of(state.items)) {
      final result = await _toggleFavorite(service);
      result.fold((_) {}, (next) => items = next);
    }
    emit(state.copyWith(items: items, loaded: true));
  }

  Future<void> _onStarted(
    FavoritesStarted event,
    Emitter<FavoritesState> emit,
  ) async {
    final result = await _getFavorites(const NoParams());
    result.fold(
      (_) => emit(state.copyWith(loaded: true)),
      (items) => emit(state.copyWith(items: items, loaded: true)),
    );
  }

  Future<void> _onToggled(
    FavoriteToggled event,
    Emitter<FavoritesState> emit,
  ) async {
    final result = await _toggleFavorite(event.service);
    result.fold(
      (_) {},
      (items) => emit(state.copyWith(items: items, loaded: true)),
    );
  }
}
