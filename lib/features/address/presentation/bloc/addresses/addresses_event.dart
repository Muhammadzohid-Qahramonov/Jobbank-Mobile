part of 'addresses_bloc.dart';

sealed class AddressesEvent extends Equatable {
  const AddressesEvent();

  @override
  List<Object?> get props => [];
}

class AddressesStarted extends AddressesEvent {
  const AddressesStarted();
}

/// Qo'shish yoki tahrirlash.
class AddressSaved extends AddressesEvent {
  final AddressEntity address;

  const AddressSaved(this.address);

  @override
  List<Object?> get props => [address];
}

class AddressDeleted extends AddressesEvent {
  final String id;

  const AddressDeleted(this.id);

  @override
  List<Object?> get props => [id];
}

class AddressDefaultSet extends AddressesEvent {
  final String id;

  const AddressDefaultSet(this.id);

  @override
  List<Object?> get props => [id];
}
