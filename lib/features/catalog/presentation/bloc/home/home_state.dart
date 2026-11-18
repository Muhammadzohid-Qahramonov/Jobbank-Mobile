part of 'home_bloc.dart';

class HomeState extends Equatable {
  final RequestStatus bannersStatus;
  final List<BannerEntity> banners;
  final RequestStatus popularStatus;
  final List<CategoryEntity> popular;

  /// "Eng ko'p chaqirilayotgan" filtri. `null` — barcha kategoriyalar.
  final int? selectedId;
  final RequestStatus topStatus;
  final List<ServiceEntity> topServices;
  final String? error;

  const HomeState({
    this.bannersStatus = RequestStatus.initial,
    this.banners = const [],
    this.popularStatus = RequestStatus.initial,
    this.popular = const [],
    this.selectedId,
    this.topStatus = RequestStatus.initial,
    this.topServices = const [],
    this.error,
  });

  CategoryEntity? get selected => byId(selectedId);

  CategoryEntity? byId(int? id) {
    for (final item in popular) {
      if (item.id == id) return item;
    }
    return null;
  }

  static const Object _unset = Object();

  HomeState copyWith({
    RequestStatus? bannersStatus,
    List<BannerEntity>? banners,
    RequestStatus? popularStatus,
    List<CategoryEntity>? popular,
    Object? selectedId = _unset, // null ham qiymat ("Barchasi")
    RequestStatus? topStatus,
    List<ServiceEntity>? topServices,
    String? error,
  }) {
    return HomeState(
      bannersStatus: bannersStatus ?? this.bannersStatus,
      banners: banners ?? this.banners,
      popularStatus: popularStatus ?? this.popularStatus,
      popular: popular ?? this.popular,
      selectedId: identical(selectedId, _unset) ? this.selectedId : selectedId as int?,
      topStatus: topStatus ?? this.topStatus,
      topServices: topServices ?? this.topServices,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [
        bannersStatus,
        banners,
        popularStatus,
        popular,
        selectedId,
        topStatus,
        topServices,
        error,
      ];
}
