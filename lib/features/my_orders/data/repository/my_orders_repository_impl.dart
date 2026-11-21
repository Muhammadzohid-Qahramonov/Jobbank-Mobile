import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: MyOrdersRepository)
class MyOrdersRepositoryImpl implements MyOrdersRepository {
  final MyOrdersRemoteDataSource _remote;

  MyOrdersRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, List<MyOrderEntity>>> getOrders() => safeCall(_remote.getOrders);

  @override
  Future<Either<Failure, MyOrderEntity>> cancel(CancelMyOrderParams params) =>
      safeCall(() => _remote.cancel(params));

  @override
  Future<Either<Failure, MyOrderEntity>> getOrder(String number) =>
      safeCall(() => _remote.getOrder(number));

  @override
  Future<Either<Failure, MyOrderEntity>> rate(
    String number,
    int rating, {
    String comment = '',
    List<String> photos = const [],
    List<String> tags = const [],
  }) =>
      safeCall(() => _remote.rate(number, rating, comment: comment, photos: photos, tags: tags));

  @override
  Future<Either<Failure, MyOrderEntity>> add(MyOrderEntity order) =>
      safeCall(() => _remote.add(order));
}
