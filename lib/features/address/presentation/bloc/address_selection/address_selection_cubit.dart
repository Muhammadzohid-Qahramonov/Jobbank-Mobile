import '../../../../../src.dart';

/// "Manzilni tanlang" oynasida belgilangan manzil ID si (`null` — hech biri).
class AddressSelectionCubit extends Cubit<String?> {
  AddressSelectionCubit([super.initial]);

  void select(String id) => emit(id);
}
