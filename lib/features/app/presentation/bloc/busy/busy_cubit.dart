import '../../../../../src.dart';

/// Amal bajarilmoqda (tugmada yuklanish).
class BusyCubit extends Cubit<bool> {
  BusyCubit() : super(false);

  void set(bool busy) {
    if (!isClosed && busy != state) emit(busy);
  }
}
