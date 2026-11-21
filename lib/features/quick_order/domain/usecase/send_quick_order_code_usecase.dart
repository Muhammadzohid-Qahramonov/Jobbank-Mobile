import '../../../../src2.dart';
import '../../../../src.dart';

/// Tezkor buyurtma ma'lumotlari (saytdagi `tezkor-form` maydonlari).
class QuickOrderParams extends Equatable {
  /// "998901234567" — sayt SMS uchun shu formatda yuboradi.
  final String phone;
  final int categoryId;
  final int subCategoryId;

  /// Subkategoriyaning standart narxi ("200000.00").
  final String priceRange;

  /// Tuman slug'i (masalan `chilonzor`).
  final String region;
  final String notes;

  const QuickOrderParams({
    required this.phone,
    required this.categoryId,
    required this.subCategoryId,
    required this.priceRange,
    required this.region,
    this.notes = '',
  });

  Map<String, dynamic> toMap() => {
        'phone': phone,
        'category_id': categoryId,
        'sub_category_id': subCategoryId,
        'price_range': priceRange,
        'region': region,
        'notes': notes,
      };

  @override
  List<Object?> get props =>
      [phone, categoryId, subCategoryId, priceRange, region, notes];
}

@lazySingleton
class SendQuickOrderCodeUseCase extends BaseUseCase<int?, QuickOrderParams> {
  final QuickOrderRepository _repository;

  SendQuickOrderCodeUseCase(this._repository);

  @override
  Future<Either<Failure, int?>> call(QuickOrderParams params) {
    return _repository.sendCode(params);
  }
}
