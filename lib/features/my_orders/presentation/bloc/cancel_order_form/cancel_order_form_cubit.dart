import '../../../../../src.dart';

/// "Buyurtmani bekor qilish" oynasi: tanlangan sabab va izoh.
class CancelOrderFormState extends Equatable {
  final MyOrderCancelReason? reason;
  final String comment;

  const CancelOrderFormState({this.reason, this.comment = ''});

  @override
  List<Object?> get props => [reason, comment];
}

class CancelOrderFormCubit extends Cubit<CancelOrderFormState> {
  CancelOrderFormCubit() : super(const CancelOrderFormState());

  void reason(MyOrderCancelReason value) =>
      emit(CancelOrderFormState(reason: value, comment: state.comment));

  void comment(String value) {
    if (value != state.comment) {
      emit(CancelOrderFormState(reason: state.reason, comment: value));
    }
  }
}
