import '../../../../../src.dart';

/// Manzil formasi: xaritadagi nuqta, nomi (chiplar uchun), "asosiy" belgisi
/// va saqlash holati ([pending] — saqlanayotgan manzil).
class AddressFormState extends Equatable {
  final PickedLocation? location;
  final String title;
  final bool isDefault;
  final bool saving;
  final AddressEntity? pending;

  const AddressFormState({
    this.location,
    this.title = '',
    this.isDefault = false,
    this.saving = false,
    this.pending,
  });

  AddressFormState copyWith({
    PickedLocation? location,
    String? title,
    bool? isDefault,
    bool? saving,
    AddressEntity? pending,
  }) {
    return AddressFormState(
      location: location ?? this.location,
      title: title ?? this.title,
      isDefault: isDefault ?? this.isDefault,
      saving: saving ?? this.saving,
      pending: pending ?? this.pending,
    );
  }

  @override
  List<Object?> get props => [location, title, isDefault, saving, pending];
}

class AddressFormCubit extends Cubit<AddressFormState> {
  AddressFormCubit([AddressEntity? initial])
      : super(initial == null
            ? const AddressFormState()
            : AddressFormState(
                location: PickedLocation(point: initial.point, address: initial.address),
                title: initial.title,
                isDefault: initial.isDefault,
              ));

  void location(PickedLocation value) => emit(state.copyWith(location: value));

  void title(String value) {
    if (value != state.title) emit(state.copyWith(title: value));
  }

  void isDefault(bool value) => emit(state.copyWith(isDefault: value));

  /// Saqlash boshlandi.
  void saving(AddressEntity address) => emit(state.copyWith(saving: true, pending: address));

  /// Server javobi keldi.
  void saved() => emit(state.copyWith(saving: false));
}
