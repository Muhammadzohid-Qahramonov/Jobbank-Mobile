import '../../../../src2.dart';
import '../../../../src.dart';

/// Bildirishnomalar.
///
/// Mobil API'da mijoz bildirishnomalari endpointi yo'q (swagger'da faqat
/// usta uchun `/provider/notifications`, mijoz 403 oladi). Shuning uchun
/// bildirishnomalar mijozning **haqiqiy buyurtmalari** (`GET /user/orders`)
/// holatidan tuziladi: har bir buyurtmaning joriy holati — bitta xabar
/// (qabul qilindi, mutaxassis biriktirildi, yo'lda, bajarildi / baholang,
/// bekor qilindi). Holat o'zgarsa — yangi (o'qilmagan) xabar.
///
/// O'qilganlik qurilmada saqlanadi; [_autoReadAfter] dan eski holatlar
/// o'qilgan hisoblanadi (birinchi ochilishda eski buyurtmalar "yangi" bo'lib
/// chiqmasligi uchun).
@LazySingleton(as: NotificationsRepository)
class NotificationsRepositoryImpl implements NotificationsRepository {
  static const Duration _autoReadAfter = Duration(days: 3);

  final NotificationsLocalDataSource _local;

  NotificationsRepositoryImpl(this._local);

  /// Bildirishnoma kaliti: buyurtma + holat (holat o'zgarsa — yangi xabar).
  static String keyOf(NotificationEntity n) => '${n.orderNumber}:${n.kind.name}';

  @override
  List<NotificationEntity> fromOrders(List<MyOrderEntity> orders) {
    final read = _local.readKeys();
    final now = DateTime.now();
    final items = <NotificationEntity>[];
    for (final order in orders) {
      final n = OrderNotificationBuilder.of(order);
      final old = now.difference(n.createdAt) > _autoReadAfter;
      items.add(n.copyWith(isRead: old || read.contains(keyOf(n))));
    }
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  @override
  Future<Either<Failure, Unit>> markRead(List<NotificationEntity> items) {
    return safeCall(() async {
      await _local.markRead(items.map(keyOf));
      return unit;
    });
  }
}

/// Buyurtma holati → bildirishnoma matni (uz / ru / en).
abstract final class OrderNotificationBuilder {
  static NotificationEntity of(MyOrderEntity o) {
    final n = o.number;
    final service = o.serviceTitle.trim();
    final master = o.master?.name.trim() ?? '';
    final time = o.updatedAt ?? o.cancellation?.at ?? o.date ?? DateTime.now();

    NotificationEntity make(
      AppNotificationKind kind,
      (String, String, String) title,
      (String, String, String) body, {
      NotificationMaster? card,
      int? rating,
    }) =>
        NotificationEntity(
          id: o.id ?? n.hashCode,
          type: NotificationType.order,
          kind: kind,
          titleUz: title.$1,
          titleRu: title.$2,
          titleEn: title.$3,
          bodyUz: body.$1,
          bodyRu: body.$2,
          bodyEn: body.$3,
          createdAt: time,
          orderNumber: n,
          master: card,
          rating: rating,
        );

    final svcUz = service.isEmpty ? '' : ' «$service»';
    final svcEn = service.isEmpty ? '' : ' "$service"';
    final whoUz = master.isEmpty ? 'Mutaxassis' : master;
    final whoRu = master.isEmpty ? 'Мастер' : master;
    final whoEn = master.isEmpty ? 'The specialist' : master;

    switch (o.status) {
      case MyOrderStatus.accepted:
        return make(
          AppNotificationKind.requestAccepted,
          ('Buyurtma qabul qilindi', 'Заказ принят', 'Order received'),
          (
            "#$n$svcUz buyurtmangiz qabul qilindi. Tez orada mutaxassis biriktiriladi.",
            'Ваш заказ #$n$svcUz принят. Скоро будет назначен мастер.',
            'Your order #$n$svcEn was received. A specialist will be assigned soon.',
          ),
        );
      case MyOrderStatus.assigned:
        return make(
          AppNotificationKind.masterAssigned,
          ('Mutaxassis biriktirildi', 'Мастер назначен', 'Specialist assigned'),
          (
            "#$n buyurtmangizga $whoUz biriktirildi. U tez orada siz bilan bog'lanadi.",
            'К заказу #$n назначен: $whoRu. Он скоро свяжется с вами.',
            '$whoEn was assigned to your order #$n. They will contact you soon.',
          ),
          card: master.isEmpty
              ? null
              : NotificationMaster(
                  name: master,
                  rating: o.master?.rating ?? 0,
                  specialty: o.categoryTitle,
                  phone: o.master?.phone ?? '',
                ),
        );
      case MyOrderStatus.inProgress:
        return make(
          AppNotificationKind.masterOnTheWay,
          ("Mutaxassis yo'lda", 'Мастер в пути', 'Specialist on the way'),
          (
            "$whoUz #$n buyurtmangiz bo'yicha yo'lga chiqdi.",
            '$whoRu выехал по вашему заказу #$n.',
            '$whoEn is on the way for your order #$n.',
          ),
        );
      case MyOrderStatus.completed:
        final by = master.isEmpty ? '' : ' — $master';
        if (o.needsReview) {
          return make(
            AppNotificationKind.rateRequest,
            (
              'Buyurtma bajarildi — ishni baholang',
              'Заказ выполнен — оцените работу',
              'Order completed — rate the job',
            ),
            (
              '#$n$svcUz buyurtmasi yakunlandi. Xizmat sizga yoqdimi?',
              'Заказ #$n$svcUz выполнен. Понравилась услуга?',
              'Order #$n$svcEn is completed. Did you like the service?',
            ),
          );
        }
        final rated = o.myRating != null;
        final thanked = rated || o.reviewed;
        return make(
          AppNotificationKind.orderCompleted,
          ('Buyurtma bajarildi', 'Заказ выполнен', 'Order completed'),
          rated
              ? (
                  '#$n$svcUz$by. Siz baho berdingiz:',
                  '#$n$svcUz$by. Ваша оценка:',
                  '#$n$svcEn$by. Your rating:',
                )
              : thanked
                  ? (
                      '#$n$svcUz$by. Bahoingiz uchun rahmat!',
                      '#$n$svcUz$by. Спасибо за оценку!',
                      '#$n$svcEn$by. Thanks for your rating!',
                    )
                  : (
                      '#$n$svcUz buyurtmasi yakunlandi$by.',
                      'Заказ #$n$svcUz выполнен$by.',
                      'Order #$n$svcEn is completed$by.',
                    ),
          rating: o.myRating,
        );
      case MyOrderStatus.cancelled:
        final byMaster = o.cancellation?.byMaster ?? false;
        return make(
          AppNotificationKind.orderCancelled,
          byMaster
              ? ('Mutaxassis buyurtmani rad etdi', 'Мастер отклонил заказ', 'The specialist declined the order')
              : ('Buyurtma bekor qilindi', 'Заказ отменён', 'Order cancelled'),
          byMaster
              ? (
                  "#$n$svcUz buyurtmasi rad etildi. Boshqa mutaxassis topishingiz mumkin.",
                  'Заказ #$n$svcUz отклонён. Вы можете найти другого мастера.',
                  'Order #$n$svcEn was declined. You can find another specialist.',
                )
              : (
                  '#$n$svcUz buyurtmasi bekor qilindi.',
                  'Заказ #$n$svcUz отменён.',
                  'Order #$n$svcEn was cancelled.',
                ),
        );
    }
  }
}
