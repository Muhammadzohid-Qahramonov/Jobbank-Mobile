import '../../../../src2.dart';
import '../../../../src.dart';

/// Tezkor ariza ma'lumotlari (`POST /tezkor/orders`).
class QuickOrderParams extends Equatable {
  /// "998901234567".
  final String phone;
  final int categoryId;
  final int subCategoryId;

  /// Viloyat / shahar (`regions` jadvalidan).
  final int regionId;

  /// Tuman (ixtiyoriy).
  final int? districtId;

  /// To'liq manzil ("Toshkent shahri, Chilonzor").
  final String address;

  /// Narx oralig'i — "100000-200000" (ixtiyoriy).
  final String priceRange;
  final String notes;

  const QuickOrderParams({
    required this.phone,
    required this.categoryId,
    required this.subCategoryId,
    required this.regionId,
    this.districtId,
    this.address = '',
    this.priceRange = '',
    this.notes = '',
  });

  /// Subkategoriyaning standart narxi → server kutgan oraliq shakli
  /// (`"200000-200000"`); narx bo'lmasa — bo'sh (yuborilmaydi).
  static String priceRangeOf(double? price) {
    if (price == null || price <= 0) return '';
    final value = price.round();
    return '$value-$value';
  }

  @override
  List<Object?> get props =>
      [phone, categoryId, subCategoryId, regionId, districtId, address, priceRange, notes];
}

@lazySingleton
class CreateQuickOrderUseCase extends BaseUseCase<QuickOrderResult, QuickOrderParams> {
  final QuickOrderRepository _repository;

  CreateQuickOrderUseCase(this._repository);

  @override
  Future<Either<Failure, QuickOrderResult>> call(QuickOrderParams params) =>
      _repository.create(params);
}
