import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class NotificationsRepository {
  /// Mijoz buyurtmalarining joriy holatidan bildirishnomalar (yangilari
  /// birinchi), o'qilganlik belgisi bilan.
  List<NotificationEntity> fromOrders(List<MyOrderEntity> orders);

  /// Berilganlarni o'qilgan deb belgilash.
  Future<Either<Failure, Unit>> markRead(List<NotificationEntity> items);
}
