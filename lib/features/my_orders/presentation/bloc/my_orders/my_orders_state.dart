part of 'my_orders_bloc.dart';

class MyOrdersState extends Equatable {
  final RequestStatus status;
  final List<MyOrderEntity> orders;
  final String? error;

  const MyOrdersState({
    this.status = RequestStatus.initial,
    this.orders = const [],
    this.error,
  });

  List<MyOrderEntity> get active => orders.where((o) => o.status.isActive).toList();

  List<MyOrderEntity> get completed =>
      orders.where((o) => o.status == MyOrderStatus.completed).toList();

  List<MyOrderEntity> get cancelled =>
      orders.where((o) => o.status == MyOrderStatus.cancelled).toList();

  MyOrderEntity? byNumber(String number) {
    for (final o in orders) {
      if (o.number == number) return o;
    }
    return null;
  }

  MyOrdersState copyWith({
    RequestStatus? status,
    List<MyOrderEntity>? orders,
    String? error,
  }) {
    return MyOrdersState(
      status: status ?? this.status,
      orders: orders ?? this.orders,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, orders, error];
}
