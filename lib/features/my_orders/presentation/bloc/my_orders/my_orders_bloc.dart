import 'dart:async';

import '../../../../../src.dart';

part 'my_orders_event.dart';
part 'my_orders_state.dart';

/// "Buyurtmalarim" — ilova darajasida (pastki menyu, tafsilot sahifasi va
/// buyurtma berilgandan keyin yangilash uchun).
@injectable
class MyOrdersBloc extends Bloc<MyOrdersEvent, MyOrdersState> {
  final GetMyOrdersUseCase _getOrders;
  final CancelMyOrderUseCase _cancel;
  final RateMyOrderUseCase _rate;
  final AddMyOrderUseCase _add;
  final GetMyOrderUseCase _getOrder;

  MyOrdersBloc(this._getOrders, this._cancel, this._rate, this._add, this._getOrder)
      : super(const MyOrdersState()) {
    on<MyOrderDetailRequested>(_onDetailRequested);
    on<MyOrderReplaced>((event, emit) => emit(state.copyWith(orders: _upsert(event.order))));
    on<MyOrdersStarted>(_onLoad);
    on<MyOrdersRefreshed>((event, emit) async {
      try {
        await _onLoad(event, emit);
      } finally {
        event.done.finish();
      }
    });
    on<MyOrderCancelled>(_onCancelled);
    on<MyOrderRated>(_onRated);
    on<MyOrderAdded>(_onAdded);
  }

  Future<void> _onAdded(MyOrderAdded event, Emitter<MyOrdersState> emit) async {
    final result = await _add(event.order);
    result.fold(
      (failure) => emit(state.copyWith(error: failure.message)),
      (order) => emit(state.copyWith(
        orders: [order, ...state.orders.where((o) => o.number != order.number)],
      )),
    );
    // Server ro'yxatini yangilash (yangi buyurtma u yerda yaratilgan).
    add(const MyOrdersRefreshed());
  }

  Future<void> _onLoad(MyOrdersEvent event, Emitter<MyOrdersState> emit) async {
    if (state.orders.isEmpty) emit(state.copyWith(status: RequestStatus.loading));
    final result = await _getOrders(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(status: RequestStatus.failure, error: failure.message)),
      (orders) => emit(state.copyWith(status: RequestStatus.success, orders: orders)),
    );
  }

  Future<void> _onCancelled(MyOrderCancelled event, Emitter<MyOrdersState> emit) async {
    final result = await _cancel(CancelMyOrderParams(
      number: event.number,
      reason: event.reason,
      comment: event.comment,
    ));
    result.fold(
      (failure) => emit(state.copyWith(error: failure.message)),
      (order) => emit(state.copyWith(orders: _replace(order))),
    );
  }

  Future<void> _onRated(MyOrderRated event, Emitter<MyOrdersState> emit) async {
    final result = await _rate(RateMyOrderParams(
      number: event.number,
      rating: event.rating,
      comment: event.comment,
      photos: event.photos,
    ));
    result.fold(
      (failure) => emit(state.copyWith(error: failure.message)),
      (order) => emit(state.copyWith(orders: _replace(order))),
    );
  }

  Future<void> _onDetailRequested(
    MyOrderDetailRequested event,
    Emitter<MyOrdersState> emit,
  ) async {
    try {
      final result = await _getOrder(event.number);
      // Xatoda ro'yxatdagi ma'lumot ko'rsatilaveradi.
      result.fold((_) {}, (order) => emit(state.copyWith(orders: _upsert(order))));
    } finally {
      event.done.finish();
    }
  }

  List<MyOrderEntity> _replace(MyOrderEntity order) =>
      [for (final o in state.orders) o.number == order.number ? order : o];

  /// Bor bo'lsa almashtiradi, bo'lmasa boshiga qo'shadi.
  List<MyOrderEntity> _upsert(MyOrderEntity order) =>
      state.orders.any((o) => o.number == order.number) ? _replace(order) : [order, ...state.orders];
}
