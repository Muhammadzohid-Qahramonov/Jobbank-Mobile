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
  /// Pastga tortib yangilash tugaganini bildiradi ([refreshAndWait]).
  final Completer<void>? done;

  const MyOrdersRefreshed({this.done});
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
  final String comment;
  final List<String> photos;

  const MyOrderRated(this.number, this.rating, {this.comment = '', this.photos = const []});

  @override
  List<Object?> get props => [number, rating, comment, photos];
}

/// Tafsilot sahifasi ochildi — buyurtma serverdan to'liq yuklanadi.
class MyOrderDetailRequested extends MyOrdersEvent {
  final String number;

  /// Pastga tortib yangilash tugaganini bildiradi ([refreshAndWait]).
  final Completer<void>? done;

  const MyOrderDetailRequested(this.number, {this.done});

  @override
  List<Object?> get props => [number];
}

/// Buyurtma yangilandi (masalan, baholangandan keyin).
class MyOrderReplaced extends MyOrdersEvent {
  final MyOrderEntity order;

  const MyOrderReplaced(this.order);

  @override
  List<Object?> get props => [order];
}

/// Yangi buyurtma berildi (buyurtma / tezkor ariza muvaffaqiyatli).
class MyOrderAdded extends MyOrdersEvent {
  final MyOrderEntity order;

  const MyOrderAdded(this.order);

  @override
  List<Object?> get props => [order];
}
