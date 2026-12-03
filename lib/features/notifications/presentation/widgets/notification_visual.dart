import '../../../../src.dart';

/// Bildirishnoma turining belgisi va rangi — ro'yxatda ([NotificationTile])
/// va ilova ochiq paytdagi push bannerida ([PushBanner]) bir xil.
abstract final class NotificationVisual {
  static (String icon, Color color) of(BuildContext context, AppNotificationKind kind) {
    final svgs = context.appSvgs;
    final c = context.color;
    return switch (kind) {
      AppNotificationKind.orderConfirmed => (svgs.calendar, c.primary),
      AppNotificationKind.masterOnTheWay => (svgs.shieldDoneBold, c.success),
      AppNotificationKind.rateService => (svgs.starBold, c.warning),
      AppNotificationKind.promo => (svgs.lightning, c.info),
      AppNotificationKind.requestAccepted => (svgs.tickSquareBold, c.success),
      AppNotificationKind.system => (svgs.infoBold, c.primary),
      AppNotificationKind.rateRequest => (svgs.starBold, c.warning),
      AppNotificationKind.masterAssigned => (svgs.addUser, c.primary),
      AppNotificationKind.orderCompleted => (svgs.tickSquareBold, c.success),
      AppNotificationKind.orderCancelled => (svgs.closeSmall, c.danger),
      AppNotificationKind.serviceAvailable => (svgs.notificationBold, c.success),
    };
  }
}
