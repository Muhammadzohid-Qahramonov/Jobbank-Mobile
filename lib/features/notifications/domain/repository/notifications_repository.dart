import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class NotificationsRepository {
  /// Bildirishnomalar (yangilari birinchi).
  Future<Either<Failure, List<NotificationEntity>>> getNotifications();

  /// Barchasini o'qilgan deb belgilash.
  Future<Either<Failure, Unit>> markAllRead();
}
