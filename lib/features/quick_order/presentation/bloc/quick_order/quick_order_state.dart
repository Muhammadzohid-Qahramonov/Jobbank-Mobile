part of 'quick_order_bloc.dart';

enum QuickOrderStep { form, code, success }

class QuickOrderState extends Equatable {
  final QuickOrderStep step;
  final RequestStatus status;
  final RequestStatus categoriesStatus;
  final List<CategoryEntity> categories;
  final CategoryEntity? category;
  final CategoryEntity? subCategory;
  final String? districtSlug;
  final QuickOrderParams? params;
  final String? error;

  const QuickOrderState({
    this.step = QuickOrderStep.form,
    this.status = RequestStatus.initial,
    this.categoriesStatus = RequestStatus.initial,
    this.categories = const [],
    this.category,
    this.subCategory,
    this.districtSlug,
    this.params,
    this.error,
  });

  bool get isLoading => status == RequestStatus.loading;

  /// Saytdagidek: avval "featured" subkategoriyalar, bo'lmasa hammasi.
  List<CategoryEntity> get subCategories {
    final children = category?.children ?? const <CategoryEntity>[];
    final featured = children.where((c) => c.isFeatured).toList();
    return featured.isNotEmpty ? featured : children;
  }

  QuickOrderState copyWith({
    QuickOrderStep? step,
    RequestStatus? status,
    RequestStatus? categoriesStatus,
    List<CategoryEntity>? categories,
    CategoryEntity? category,
    CategoryEntity? subCategory,
    bool clearSubCategory = false,
    String? districtSlug,
    QuickOrderParams? params,
    String? error,
  }) {
    return QuickOrderState(
      step: step ?? this.step,
      status: status ?? this.status,
      categoriesStatus: categoriesStatus ?? this.categoriesStatus,
      categories: categories ?? this.categories,
      category: category ?? this.category,
      subCategory: clearSubCategory ? null : (subCategory ?? this.subCategory),
      districtSlug: districtSlug ?? this.districtSlug,
      params: params ?? this.params,
      error: error,
    );
  }

  @override
  List<Object?> get props => [
        step,
        status,
        categoriesStatus,
        categories,
        category,
        subCategory,
        districtSlug,
        params,
        error,
      ];
}
