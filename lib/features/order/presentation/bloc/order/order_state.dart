part of 'order_bloc.dart';

enum OrderStep { form, code, success }

class OrderState extends Equatable {
  final OrderStep step;
  final RequestStatus status;
  final ServiceOrderParams? params;

  /// SMS yuborilgan raqam.
  final String? verifyPhone;

  /// Server yaratgan buyurtma ID.
  final int? orderId;
  final String? error;

  const OrderState({
    this.step = OrderStep.form,
    this.status = RequestStatus.initial,
    this.params,
    this.verifyPhone,
    this.orderId,
    this.error,
  });

  bool get isLoading => status == RequestStatus.loading;

  /// [error] har safar aniq beriladi (null — xatoni tozalaydi).
  OrderState copyWith({
    OrderStep? step,
    RequestStatus? status,
    ServiceOrderParams? params,
    String? verifyPhone,
    int? orderId,
    String? error,
  }) {
    return OrderState(
      step: step ?? this.step,
      status: status ?? this.status,
      params: params ?? this.params,
      verifyPhone: verifyPhone ?? this.verifyPhone,
      orderId: orderId ?? this.orderId,
      error: error,
    );
  }

  @override
  List<Object?> get props => [step, status, params, verifyPhone, orderId, error];
}
