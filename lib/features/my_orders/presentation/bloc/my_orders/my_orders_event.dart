part of 'my_orders_bloc.dart';

sealed class MyOrdersEvent extends Equatable {
  const MyOrdersEvent();

  @override
  List<Object?> get props => [];
}

class MyOrdersStarted extends MyOrdersEvent {
  const MyOrdersStarted();
}

class MyOrdersRefreshed extends MyOrdersEvent {
  const MyOrdersRefreshed();
}

class MyOrderCancelled extends MyOrdersEvent {
  final String number;
  final MyOrderCancelReason reason;
  final String comment;

  const MyOrderCancelled(this.number, {required this.reason, this.comment = ''});

  @override
  List<Object?> get props => [number, reason, comment];
}

class MyOrderRated extends MyOrdersEvent {
  final String number;
  final int rating;
  final List<String> photos;

  const MyOrderRated(this.number, this.rating, {this.photos = const []});

  @override
  List<Object?> get props => [number, rating, photos];
}

/// Yangi buyurtma berildi (buyurtma / tezkor ariza muvaffaqiyatli).
class MyOrderAdded extends MyOrdersEvent {
  final MyOrderEntity order;

  const MyOrderAdded(this.order);

  @override
  List<Object?> get props => [order];
}
