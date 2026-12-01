part of 'map_picker_bloc.dart';

sealed class MapPickerEvent extends Equatable {
  const MapPickerEvent();

  @override
  List<Object?> get props => [];
}

/// Sahifa ochildi. [initial] bo'lmasa — joriy joylashuvga harakat qilinadi.
class MapPickerStarted extends MapPickerEvent {
  final GeoPoint? initial;

  const MapPickerStarted(this.initial);

  @override
  List<Object?> get props => [initial];
}

/// Xarita surilmoqda (manzil yangilanishini kutamiz).
class MapPickerCameraMoving extends MapPickerEvent {
  const MapPickerCameraMoving();
}

/// Xarita to'xtadi — markazdagi nuqta manzilini aniqlaymiz.
class MapPickerCameraIdle extends MapPickerEvent {
  final GeoPoint point;

  const MapPickerCameraIdle(this.point);

  @override
  List<Object?> get props => [point];
}

class MapPickerMyLocationRequested extends MapPickerEvent {
  const MapPickerMyLocationRequested();
}

/// Manzil matni bo'yicha qidirish.
class MapPickerSearchSubmitted extends MapPickerEvent {
  final String query;

  const MapPickerSearchSubmitted(this.query);

  @override
  List<Object?> get props => [query];
}

/// Qidiruv maydoni: matn (darhol) — tozalash tugmasi uchun.
class MapPickerSearchTextChanged extends MapPickerEvent {
  final String text;

  const MapPickerSearchTextChanged(this.text);

  @override
  List<Object?> get props => [text];
}

/// Qidiruv maydoni fokusi o'zgardi.
class MapPickerSearchFocusChanged extends MapPickerEvent {
  final bool focused;

  const MapPickerSearchFocusChanged(this.focused);

  @override
  List<Object?> get props => [focused];
}

/// Qidiruv matni o'zgardi (natijalar 350 ms dan keyin yuklanadi).
class MapPickerQueryChanged extends MapPickerEvent {
  final String query;

  const MapPickerQueryChanged(this.query);

  @override
  List<Object?> get props => [query];
}

/// Natijalardan biri tanlandi (dizayn 7.2c).
class MapPickerSuggestionSelected extends MapPickerEvent {
  final AddressSuggestion suggestion;

  const MapPickerSuggestionSelected(this.suggestion);

  @override
  List<Object?> get props => [suggestion];
}

/// Qidiruv yopildi ("✕" yoki "Xaritadan belgilash").
class MapPickerSearchClosed extends MapPickerEvent {
  const MapPickerSearchClosed();
}
