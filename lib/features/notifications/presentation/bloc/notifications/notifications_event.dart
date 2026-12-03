part of 'notifications_bloc.dart';

sealed class NotificationsEvent extends Equatable {
  const NotificationsEvent();

  @override
  List<Object?> get props => [];
}

/// Yuklash / yangilash.
class NotificationsStarted extends NotificationsEvent {
  /// Kirish / chiqish / akkaunt almashdi — real vaqt obunasi qayta ochiladi.
  final bool session;

  const NotificationsStarted({this.session = false});

  @override
  List<Object?> get props => [session];
}

/// Real vaqtda yangi yoki yangilangan bildirishnoma keldi.
class _NotificationLive extends NotificationsEvent {
  final NotificationEntity item;
  final int? unreadCount;

  const _NotificationLive(this.item, this.unreadCount);

  @override
  List<Object?> get props => [item, unreadCount];
}

/// Real vaqt obunasi tugadi — keyingi [NotificationsStarted] qayta ochadi.
class _NotificationsLiveEnded extends NotificationsEvent {
  final int gen;

  const _NotificationsLiveEnded(this.gen);

  @override
  List<Object?> get props => [gen];
}

/// Ilova ochiq paytda push keldi (`notification_id`).
class NotificationPushed extends NotificationsEvent {
  final int id;

  const NotificationPushed(this.id);

  @override
  List<Object?> get props => [id];
}

/// Barchasini o'qilgan deb belgilash.
class NotificationsAllRead extends NotificationsEvent {
  const NotificationsAllRead();
}

/// Bittasi ochildi — o'qilgan.
class NotificationRead extends NotificationsEvent {
  final int id;

  const NotificationRead(this.id);

  @override
  List<Object?> get props => [id];
}
