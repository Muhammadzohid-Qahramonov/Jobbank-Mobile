import '../../../../src.dart';

/// Bildirishnoma (ilova ichida yoki push, dizayn 9.4) bosilganda ochiladigan
/// sahifa: usta biriktirildi → buyurtma tafsiloti (5.3), bajarildi / baholang →
/// baholash (5.5).
abstract final class NotificationLinks {
  static String? locationOf(AppNotificationKind kind, String? orderNumber) {
    if (orderNumber == null || orderNumber.isEmpty) return null;
    return switch (kind) {
      AppNotificationKind.rateRequest ||
      AppNotificationKind.rateService ||
      AppNotificationKind.orderCompleted =>
        AppRoutes.rateOrderPath(orderNumber),
      AppNotificationKind.orderCancelled ||
      AppNotificationKind.masterAssigned ||
      AppNotificationKind.orderConfirmed ||
      AppNotificationKind.masterOnTheWay ||
      AppNotificationKind.requestAccepted =>
        AppRoutes.myOrderDetailPath(orderNumber),
      AppNotificationKind.promo || AppNotificationKind.system => null,
    };
  }

  /// Push xabarining `data` qismi: `{"kind": "master_assigned", "order_number": "JB-20476"}`.
  ///
  /// API: push xizmati (masalan, FCM) ulanganda `onMessageOpenedApp` va
  /// `getInitialMessage` ichida chaqiring:
  /// ```dart
  /// final location = NotificationLinks.fromPush(message.data);
  /// if (location != null) appRouter.push(location);
  /// ```
  static String? fromPush(Map<String, dynamic> data) => locationOf(
        NotificationModel.kindOf(jsonString(data['kind'])),
        jsonStringOrNull(data['order_number']),
      );
}
