import '../../../../../src.dart';

/// Sahifa joyida turibdimi ([settled]) — o'tish (ustiga sahifa ochilishi /
/// yopilishi, orqaga surish) tugaganmi. Har tugashda [generation] oshadi:
/// liquid glass bar shu kalit bilan yangidan quriladi.
class RouteSettleState extends Equatable {
  final bool settled;
  final int generation;

  const RouteSettleState({this.settled = true, this.generation = 0});

  @override
  List<Object?> get props => [settled, generation];
}

class RouteSettleCubit extends Cubit<RouteSettleState> {
  RouteSettleCubit() : super(const RouteSettleState());

  /// O'tish holati o'zgardi.
  void update(bool settled) {
    if (settled == state.settled) return;
    emit(RouteSettleState(
      settled: settled,
      generation: settled ? state.generation + 1 : state.generation,
    ));
  }

  /// Boshlang'ich holat (generation o'zgarmaydi).
  void reset(bool settled) {
    if (settled != state.settled) {
      emit(RouteSettleState(settled: settled, generation: state.generation));
    }
  }
}
