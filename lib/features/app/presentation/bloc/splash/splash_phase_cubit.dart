import '../../../../../src.dart';

/// Splash bosqichi: logo, yuklanish yoki internet yo'q.
enum SplashPhase { intro, loading, offline }

class SplashPhaseCubit extends Cubit<SplashPhase> {
  SplashPhaseCubit() : super(SplashPhase.intro);

  void set(SplashPhase phase) {
    if (!isClosed) emit(phase);
  }
}
