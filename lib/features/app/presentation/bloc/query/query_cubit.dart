import '../../../../../src.dart';

/// Qidiruv / filtr matni (maydonga yozilgani).
class QueryCubit extends Cubit<String> {
  QueryCubit([super.initial = '']);

  void set(String query) {
    if (query != state) emit(query);
  }
}
