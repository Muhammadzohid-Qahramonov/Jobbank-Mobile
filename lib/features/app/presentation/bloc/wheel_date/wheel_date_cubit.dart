import '../../../../../src.dart';

/// Barabanli sana tanlagichdagi kun / oy / yil.
class WheelDateState extends Equatable {
  final int day;
  final int month;
  final int year;

  const WheelDateState({required this.day, required this.month, required this.year});

  int get daysInMonth => DateUtils.getDaysInMonth(year, month);

  @override
  List<Object?> get props => [day, month, year];
}

class WheelDateCubit extends Cubit<WheelDateState> {
  WheelDateCubit(DateTime initial)
      : super(WheelDateState(day: initial.day, month: initial.month, year: initial.year));

  void setDay(int day) => emit(WheelDateState(day: day, month: state.month, year: state.year));

  void setMonth(int month) => _emitClamped(state.day, month, state.year);

  void setYear(int year) => _emitClamped(state.day, state.month, year);

  /// Kun oy uzunligidan oshib ketsa (31-fevral) — oxirgi kunga tushiriladi.
  void _emitClamped(int day, int month, int year) {
    final max = DateUtils.getDaysInMonth(year, month);
    emit(WheelDateState(day: day > max ? max : day, month: month, year: year));
  }
}
