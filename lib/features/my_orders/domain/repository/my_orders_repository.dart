import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class MyOrdersRepository {
  /// Foydalanuvchining barcha buyurtmalari (faol, yakunlangan, bekor qilingan).
  Future<Either<Failure, List<MyOrderEntity>>> getOrders();

  /// Buyurtmani bekor qilish (mijoz tomonidan, sabab va izoh bilan).
  Future<Either<Failure, MyOrderEntity>> cancel(CancelMyOrderParams params);

  /// Bitta buyurtmaning to'liq ma'lumoti (serverdan).
  Future<Either<Failure, MyOrderEntity>> getOrder(String number);

  /// Bajarilgan buyurtmani baholash (1..5) va izoh.
  Future<Either<Failure, MyOrderEntity>> rate(
    String number,
    int rating, {
    String comment = '',
    List<String> photos = const [],
    List<String> tags = const [],
  });

  /// Yangi berilgan buyurtmani ro'yxatga qo'shish (statik rejim; API'da
  /// buyurtma backendda yaratiladi va ro'yxat qayta yuklanadi).
  Future<Either<Failure, MyOrderEntity>> add(MyOrderEntity order);
}
