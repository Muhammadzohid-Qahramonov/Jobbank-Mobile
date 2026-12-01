import '../../../../../src.dart';

/// Tanlangan yulduzlar soni (0 — tanlanmagan, 1…5).
class RatingStarsCubit extends Cubit<int> {
  RatingStarsCubit([super.initial = 0]);

  void set(int stars) => emit(stars);
}
