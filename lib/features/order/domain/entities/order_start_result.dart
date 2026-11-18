import '../../../../src.dart';

/// `/service/{id}/order` javobi: SMS tasdiq kerakmi yoki buyurtma
/// darhol qabul qilindimi.
class OrderStartResult extends Equatable {
  final bool needsVerification;

  /// Server qaytargan telefon (SMS shu raqamga yuborilgan).
  final String? phone;

  const OrderStartResult({required this.needsVerification, this.phone});

  @override
  List<Object?> get props => [needsVerification, phone];
}
