part of 'favorites_bloc.dart';

class FavoritesState extends Equatable {
  final List<ServiceEntity> items;
  final bool loaded;

  const FavoritesState({this.items = const [], this.loaded = false});

  int get count => items.length;

  bool contains(int serviceId) => items.any((e) => e.id == serviceId);

  FavoritesState copyWith({List<ServiceEntity>? items, bool? loaded}) {
    return FavoritesState(
      items: items ?? this.items,
      loaded: loaded ?? this.loaded,
    );
  }

  @override
  List<Object?> get props => [items, loaded];
}
