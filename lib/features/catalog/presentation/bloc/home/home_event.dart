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
  const HomeRefreshed();
}

/// "Eng ko'p chaqirilayotgan xizmatlar" filtri: `null` — barchasi.
class HomeTopFilterChanged extends HomeEvent {
  final int? categoryId;

  const HomeTopFilterChanged(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}
