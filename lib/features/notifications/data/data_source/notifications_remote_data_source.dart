import '../../../../src.dart';

/// Bildirishnomalar sahifasi natijasi.
typedef NotificationsResult = ({List<NotificationModel> items, int unreadCount});

abstract interface class NotificationsRemoteDataSource {
  /// So'nggi bildirishnomalar (1-sahifa) va o'qilmaganlar soni.
  Future<NotificationsResult> getNotifications();

  Future<void> markAllRead();

  Future<void> markRead(int id);
}

/// Mijoz bildirishnomalari — mobil API (🔒):
/// `GET /user/notifications` (`unread_count` bilan), `POST
/// /user/notifications/{id}/read`, `POST /user/notifications/mark-all-read`.
/// Server buyurtma holati o'zgarganda o'zi yozadi (va push yuboradi).
/// Mehmonda — bo'sh ro'yxat.
@LazySingleton(as: NotificationsRemoteDataSource)
class NotificationsRemoteDataSourceImpl implements NotificationsRemoteDataSource {
  static const int _perPage = 50;

  final Dio _dio;
  final AuthTokenStore _tokens;

  NotificationsRemoteDataSourceImpl(this._dio, this._tokens);

  @override
  Future<NotificationsResult> getNotifications() async {
    if (!await _tokens.hasToken()) return (items: <NotificationModel>[], unreadCount: 0);
    return dioGuard(() async {
      final response = await _dio.get(
        ApiConst.userNotifications,
        queryParameters: {'per_page': _perPage, ApiConst.pPage: 1},
      );
      final data = _data(response.data);
      final items = [
        for (final item in jsonList(data['notifications'])) _parse(jsonMap(item)),
      ];
      return (
        items: items,
        unreadCount: jsonInt(data['unread_count'], items.where((n) => !n.isRead).length),
      );
    });
  }

  @override
  Future<void> markAllRead() async {
    if (!await _tokens.hasToken()) return;
    await dioGuard(() async {
      final response = await _dio.post(ApiConst.userNotificationsReadAll);
      _data(response.data);
    });
  }

  @override
  Future<void> markRead(int id) async {
    if (!await _tokens.hasToken()) return;
    await dioGuard(() async {
      final response = await _dio.post(ApiConst.userNotificationRead(id));
      _data(response.data);
    });
  }

  /// `{id, kind, order_id, title, body, is_read, created_at, data}`. Matn
  /// serverdan `Accept-Language` bo'yicha bitta tilda keladi.
  static NotificationModel _parse(Map<String, dynamic> json) {
    final kind = NotificationModel.kindOf(jsonString(json['kind']));
    final extra = jsonMap(json['data']);
    final master = jsonMap(extra['master']);
    final orderId = jsonIntOrNull(json['order_id'] ?? extra['order_id']);
    final title = jsonString(json['title']);
    final body = jsonString(json['body']);
    return NotificationModel(
      id: jsonInt(json['id']),
      type: switch (kind) {
        AppNotificationKind.promo => NotificationType.promo,
        AppNotificationKind.system => NotificationType.system,
        _ => NotificationType.order,
      },
      kind: kind,
      titleUz: title,
      titleRu: title,
      titleEn: title,
      bodyUz: body,
      bodyRu: body,
      bodyEn: body,
      createdAt: jsonDate(json['created_at']) ?? DateTime.now(),
      isRead: jsonBool(json['is_read']),
      orderNumber: orderId == null
          ? jsonStringOrNull(extra['order_number'])
          : MyOrderApiMapper.numberOf(orderId),
      master: master.isEmpty
          ? null
          : NotificationMaster(
              name: jsonString(master['full_name'] ?? master['name']),
              rating: jsonDoubleOrNull(master['rating']) ?? 0,
              specialty: jsonString(master['specialty']),
              phone: jsonString(master['phone']),
            ),
      rating: jsonIntOrNull(extra['rating']),
      serviceId: jsonIntOrNull(extra['service_id']),
      canceledBy: jsonStringOrNull(extra['canceled_by']),
    );
  }

  Map<String, dynamic> _data(dynamic body) {
    final map = jsonMap(body);
    if (map['success'] == false) {
      throw ServerException(jsonStringOrNull(map['message']) ?? AppErrors.server);
    }
    return jsonMap(map['data']);
  }
}
