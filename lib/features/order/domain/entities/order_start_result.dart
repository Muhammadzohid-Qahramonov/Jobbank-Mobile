import '../../../../src.dart';

/// `/service/{id}/order` javobi: SMS tasdiq kerakmi yoki buyurtma
/// darhol qabul qilindimi.
class OrderStartResult extends Equatable {
  final bool needsVerification;

  /// Server qaytargan telefon (SMS shu raqamga yuborilgan).
  final String? phone;

  /// Server yaratgan buyurtma ID (`data.order.id`) — raqami `JB-{id}`.
  final int? orderId;

  const OrderStartResult({required this.needsVerification, this.phone, this.orderId});

  @override
  List<Object?> get props => [needsVerification, phone, orderId];
}
