import '../../../../../src.dart';

/// Tezkor ariza formasining ko'rinish holati: tumanlar ro'yxati, telefon
/// qulfi, xatolar ko'rsatilsinmi va muvaffaqiyat ekranidagi ariza raqami.
class QuickOrderFormState extends Equatable {
  /// Tumanlar: serverdan kelguncha — ilovadagi ro'yxat.
  final List<District> districts;

  /// Kirgan foydalanuvchining raqami — "Tahrirlash" bosilguncha qulflangan.
  final bool phoneLocked;

  /// Yuborishga urinildi — bo'sh maydonlar xato bilan ko'rsatiladi.
  final bool showErrors;

  /// Server qaytargan raqam (`JB-{order_id}`); bo'lmasa — vaqtinchalik.
  final String requestNumber;

  const QuickOrderFormState({
    required this.districts,
    required this.phoneLocked,
    required this.showErrors,
    required this.requestNumber,
  });

  QuickOrderFormState copyWith({
    List<District>? districts,
    bool? phoneLocked,
    bool? showErrors,
    String? requestNumber,
  }) {
    return QuickOrderFormState(
      districts: districts ?? this.districts,
      phoneLocked: phoneLocked ?? this.phoneLocked,
      showErrors: showErrors ?? this.showErrors,
      requestNumber: requestNumber ?? this.requestNumber,
    );
  }

  @override
  List<Object?> get props => [districts, phoneLocked, showErrors, requestNumber];
}

class QuickOrderFormCubit extends Cubit<QuickOrderFormState> {
  QuickOrderFormCubit()
      : super(QuickOrderFormState(
          districts: Districts.all,
          phoneLocked: false,
          showErrors: false,
          requestNumber: temporaryNumber(),
        ));

  static String temporaryNumber() =>
      'JB-${20000 + DateTime.now().millisecondsSinceEpoch % 9000}';

  void districtsLoaded(List<District> list) => emit(state.copyWith(districts: list));

  void phoneLocked(bool locked) => emit(state.copyWith(phoneLocked: locked));

  void showErrors(bool show) => emit(state.copyWith(showErrors: show));

  /// Ariza yuborildi: server raqami (`order_id`) yoki vaqtinchalik.
  void submitted(int? orderId) => emit(state.copyWith(
        requestNumber: orderId == null ? temporaryNumber() : MyOrderApiMapper.numberOf(orderId),
      ));
}
