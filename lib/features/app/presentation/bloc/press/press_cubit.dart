import '../../../../../src.dart';

/// Barmoq bosib turibdimi (bosilish effekti uchun).
class PressCubit extends Cubit<bool> {
  PressCubit() : super(false);

  void set(bool down) {
    if (down != state) emit(down);
  }
}
