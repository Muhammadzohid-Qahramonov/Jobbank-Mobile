import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetMyOrdersUseCase extends BaseUseCase<List<MyOrderEntity>, NoParams> {
  final MyOrdersRepository _repository;

  GetMyOrdersUseCase(this._repository);

  @override
  Future<Either<Failure, List<MyOrderEntity>>> call(NoParams params) =>
      _repository.getOrders();
}

class CancelMyOrderParams extends Equatable {
  final String number;
  final MyOrderCancelReason reason;
  final String comment;

  const CancelMyOrderParams({
    required this.number,
    required this.reason,
    this.comment = '',
  });

  @override
  List<Object?> get props => [number, reason, comment];
}

@lazySingleton
class CancelMyOrderUseCase extends BaseUseCase<MyOrderEntity, CancelMyOrderParams> {
  final MyOrdersRepository _repository;

  CancelMyOrderUseCase(this._repository);

  @override
  Future<Either<Failure, MyOrderEntity>> call(CancelMyOrderParams params) =>
      _repository.cancel(params);
}

class RateMyOrderParams extends Equatable {
  final String number;
  final int rating;

  /// Ixtiyoriy izoh.
  final String comment;

  /// Ish natijasi rasmlari (dizayn 5.5, 5 tagacha) — qurilmadagi fayl yo'llari.
  final List<String> photos;

  /// "Nima yoqdi": `fast | quality | polite | cheap | recommend | master`.
  final List<String> tags;

  const RateMyOrderParams({
    required this.number,
    required this.rating,
    this.comment = '',
    this.photos = const [],
    this.tags = const [],
  });

  @override
  List<Object?> get props => [number, rating, comment, photos, tags];
}

@lazySingleton
class RateMyOrderUseCase extends BaseUseCase<MyOrderEntity, RateMyOrderParams> {
  final MyOrdersRepository _repository;

  RateMyOrderUseCase(this._repository);

  @override
  Future<Either<Failure, MyOrderEntity>> call(RateMyOrderParams params) =>
      _repository.rate(
        params.number,
        params.rating,
        comment: params.comment,
        photos: params.photos,
        tags: params.tags,
      );
}

/// Bitta buyurtmaning to'liq ma'lumoti (tafsilot sahifasi).
@lazySingleton
class GetMyOrderUseCase extends BaseUseCase<MyOrderEntity, String> {
  final MyOrdersRepository _repository;

  GetMyOrderUseCase(this._repository);

  @override
  Future<Either<Failure, MyOrderEntity>> call(String number) => _repository.getOrder(number);
}

@lazySingleton
class AddMyOrderUseCase extends BaseUseCase<MyOrderEntity, MyOrderEntity> {
  final MyOrdersRepository _repository;

  AddMyOrderUseCase(this._repository);

  @override
  Future<Either<Failure, MyOrderEntity>> call(MyOrderEntity order) => _repository.add(order);
}
