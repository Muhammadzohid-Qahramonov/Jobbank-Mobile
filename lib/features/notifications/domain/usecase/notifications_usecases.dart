import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetNotificationsUseCase
    extends BaseUseCase<({List<NotificationEntity> items, int unreadCount}), NoParams> {
  final NotificationsRepository _repository;

  GetNotificationsUseCase(this._repository);

  @override
  Future<Either<Failure, ({List<NotificationEntity> items, int unreadCount})>> call(
    NoParams params,
  ) =>
      _repository.getNotifications();
}

@lazySingleton
class MarkNotificationsReadUseCase extends BaseUseCase<Unit, NoParams> {
  final NotificationsRepository _repository;

  MarkNotificationsReadUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) => _repository.markAllRead();
}

@lazySingleton
class MarkNotificationReadUseCase extends BaseUseCase<Unit, int> {
  final NotificationsRepository _repository;

  MarkNotificationReadUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(int params) => _repository.markRead(params);
}

/// Real vaqt: `notification.created` / `notification.updated`.
@lazySingleton
class WatchNotificationsUseCase {
  final NotificationsRepository _repository;

  WatchNotificationsUseCase(this._repository);

  Stream<({NotificationEntity item, int? unreadCount})> call() => _repository.watch();
}
