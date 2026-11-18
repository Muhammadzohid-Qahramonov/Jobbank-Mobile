part of 'notifications_bloc.dart';

sealed class NotificationsEvent extends Equatable {
  const NotificationsEvent();

  @override
  List<Object?> get props => [];
}

/// Buyurtmalar ro'yxati (yoki uning yuklanish holati) o'zgardi.
class NotificationsOrdersChanged extends NotificationsEvent {
  final List<MyOrderEntity> orders;
  final RequestStatus status;
  final String? error;

  const NotificationsOrdersChanged(this.orders, {required this.status, this.error});

  @override
  List<Object?> get props => [orders, status, error];
}

/// Barchasini o'qilgan deb belgilash.
class NotificationsAllRead extends NotificationsEvent {
  const NotificationsAllRead();
}
