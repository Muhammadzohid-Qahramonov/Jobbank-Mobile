part of 'addresses_bloc.dart';

class AddressesState extends Equatable {
  final List<AddressEntity> items;
  final bool loaded;

  /// Oxirgi saqlash/o'chirish natijasi (UI toast ko'rsatishi uchun).
  final RequestStatus actionStatus;
  final String? error;

  const AddressesState({
    this.items = const [],
    this.loaded = false,
    this.actionStatus = RequestStatus.initial,
    this.error,
  });

  AddressEntity? get defaultAddress {
    for (final item in items) {
      if (item.isDefault) return item;
    }
    return items.isEmpty ? null : items.first;
  }

  AddressesState copyWith({
    List<AddressEntity>? items,
    bool? loaded,
    RequestStatus? actionStatus,
    String? error,
  }) {
    return AddressesState(
      items: items ?? this.items,
      loaded: loaded ?? this.loaded,
      actionStatus: actionStatus ?? this.actionStatus,
      error: error,
    );
  }

  @override
  List<Object?> get props => [items, loaded, actionStatus, error];
}
