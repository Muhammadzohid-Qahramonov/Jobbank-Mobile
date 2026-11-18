part of 'categories_bloc.dart';

enum CategoriesStatus { initial, loading, success, failure }

class CategoriesState extends Equatable {
  final CategoriesStatus status;
  final List<CategoryEntity> categories;
  final String? error;

  const CategoriesState({
    this.status = CategoriesStatus.initial,
    this.categories = const [],
    this.error,
  });

  bool get isLoading =>
      status == CategoriesStatus.loading || status == CategoriesStatus.initial;

  CategoriesState copyWith({
    CategoriesStatus? status,
    List<CategoryEntity>? categories,
    String? error,
  }) {
    return CategoriesState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, categories, error];
}
