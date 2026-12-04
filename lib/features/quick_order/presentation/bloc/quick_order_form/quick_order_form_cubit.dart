import '../../../../../src.dart';

/// Tezkor ariza formasining ko'rinish holati: telefon qulfi va xatolar
/// ko'rsatilsinmi.
class QuickOrderFormState extends Equatable {
  /// Kirgan foydalanuvchining raqami — "Tahrirlash" bosilguncha qulflangan.
  final bool phoneLocked;

  /// Yuborishga urinildi — bo'sh maydonlar xato bilan ko'rsatiladi.
  final bool showErrors;

  const QuickOrderFormState({required this.phoneLocked, required this.showErrors});

  QuickOrderFormState copyWith({bool? phoneLocked, bool? showErrors}) => QuickOrderFormState(
        phoneLocked: phoneLocked ?? this.phoneLocked,
        showErrors: showErrors ?? this.showErrors,
      );

  @override
  List<Object?> get props => [phoneLocked, showErrors];
}

class QuickOrderFormCubit extends Cubit<QuickOrderFormState> {
  QuickOrderFormCubit() : super(const QuickOrderFormState(phoneLocked: false, showErrors: false));

  void phoneLocked(bool locked) => emit(state.copyWith(phoneLocked: locked));

  void showErrors(bool show) => emit(state.copyWith(showErrors: show));
}
