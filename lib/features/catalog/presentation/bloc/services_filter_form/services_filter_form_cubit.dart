import 'dart:async';

import '../../../../../src.dart';

/// Xizmatlar filtri oynasidagi tanlovlar va natijalar soni.
class ServicesFilterFormState extends Equatable {
  static const RangeValues defaultPrice = RangeValues(50000, 500000);

  final int? category;
  final int? subCategory;

  /// Yo'nalishlar ro'yxati ochiqmi (dizayn 2.2c).
  final bool subOpen;
  final RangeValues price;

  /// Narx qo'lda kiritilganmi (aks holda filtrga qo'shilmaydi).
  final bool priceTouched;
  final double? rating;
  final String query;

  /// Shu filtr bo'yicha natijalar soni (noma'lum — `null`).
  final int? count;

  const ServicesFilterFormState({
    this.category,
    this.subCategory,
    this.subOpen = false,
    this.price = defaultPrice,
    this.priceTouched = false,
    this.rating,
    this.query = '',
    this.count,
  });

  ServiceFilter get filter => ServiceFilter(
        categoryIds: {if (category != null) category!},
        subCategoryId: category == null ? null : subCategory,
        minPrice: priceTouched ? price.start.round() : null,
        maxPrice: priceTouched ? price.end.round() : null,
        minRating: rating,
        query: query.trim().isEmpty ? null : query.trim(),
      );

  ServicesFilterFormState copyWith({
    int? Function()? category,
    int? Function()? subCategory,
    bool? subOpen,
    RangeValues? price,
    bool? priceTouched,
    double? Function()? rating,
    String? query,
    int? Function()? count,
  }) {
    return ServicesFilterFormState(
      category: category != null ? category() : this.category,
      subCategory: subCategory != null ? subCategory() : this.subCategory,
      subOpen: subOpen ?? this.subOpen,
      price: price ?? this.price,
      priceTouched: priceTouched ?? this.priceTouched,
      rating: rating != null ? rating() : this.rating,
      query: query ?? this.query,
      count: count != null ? count() : this.count,
    );
  }

  @override
  List<Object?> get props =>
      [category, subCategory, subOpen, price, priceTouched, rating, query, count];
}

/// Natijalar soni: [localCount] berilsa — darhol shu bilan, aks holda
/// o'zgarishlar to'xtagach (400 ms) `GetServicesUseCase` orqali serverdan.
class ServicesFilterFormCubit extends Cubit<ServicesFilterFormState> {
  static const Duration _countDebounce = Duration(milliseconds: 400);

  final GetServicesUseCase _getServices;
  final int Function(ServiceFilter filter)? localCount;
  final String? keywords;

  Timer? _countTimer;
  int _request = 0;

  ServicesFilterFormCubit(
    this._getServices, {
    required ServiceFilter initial,
    this.localCount,
    this.keywords,
    int? initialCount,
  }) : super(ServicesFilterFormState(
          category: initial.categoryIds.isEmpty ? null : initial.categoryIds.first,
          subCategory: initial.subCategoryId,
          price: RangeValues(
            (initial.minPrice ?? 50000).toDouble(),
            (initial.maxPrice ?? 500000).toDouble(),
          ),
          priceTouched: initial.minPrice != null || initial.maxPrice != null,
          rating: initial.minRating,
          query: initial.query ?? '',
          count: localCount?.call(initial) ?? initialCount,
        ));

  /// Kategoriya (qayta bosilsa — bekor); yo'nalish tozalanadi.
  void selectCategory(int id) => _changed(state.copyWith(
        category: () => state.category == id ? null : id,
        subCategory: () => null,
        subOpen: false,
      ));

  /// Yo'nalish (`null` — barchasi); ro'yxat yopiladi.
  void selectSub(int? id) => _changed(state.copyWith(subCategory: () => id, subOpen: false));

  void toggleSubOpen() => emit(state.copyWith(subOpen: !state.subOpen));

  /// Narx "Dan"/"Gacha" maydonlaridan.
  void setPrice({double? start, double? end}) => _changed(state.copyWith(
        price: RangeValues(start ?? state.price.start, end ?? state.price.end),
        priceTouched: true,
      ));

  void setRating(double? rating) => _changed(state.copyWith(rating: () => rating));

  void setQuery(String query) => _changed(state.copyWith(query: query));

  void reset() => _changed(ServicesFilterFormState(count: state.count));

  void _changed(ServicesFilterFormState next) {
    final local = localCount;
    if (local != null) {
      emit(next.copyWith(count: () => local(next.filter)));
      return;
    }
    emit(next);
    _countTimer?.cancel();
    _countTimer = Timer(_countDebounce, _loadCount);
  }

  Future<void> _loadCount() async {
    final request = ++_request;
    final result = await _getServices(GetServicesParams(keywords: keywords, filter: state.filter));
    if (isClosed || request != _request) return;
    result.fold((_) {}, (r) => emit(state.copyWith(count: () => r.totalCount)));
  }

  @override
  Future<void> close() {
    _countTimer?.cancel();
    return super.close();
  }
}
