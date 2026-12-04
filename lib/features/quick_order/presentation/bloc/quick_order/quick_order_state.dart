part of 'quick_order_bloc.dart';

enum QuickOrderStep { form, success }

class QuickOrderState extends Equatable {
  final QuickOrderStep step;

  /// Ariza yuborish holati.
  final RequestStatus status;
  final RequestStatus categoriesStatus;
  final List<CategoryEntity> categories;
  final CategoryEntity? category;
  final CategoryEntity? subCategory;

  /// Viloyat / shahar va tumanlar (serverdan).
  final RequestStatus regionsStatus;
  final List<QuickOrderPlace> regions;
  final QuickOrderPlace? region;
  final RequestStatus districtsStatus;
  final List<QuickOrderPlace> districts;
  final QuickOrderPlace? district;

  /// Yuborilgan ariza (muvaffaqiyat ekrani uchun).
  final QuickOrderParams? params;
  final QuickOrderResult? result;
  final String? error;

  const QuickOrderState({
    this.step = QuickOrderStep.form,
    this.status = RequestStatus.initial,
    this.categoriesStatus = RequestStatus.initial,
    this.categories = const [],
    this.category,
    this.subCategory,
    this.regionsStatus = RequestStatus.initial,
    this.regions = const [],
    this.region,
    this.districtsStatus = RequestStatus.initial,
    this.districts = const [],
    this.district,
    this.params,
    this.result,
    this.error,
  });

  bool get isLoading => status == RequestStatus.loading;

  /// Saytdagidek: avval "featured" subkategoriyalar, bo'lmasa hammasi.
  List<CategoryEntity> get subCategories {
    final children = category?.children ?? const <CategoryEntity>[];
    final featured = children.where((c) => c.isFeatured).toList();
    return featured.isNotEmpty ? featured : children;
  }

  /// Tuman majburiy — tanlangan viloyatda tumanlar bo'lsa.
  bool get districtRequired => districts.isNotEmpty;

  /// Barcha tanlovlar qilinganmi (telefon va izohdan tashqari).
  bool get selectsOk =>
      category != null &&
      subCategory != null &&
      region != null &&
      (!districtRequired || district != null);

  QuickOrderState copyWith({
    QuickOrderStep? step,
    RequestStatus? status,
    RequestStatus? categoriesStatus,
    List<CategoryEntity>? categories,
    CategoryEntity? category,
    CategoryEntity? subCategory,
    bool clearSubCategory = false,
    RequestStatus? regionsStatus,
    List<QuickOrderPlace>? regions,
    QuickOrderPlace? region,
    RequestStatus? districtsStatus,
    List<QuickOrderPlace>? districts,
    QuickOrderPlace? district,
    bool clearDistrict = false,
    QuickOrderParams? params,
    QuickOrderResult? result,
    String? error,
  }) {
    return QuickOrderState(
      step: step ?? this.step,
      status: status ?? this.status,
      categoriesStatus: categoriesStatus ?? this.categoriesStatus,
      categories: categories ?? this.categories,
      category: category ?? this.category,
      subCategory: clearSubCategory ? null : (subCategory ?? this.subCategory),
      regionsStatus: regionsStatus ?? this.regionsStatus,
      regions: regions ?? this.regions,
      region: region ?? this.region,
      districtsStatus: districtsStatus ?? this.districtsStatus,
      districts: districts ?? this.districts,
      district: clearDistrict ? null : (district ?? this.district),
      params: params ?? this.params,
      result: result ?? this.result,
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
        regionsStatus,
        regions,
        region,
        districtsStatus,
        districts,
        district,
        params,
        result,
        error,
      ];
}
