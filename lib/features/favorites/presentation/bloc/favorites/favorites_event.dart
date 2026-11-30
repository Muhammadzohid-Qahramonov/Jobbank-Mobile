part of 'favorites_bloc.dart';

sealed class FavoritesEvent extends Equatable {
  const FavoritesEvent();

  @override
  List<Object?> get props => [];
}

/// Ilova ishga tushganda saqlangan sevimlilarni yuklash.
class FavoritesStarted extends FavoritesEvent {
  /// Pastga tortib yangilash tugaganini bildiradi ([refreshAndWait]).
  final Completer<void>? done;

  const FavoritesStarted({this.done});
}

/// ♡ bosilganda: qo'shish yoki olib tashlash.
class FavoriteToggled extends FavoritesEvent {
  final ServiceEntity service;

  const FavoriteToggled(this.service);

  @override
  List<Object?> get props => [service];
}

/// Barcha sevimlilarni o'chirish.
class FavoritesCleared extends FavoritesEvent {
  const FavoritesCleared();
}
