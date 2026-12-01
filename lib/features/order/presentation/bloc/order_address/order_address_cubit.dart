import '../../../../../src.dart';

/// Buyurtma manzili: kirgan foydalanuvchining saqlangan manzili yoki
/// mehmon xaritadan tanlagan joy; [error] — yuborishda manzil yo'q.
class OrderAddressState extends Equatable {
  final AddressEntity? address;
  final PickedLocation? picked;
  final bool error;

  const OrderAddressState({this.address, this.picked, this.error = false});

  @override
  List<Object?> get props => [address, picked, error];
}

class OrderAddressCubit extends Cubit<OrderAddressState> {
  OrderAddressCubit(AddressEntity? initial) : super(OrderAddressState(address: initial));

  /// Saqlangan manzil tanlandi.
  void select(AddressEntity? address) =>
      emit(OrderAddressState(address: address, picked: state.picked));

  /// Manzillar ro'yxati yangilandi — tanlangan manzilning yangi nusxasi
  /// (o'chirilgan bo'lsa — asosiy manzil). Xato holati o'zgarmaydi.
  void sync(AddressEntity? address) =>
      emit(OrderAddressState(address: address, picked: state.picked, error: state.error));

  /// Mehmon xaritadan joy tanladi.
  void pick(PickedLocation location) =>
      emit(OrderAddressState(address: state.address, picked: location));

  /// Yuborishda: manzil bormi.
  void validate({required bool hasAddress}) =>
      emit(OrderAddressState(address: state.address, picked: state.picked, error: !hasAddress));
}
