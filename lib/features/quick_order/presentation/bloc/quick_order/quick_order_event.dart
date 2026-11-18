part of 'quick_order_bloc.dart';

sealed class QuickOrderEvent extends Equatable {
  const QuickOrderEvent();

  @override
  List<Object?> get props => [];
}

/// Sahifa ochilganda kategoriyalarni yuklash.
class QuickOrderStarted extends QuickOrderEvent {
  const QuickOrderStarted();
}

class QuickOrderCategorySelected extends QuickOrderEvent {
  final CategoryEntity category;

  const QuickOrderCategorySelected(this.category);

  @override
  List<Object?> get props => [category];
}

class QuickOrderSubCategorySelected extends QuickOrderEvent {
  final CategoryEntity subCategory;

  const QuickOrderSubCategorySelected(this.subCategory);

  @override
  List<Object?> get props => [subCategory];
}

class QuickOrderDistrictSelected extends QuickOrderEvent {
  final String districtSlug;

  const QuickOrderDistrictSelected(this.districtSlug);

  @override
  List<Object?> get props => [districtSlug];
}

/// "Buyurtmani tasdiqlash" — SMS kod so'raladi.
class QuickOrderSubmitted extends QuickOrderEvent {
  final String phone;
  final String notes;

  const QuickOrderSubmitted({required this.phone, required this.notes});

  @override
  List<Object?> get props => [phone, notes];
}

class QuickOrderCodeSubmitted extends QuickOrderEvent {
  final String code;

  const QuickOrderCodeSubmitted(this.code);

  @override
  List<Object?> get props => [code];
}

class QuickOrderCodeResent extends QuickOrderEvent {
  const QuickOrderCodeResent();
}

class QuickOrderEditRequested extends QuickOrderEvent {
  const QuickOrderEditRequested();
}

/// Muvaffaqiyatdan keyin yangi ariza.
class QuickOrderReset extends QuickOrderEvent {
  const QuickOrderReset();
}
