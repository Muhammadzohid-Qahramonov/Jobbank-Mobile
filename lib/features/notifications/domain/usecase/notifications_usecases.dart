import '../../../../src2.dart';
import '../../../../src.dart';

/// Buyurtmalar → bildirishnomalar (server so'rovi yo'q: buyurtmalar
/// [MyOrdersBloc] orqali `GET /user/orders` dan keladi).
@lazySingleton
class BuildOrderNotificationsUseCase {
  final NotificationsRepository _repository;

  BuildOrderNotificationsUseCase(this._repository);

  List<NotificationEntity> call(List<MyOrderEntity> orders) =>
      _repository.fromOrders(orders);
}

@lazySingleton
class MarkNotificationsReadUseCase
    extends BaseUseCase<Unit, List<NotificationEntity>> {
  final NotificationsRepository _repository;

  MarkNotificationsReadUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(List<NotificationEntity> params) =>
      _repository.markRead(params);
}
