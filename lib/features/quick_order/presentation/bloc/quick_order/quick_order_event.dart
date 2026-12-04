part of 'quick_order_bloc.dart';

sealed class QuickOrderEvent extends Equatable {
  const QuickOrderEvent();

  @override
  List<Object?> get props => [];
}

/// Sahifa ochilganda: kategoriyalar va viloyatlar yuklanadi.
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

/// Viloyat / shahar tanlandi — uning tumanlari yuklanadi.
class QuickOrderRegionSelected extends QuickOrderEvent {
  final QuickOrderPlace region;

  const QuickOrderRegionSelected(this.region);

  @override
  List<Object?> get props => [region];
}

class QuickOrderDistrictSelected extends QuickOrderEvent {
  final QuickOrderPlace district;

  const QuickOrderDistrictSelected(this.district);

  @override
  List<Object?> get props => [district];
}

/// Tumanlarni qayta yuklash (internet xatosidan keyin).
class QuickOrderDistrictsRetried extends QuickOrderEvent {
  const QuickOrderDistrictsRetried();
}

/// "Buyurtmani tasdiqlash" — ariza darhol yuboriladi (SMS bosqichi yo'q).
class QuickOrderSubmitted extends QuickOrderEvent {
  final String phone;
  final String notes;

  const QuickOrderSubmitted({required this.phone, required this.notes});

  @override
  List<Object?> get props => [phone, notes];
}

/// Muvaffaqiyatdan keyin yangi ariza.
class QuickOrderReset extends QuickOrderEvent {
  const QuickOrderReset();
}
