part of 'home_bloc.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

/// Sahifa ochildi.
class HomeStarted extends HomeEvent {
  const HomeStarted();
}

/// Pull-to-refresh (tanlangan filtr saqlanadi).
class HomeRefreshed extends HomeEvent {
  /// Pastga tortib yangilash tugaganini bildiradi ([refreshAndWait]).
  final Completer<void>? done;

  const HomeRefreshed({this.done});
}

/// "Eng ko'p chaqirilayotgan xizmatlar" filtri: `null` — barchasi.
class HomeTopFilterChanged extends HomeEvent {
  final int? categoryId;

  const HomeTopFilterChanged(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}
