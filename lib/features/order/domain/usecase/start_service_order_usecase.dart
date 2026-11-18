import '../../../../src2.dart';
import '../../../../src.dart';

class ServiceOrderParams extends Equatable {
  final int serviceId;
  final String name;
  final String address;

  /// "+998901234567" formatida.
  final String phone;

  /// Band qilingan kun (faqat sana qismi).
  final DateTime? date;

  /// Vaqt oralig'i, masalan "09:00–12:00".
  final String? timeSlot;

  /// Qo'shimcha izoh (muammo tavsifi).
  final String? comment;

  /// Mehmon buyurtmasi — telefon SMS kod bilan tasdiqlanadi. Kirgan
  /// foydalanuvchi buyurtmasi darhol yuboriladi.
  final bool guest;

  const ServiceOrderParams({
    required this.serviceId,
    required this.name,
    required this.address,
    required this.phone,
    this.date,
    this.timeSlot,
    this.comment,
    this.guest = true,
  });

  @override
  List<Object?> get props =>
      [serviceId, name, address, phone, date, timeSlot, comment, guest];
}

@lazySingleton
class StartServiceOrderUseCase
    extends BaseUseCase<OrderStartResult, ServiceOrderParams> {
  final OrderRepository _repository;

  StartServiceOrderUseCase(this._repository);

  @override
  Future<Either<Failure, OrderStartResult>> call(ServiceOrderParams params) {
    return _repository.startOrder(params);
  }
}
