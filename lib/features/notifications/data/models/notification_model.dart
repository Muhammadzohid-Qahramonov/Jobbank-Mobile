import '../../../../src.dart';

class NotificationModel extends NotificationEntity {
  const NotificationModel({
    required super.id,
    required super.type,
    super.kind,
    required super.titleUz,
    required super.titleRu,
    required super.titleEn,
    required super.bodyUz,
    required super.bodyRu,
    required super.bodyEn,
    required super.createdAt,
    super.isRead,
    super.orderNumber,
    super.master,
    super.rating,
    super.serviceId,
    super.canceledBy,
    super.actionDone,
    super.orderStatus,
    super.image,
  });

  /// Backend / push `kind` kaliti → [AppNotificationKind].
  static AppNotificationKind kindOf(String key) => switch (key) {
        'order_confirmed' => AppNotificationKind.orderConfirmed,
        'master_on_the_way' => AppNotificationKind.masterOnTheWay,
        'rate_service' => AppNotificationKind.rateService,
        'promo' => AppNotificationKind.promo,
        'request_accepted' => AppNotificationKind.requestAccepted,
        'rate_request' => AppNotificationKind.rateRequest,
        'master_assigned' => AppNotificationKind.masterAssigned,
        'order_completed' => AppNotificationKind.orderCompleted,
        'order_cancelled' => AppNotificationKind.orderCancelled,
        'service_available' => AppNotificationKind.serviceAvailable,
        _ => AppNotificationKind.system,
      };

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: jsonInt(json['id']),
      type: switch (jsonString(json['type'])) {
        'order' => NotificationType.order,
        'promo' => NotificationType.promo,
        _ => NotificationType.system,
      },
      kind: kindOf(jsonString(json['kind'])),
      titleUz: jsonString(json['title_uz']),
      titleRu: jsonString(json['title_ru']),
      titleEn: jsonString(json['title_en']),
      bodyUz: jsonString(json['body_uz']),
      bodyRu: jsonString(json['body_ru']),
      bodyEn: jsonString(json['body_en']),
      createdAt: jsonDate(json['created_at']) ?? DateTime.now(),
      isRead: jsonBool(json['is_read']),
      orderNumber: jsonStringOrNull(json['order_number']),
      master: json['master'] is Map
          ? () {
              final m = Map<String, dynamic>.from(json['master'] as Map);
              return NotificationMaster(
                name: jsonString(m['name']),
                rating: jsonDouble(m['rating']),
                specialty: jsonString(m['specialty']),
                phone: jsonString(m['phone']),
              );
            }()
          : null,
      rating: json['rating'] == null ? null : jsonInt(json['rating']),
    );
  }
}
