import '../../../../../src.dart';

/// "Shartlarga roziman" belgisi va uning xatosi (yuborishda belgilanmagan).
class TermsState extends Equatable {
  final bool accepted;
  final bool showError;

  const TermsState({this.accepted = false, this.showError = false});

  @override
  List<Object?> get props => [accepted, showError];
}

class TermsCubit extends Cubit<TermsState> {
  TermsCubit() : super(const TermsState());

  /// Belgilandi — xato yo'qoladi.
  void set(bool accepted) =>
      emit(TermsState(accepted: accepted, showError: accepted ? false : state.showError));

  void toggle() => set(!state.accepted);

  /// Yuborishda: belgilanmagan bo'lsa xato ko'rsatiladi.
  bool validate() {
    emit(TermsState(accepted: state.accepted, showError: !state.accepted));
    return state.accepted;
  }
}
