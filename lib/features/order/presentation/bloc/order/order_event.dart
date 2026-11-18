part of 'order_bloc.dart';

sealed class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object?> get props => [];
}

/// Forma to'ldirilib "Buyurtmani rasmiylashtirish" bosildi.
class OrderSubmitted extends OrderEvent {
  final ServiceOrderParams params;

  const OrderSubmitted(this.params);

  @override
  List<Object?> get props => [params];
}

/// SMS kod kiritildi.
class OrderCodeSubmitted extends OrderEvent {
  final String code;

  const OrderCodeSubmitted(this.code);

  @override
  List<Object?> get props => [code];
}

/// Kodni qayta yuborish.
class OrderCodeResent extends OrderEvent {
  const OrderCodeResent();
}

/// Kod bosqichidan formaga qaytish.
class OrderEditRequested extends OrderEvent {
  const OrderEditRequested();
}
