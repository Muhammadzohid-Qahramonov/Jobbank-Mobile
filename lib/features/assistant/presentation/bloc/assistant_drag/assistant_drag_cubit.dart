import '../../../../../src.dart';

/// Suzuvchi AI tugmasini sudrash holati.
class AssistantDragState extends Equatable {
  /// Tugma joyi ekran o'lchamiga nisbatan (0..1) — burilish yoki klaviatura
  /// ochilganda ham joyida qoladi. `null` — standart joy.
  final Offset? relative;
  final bool dragging;

  /// Tugma ✕ (yashirish) ustida.
  final bool overTarget;

  /// Barmoq tugmaning qayeridan ushlagan.
  final Offset grabOffset;

  /// Sudrash paytidagi aniq joy (piksel).
  final Offset dragPosition;

  const AssistantDragState({
    this.relative,
    this.dragging = false,
    this.overTarget = false,
    this.grabOffset = Offset.zero,
    this.dragPosition = Offset.zero,
  });

  @override
  List<Object?> get props => [relative, dragging, overTarget, grabOffset, dragPosition];
}

class AssistantDragCubit extends Cubit<AssistantDragState> {
  AssistantDragCubit() : super(const AssistantDragState());

  void start({required Offset grabOffset, required Offset position}) => emit(AssistantDragState(
        relative: state.relative,
        dragging: true,
        grabOffset: grabOffset,
        dragPosition: position,
      ));

  void move({required Offset position, required bool overTarget}) => emit(AssistantDragState(
        relative: state.relative,
        dragging: true,
        overTarget: overTarget,
        grabOffset: state.grabOffset,
        dragPosition: position,
      ));

  /// Chetga yopishdi — yangi joy ([relative]).
  void drop(Offset relative) => emit(AssistantDragState(relative: relative));

  /// ✕ ustida qo'yildi — yordamchi yashirildi; qayta yoqilganda standart joyda.
  void hidden() => emit(const AssistantDragState());

  void cancel() => emit(AssistantDragState(relative: state.relative));
}
