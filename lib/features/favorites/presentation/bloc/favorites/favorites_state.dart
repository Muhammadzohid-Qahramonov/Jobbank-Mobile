part of 'favorites_bloc.dart';

class FavoritesState extends Equatable {
  final List<ServiceEntity> items;
  final bool loaded;

  /// So'rovi hali tugamagan xizmatlar (♡ ular uchun qayta bosilmaydi).
  final Set<int> pending;

  /// Oxirgi xato matni va hisoblagich — har yangi xatoda bir marta
  /// ko'rsatish uchun (main.dart).
  final String? error;
  final int errorSeq;

  const FavoritesState({
    this.items = const [],
    this.loaded = false,
    this.pending = const {},
    this.error,
    this.errorSeq = 0,
  });

  int get count => items.length;

  bool contains(int serviceId) => items.any((e) => e.id == serviceId);

  FavoritesState copyWith({
    List<ServiceEntity>? items,
    bool? loaded,
    Set<int>? pending,
    String? error,
    int? errorSeq,
  }) {
    return FavoritesState(
      items: items ?? this.items,
      loaded: loaded ?? this.loaded,
      pending: pending ?? this.pending,
      error: error ?? this.error,
      errorSeq: errorSeq ?? this.errorSeq,
    );
  }

  @override
  List<Object?> get props => [items, loaded, pending, error, errorSeq];
}
