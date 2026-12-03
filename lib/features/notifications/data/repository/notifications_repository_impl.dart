import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: NotificationsRepository)
class NotificationsRepositoryImpl implements NotificationsRepository {
  final NotificationsRemoteDataSource _remote;

  NotificationsRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, ({List<NotificationEntity> items, int unreadCount})>> getNotifications() {
    return safeCall(() async {
      final page = await _remote.getNotifications();
      return (items: <NotificationEntity>[...page.items], unreadCount: page.unreadCount);
    });
  }

  @override
  Future<Either<Failure, Unit>> markAllRead() => safeCall(() async {
        await _remote.markAllRead();
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> markRead(int id) => safeCall(() async {
        await _remote.markRead(id);
        return unit;
      });

  @override
  Stream<({NotificationEntity item, int? unreadCount})> watch() =>
      _remote.watch().map((e) => (item: e.item, unreadCount: e.unreadCount));
}
