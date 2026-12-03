import '../../../../src.dart';

/// Bildirishnomalar sahifasi natijasi.
typedef NotificationsResult = ({List<NotificationModel> items, int unreadCount});

/// Real vaqt: yangi yoki yangilangan bildirishnoma va (bo'lsa) o'qilmaganlar soni.
typedef NotificationLiveEvent = ({NotificationModel item, int? unreadCount});

abstract interface class NotificationsRemoteDataSource {
  /// So'nggi bildirishnomalar (1-sahifa) va o'qilmaganlar soni.
  Future<NotificationsResult> getNotifications();

  Future<void> markAllRead();

  Future<void> markRead(int id);

  /// `private-user.{id}` → `notification.created` / `notification.updated`.
  Stream<NotificationLiveEvent> watch();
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
  final RealtimeClient _realtime;

  NotificationsRemoteDataSourceImpl(this._dio, this._tokens, this._realtime);

  @override
  Stream<NotificationLiveEvent> watch() async* {
    if (!await _tokens.hasToken()) return;
    int? me;
    try {
      me = jsonIntOrNull((await ProfileCache.user(_dio))['id']);
    } catch (_) {}
    if (me == null) return;
    await for (final event in _realtime.privateEvents(
      'private-user.$me',
      const ['notification.created', 'notification.updated'],
    )) {
      // `{notification: {...}, unread_count}` yoki bildirishnomaning o'zi.
      final payload = event.data;
      final raw = payload['notification'] is Map ? jsonMap(payload['notification']) : payload;
      if (jsonIntOrNull(raw['id']) == null) continue;
      yield (item: _parse(raw), unreadCount: jsonIntOrNull(payload['unread_count']));
    }
  }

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

  /// `{id, kind, order_id, title, body, is_read, created_at, data,
  /// rating, action_done, order_status}`. Matn serverdan `Accept-Language`
  /// bo'yicha bitta tilda keladi. Yangi maydonlar (6-bosqich) element
  /// ildizida ham, `data` ichida ham qabul qilinadi.
  static NotificationModel _parse(Map<String, dynamic> json) {
    final kind = NotificationModel.kindOf(jsonString(json['kind']));
    final extra = jsonMap(json['data']);
    final master = jsonMap(extra['master']);
    final orderId = jsonIntOrNull(json['order_id'] ?? extra['order_id']);
    String? url(dynamic value) {
      final raw = jsonStringOrNull(value)?.trim();
      return raw == null || raw.isEmpty ? null : ApiConst.imageUrl(raw);
    }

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
              avatar: url(master['avatar'] ?? extra['master_avatar']),
            ),
      rating: jsonIntOrNull(json['rating'] ?? extra['rating']),
      serviceId: jsonIntOrNull(extra['service_id']),
      canceledBy: jsonStringOrNull(extra['canceled_by']),
      actionDone: jsonBool(json['action_done'] ?? extra['action_done']),
      orderStatus: jsonStringOrNull(json['order_status'] ?? extra['order_status']),
      image: url(extra['image'] ?? extra['service_image']),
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
