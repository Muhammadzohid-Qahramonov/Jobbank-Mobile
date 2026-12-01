part of 'map_picker_bloc.dart';

/// Manzil qidiruvi paneli (dizayn 7.2b / 7.2d).
enum AddressSearchStatus { idle, loading, results, empty }

class MapPickerState extends Equatable {
  /// Xarita markazidagi (pin ostidagi) nuqta.
  final GeoPoint center;

  /// Aniqlangan manzil (bo'sh — aniqlanmadi).
  final String address;
  final bool resolving;
  final bool locating;

  /// Kamerani shu nuqtaga surish kerak ([moveId] o'zgarganda).
  final GeoPoint? moveTarget;
  final int moveId;

  /// Joylashuv xatosi (UI tarjima qilib ko'rsatadi).
  final LocationErrorReason? locationError;

  /// Qidiruv ketmoqda.
  final bool searching;

  /// Qidiruv natija bermaganda oshadi (UI xabar ko'rsatadi).
  final int notFoundId;

  final String query;
  final List<AddressSuggestion> suggestions;
  final AddressSearchStatus searchStatus;

  /// Qidiruv maydonidagi matn (darhol, debounce'siz) va fokus.
  final String searchText;
  final bool searchFocused;

  const MapPickerState({
    this.center = GeoPoint.tashkent,
    this.address = '',
    this.resolving = false,
    this.locating = false,
    this.moveTarget,
    this.moveId = 0,
    this.locationError,
    this.searching = false,
    this.notFoundId = 0,
    this.query = '',
    this.suggestions = const [],
    this.searchStatus = AddressSearchStatus.idle,
    this.searchText = '',
    this.searchFocused = false,
  });

  bool get canConfirm => !resolving && address.isNotEmpty;

  MapPickerState copyWith({
    GeoPoint? center,
    String? address,
    bool? resolving,
    bool? locating,
    GeoPoint? moveTarget,
    int? moveId,
    LocationErrorReason? locationError,
    bool? searching,
    int? notFoundId,
    String? query,
    List<AddressSuggestion>? suggestions,
    AddressSearchStatus? searchStatus,
    String? searchText,
    bool? searchFocused,
  }) {
    return MapPickerState(
      center: center ?? this.center,
      address: address ?? this.address,
      resolving: resolving ?? this.resolving,
      locating: locating ?? this.locating,
      moveTarget: moveTarget ?? this.moveTarget,
      moveId: moveId ?? this.moveId,
      locationError: locationError,
      searching: searching ?? this.searching,
      notFoundId: notFoundId ?? this.notFoundId,
      query: query ?? this.query,
      suggestions: suggestions ?? this.suggestions,
      searchStatus: searchStatus ?? this.searchStatus,
      searchText: searchText ?? this.searchText,
      searchFocused: searchFocused ?? this.searchFocused,
    );
  }

  @override
  List<Object?> get props =>
      [
        center,
        address,
        resolving,
        locating,
        moveTarget,
        moveId,
        locationError,
        searching,
        notFoundId,
        query,
        suggestions,
        searchStatus,
        searchText,
        searchFocused,
      ];
}
