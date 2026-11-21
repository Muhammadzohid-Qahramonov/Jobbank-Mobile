import '../../../../src2.dart';
import '../../../../src.dart';

class ServiceOrderParams extends Equatable {
  final int serviceId;
  final String name;
  final String address;

  /// "+998901234567" formatida.
  final String phone;

  /// Qo'shimcha izoh (muammo tavsifi).
  final String? comment;

  /// Mehmon buyurtmasi — telefon SMS kod bilan tasdiqlanadi. Kirgan
  /// foydalanuvchi buyurtmasi darhol yuboriladi.
  final bool guest;

  /// Manzil nuqtasi va xonadon ma'lumotlari (bo'lsa).
  final double? lat;
  final double? lng;
  final String? apartment;
  final String? entrance;
  final String? floor;

  const ServiceOrderParams({
    required this.serviceId,
    required this.name,
    required this.address,
    required this.phone,
    this.comment,
    this.guest = true,
    this.lat,
    this.lng,
    this.apartment,
    this.entrance,
    this.floor,
  });

  @override
  List<Object?> get props =>
      [serviceId, name, address, phone, comment, guest, lat, lng, apartment, entrance, floor];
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
