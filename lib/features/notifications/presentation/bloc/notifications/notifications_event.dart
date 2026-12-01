part of 'notifications_bloc.dart';

sealed class NotificationsEvent extends Equatable {
  const NotificationsEvent();

  @override
  List<Object?> get props => [];
}

/// Yuklash / yangilash.
class NotificationsStarted extends NotificationsEvent {
  const NotificationsStarted();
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
