part of 'categories_bloc.dart';

sealed class CategoriesEvent extends Equatable {
  const CategoriesEvent();

  @override
  List<Object?> get props => [];
}

/// Kategoriyalarni yuklash (sahifa ochilganda).
class CategoriesRequested extends CategoriesEvent {
  const CategoriesRequested();
}

/// Pull-to-refresh yoki qayta urinish.
class CategoriesRefreshed extends CategoriesEvent {
  const CategoriesRefreshed();
}
