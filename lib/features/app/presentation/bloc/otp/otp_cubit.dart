import 'dart:async';

import '../../../../../src.dart';

/// SMS kod maydoni: kiritilgan kod va "Qayta yuborish"gacha qolgan soniya.
class OtpState extends Equatable {
  final String code;
  final int secondsLeft;

  const OtpState({this.code = '', this.secondsLeft = 0});

  bool get canResend => secondsLeft == 0;

  @override
  List<Object?> get props => [code, secondsLeft];
}

class OtpCubit extends Cubit<OtpState> {
  static const int cooldownSeconds = 60;

  Timer? _timer;

  OtpCubit() : super(const OtpState(secondsLeft: cooldownSeconds)) {
    _tick();
  }

  void codeChanged(String code) {
    if (code != state.code) emit(OtpState(code: code, secondsLeft: state.secondsLeft));
  }

  /// "Qayta yuborish" — [cooldownSeconds] soniyalik kutish.
  void startCooldown() {
    emit(OtpState(code: state.code, secondsLeft: cooldownSeconds));
    _tick();
  }

  void _tick() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final left = state.secondsLeft - 1;
      if (left <= 0) timer.cancel();
      emit(OtpState(code: state.code, secondsLeft: left < 0 ? 0 : left));
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
