import '../../../../../src.dart';

part 'order_event.dart';
part 'order_state.dart';

@injectable
class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final StartServiceOrderUseCase _startOrder;
  final VerifyServiceOrderUseCase _verifyOrder;

  OrderBloc(this._startOrder, this._verifyOrder) : super(const OrderState()) {
    on<OrderSubmitted>(_onSubmitted);
    on<OrderCodeSubmitted>(_onCodeSubmitted);
    on<OrderCodeResent>(_onCodeResent);
    on<OrderEditRequested>(_onEditRequested);
  }

  Future<void> _onSubmitted(OrderSubmitted event, Emitter<OrderState> emit) async {
    emit(state.copyWith(status: RequestStatus.loading, params: event.params));
    await _start(event.params, emit);
  }

  Future<void> _onCodeResent(
    OrderCodeResent event,
    Emitter<OrderState> emit,
  ) async {
    final params = state.params;
    if (params == null) return;
    emit(state.copyWith(status: RequestStatus.loading));
    await _start(params, emit);
  }

  Future<void> _start(ServiceOrderParams params, Emitter<OrderState> emit) async {
    final result = await _startOrder(params);
    result.fold(
      (failure) => emit(
        state.copyWith(status: RequestStatus.failure, error: failure.message),
      ),
      (data) => emit(
        state.copyWith(
          status: RequestStatus.initial,
          step: data.needsVerification ? OrderStep.code : OrderStep.success,
          verifyPhone: data.phone ?? params.phone,
          orderId: data.orderId,
        ),
      ),
    );
  }

  Future<void> _onCodeSubmitted(
    OrderCodeSubmitted event,
    Emitter<OrderState> emit,
  ) async {
    final params = state.params;
    if (params == null || state.isLoading) return;
    emit(state.copyWith(status: RequestStatus.loading));

    final result = await _verifyOrder(
      VerifyServiceOrderParams(
        order: params,
        code: event.code,
        phone: state.verifyPhone ?? params.phone,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(status: RequestStatus.failure, error: failure.message),
      ),
      (orderId) => emit(
        state.copyWith(
          status: RequestStatus.success,
          step: OrderStep.success,
          orderId: orderId,
        ),
      ),
    );
  }

  void _onEditRequested(OrderEditRequested event, Emitter<OrderState> emit) {
    emit(state.copyWith(step: OrderStep.form, status: RequestStatus.initial));
  }
}
