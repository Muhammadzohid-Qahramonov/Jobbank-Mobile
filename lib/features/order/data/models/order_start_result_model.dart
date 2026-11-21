import '../../../../src.dart';

class OrderStartResultModel extends OrderStartResult {
  const OrderStartResultModel({required super.needsVerification, super.phone, super.orderId});

  /// Sayt javoblari:
  ///  * `{phone, service_id, name, address}` — SMS kod yuborildi;
  ///  * `{message}` yoki `{redirect}` — buyurtma darhol qabul qilindi.
  factory OrderStartResultModel.fromJson(Map<String, dynamic> json) {
    final phone = jsonStringOrNull(json['phone']);
    return OrderStartResultModel(needsVerification: phone != null, phone: phone);
  }
}
