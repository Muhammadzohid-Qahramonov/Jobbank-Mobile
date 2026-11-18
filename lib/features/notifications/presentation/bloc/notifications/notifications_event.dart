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

/// Barchasini o'qilgan deb belgilash.
class NotificationsAllRead extends NotificationsEvent {
  const NotificationsAllRead();
}
