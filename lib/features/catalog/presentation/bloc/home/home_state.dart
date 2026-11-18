part of 'home_bloc.dart';

class HomeState extends Equatable {
  /// "Ommabop xizmatlar" filtri. `null` — barcha kategoriyalar.
  final int? selectedId;
  final RequestStatus topStatus;
  final List<ServiceEntity> topServices;
  final String? error;

  const HomeState({
    this.selectedId,
    this.topStatus = RequestStatus.initial,
    this.topServices = const [],
    this.error,
  });

  static const Object _unset = Object();

  HomeState copyWith({
    Object? selectedId = _unset, // null ham qiymat ("Barchasi")
    RequestStatus? topStatus,
    List<ServiceEntity>? topServices,
    String? error,
  }) {
    return HomeState(
      selectedId: identical(selectedId, _unset) ? this.selectedId : selectedId as int?,
      topStatus: topStatus ?? this.topStatus,
      topServices: topServices ?? this.topServices,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [selectedId, topStatus, topServices, error];
}
