import '../../../../../src.dart';

/// Tanlangan indeks: tab, sahifa (galereya, onboarding) va hokazo.
class IndexCubit extends Cubit<int> {
  IndexCubit([super.initial = 0]);

  void set(int index) {
    if (index != state) emit(index);
  }
}
