import '../../../../src.dart';

abstract interface class MyOrdersRemoteDataSource {
  Future<List<MyOrderEntity>> getOrders();

  Future<MyOrderEntity> cancel(CancelMyOrderParams params);

  Future<MyOrderEntity> rate(String number, int rating, {List<String> photos = const []});

  Future<MyOrderEntity> add(MyOrderEntity order);
}

@LazySingleton(as: MyOrdersRemoteDataSource)
class MyOrdersRemoteDataSourceImpl implements MyOrdersRemoteDataSource {
  // API ulanganda ishlatiladi (hozir statik rejim).
  // ignore: unused_field
  final Dio _dio;

  MyOrdersRemoteDataSourceImpl(this._dio);

  /// Statik rejimda o'zgarishlar (bekor qilish, baho) sessiya davomida saqlanadi.
  List<MyOrderEntity>? _cache;

  List<MyOrderEntity> get _orders => _cache ??= MyOrdersStaticData.orders();

  MyOrderEntity _update(String number, MyOrderEntity Function(MyOrderEntity) change) {
    final index = _orders.indexWhere((o) => o.number == number);
    if (index < 0) throw const ServerException('Buyurtma topilmadi', statusCode: 404);
    final updated = change(_orders[index]);
    _orders[index] = updated;
    return updated;
  }

  @override
  Future<List<MyOrderEntity>> getOrders() async {
    // API: return dioGuard(() async {
    //   final response = await _dio.get(ApiConst.myOrders);
    //   ...
    // });

    // STATIK:
    await StaticMode.delay();
    return List.unmodifiable(_orders);
  }

  @override
  Future<MyOrderEntity> cancel(CancelMyOrderParams params) async {
    // API: await _dio.post(ApiConst.cancelOrder(params.number), data: {
    //   'reason': params.reason.name, // master_late, found_another, ...
    //   'comment': params.comment,
    // });

    // STATIK:
    await StaticMode.delay();
    return _update(
      params.number,
      (o) => o.copyWith(
        status: MyOrderStatus.cancelled,
        cancellation: MyOrderCancellation(
          byMaster: false,
          reason: params.reason,
          comment: params.comment,
          at: DateTime.now(),
        ),
      ),
    );
  }

  @override
  Future<MyOrderEntity> rate(String number, int rating, {List<String> photos = const []}) async {
    // API: multipart — baho va rasmlar (har biri 5 MB gacha):
    // await _dio.post(ApiConst.rateOrder(number), data: FormData.fromMap({
    //   'rating': rating,
    //   'photos[]': [for (final p in photos) await MultipartFile.fromFile(p)],
    // }));

    // STATIK:
    await StaticMode.delay();
    return _update(number, (o) => o.copyWith(myRating: rating));
  }

  @override
  Future<MyOrderEntity> add(MyOrderEntity order) async {
    // API: buyurtma backendda yaratiladi — bu yerda faqat ro'yxat yangilanadi.

    // STATIK:
    _orders.insert(0, order);
    return order;
  }
}
