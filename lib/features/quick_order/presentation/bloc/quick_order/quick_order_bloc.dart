import '../../../../../src.dart';

part 'quick_order_event.dart';
part 'quick_order_state.dart';

/// Tezkor ariza (mijoz): kategoriya → subkategoriya → viloyat → tuman →
/// telefon/izoh → `POST /tezkor/orders`. SMS tasdiqlash yo'q.
@injectable
class QuickOrderBloc extends Bloc<QuickOrderEvent, QuickOrderState> {
  final GetCategoriesUseCase _getCategories;
  final GetQuickOrderRegionsUseCase _getRegions;
  final GetQuickOrderDistrictsUseCase _getDistricts;
  final CreateQuickOrderUseCase _create;

  QuickOrderBloc(this._getCategories, this._getRegions, this._getDistricts, this._create)
      : super(const QuickOrderState()) {
    on<QuickOrderStarted>(_onStarted);
    on<QuickOrderCategorySelected>(_onCategorySelected);
    on<QuickOrderSubCategorySelected>(_onSubCategorySelected);
    on<QuickOrderRegionSelected>(_onRegionSelected);
    on<QuickOrderDistrictSelected>(_onDistrictSelected);
    on<QuickOrderDistrictsRetried>(_onDistrictsRetried);
    on<QuickOrderSubmitted>(_onSubmitted);
    on<QuickOrderReset>(_onReset);
  }

  Future<void> _onStarted(QuickOrderStarted event, Emitter<QuickOrderState> emit) async {
    emit(state.copyWith(
      categoriesStatus: RequestStatus.loading,
      regionsStatus: state.regions.isEmpty ? RequestStatus.loading : state.regionsStatus,
    ));
    // Kategoriyalar va viloyatlar parallel.
    final categoriesFuture = _getCategories(const NoParams());
    final regionsFuture = state.regions.isEmpty ? _getRegions(const NoParams()) : null;

    final categories = await categoriesFuture;
    categories.fold(
      (failure) => emit(state.copyWith(categoriesStatus: RequestStatus.failure, error: failure.message)),
      (list) => emit(state.copyWith(categoriesStatus: RequestStatus.success, categories: list)),
    );

    if (regionsFuture == null) return;
    final regions = await regionsFuture;
    QuickOrderPlace? initial;
    regions.fold(
      (failure) => emit(state.copyWith(regionsStatus: RequestStatus.failure)),
      (list) {
        initial = state.region ?? _defaultRegion(list);
        emit(state.copyWith(regionsStatus: RequestStatus.success, regions: list, region: initial));
      },
    );
    final region = initial;
    if (region != null) await _loadDistricts(region, emit);
  }

  /// Standart — Toshkent shahri (ilova hozircha asosan shu yerda ishlaydi).
  static QuickOrderPlace? _defaultRegion(List<QuickOrderPlace> list) {
    for (final r in list) {
      final name = r.nameUz.toLowerCase();
      if (name.contains('toshkent') && (name.contains('shahri') || name.contains('shahar'))) return r;
    }
    return null;
  }

  void _onCategorySelected(QuickOrderCategorySelected event, Emitter<QuickOrderState> emit) {
    if (event.category.id == state.category?.id) return;
    emit(state.copyWith(category: event.category, clearSubCategory: true));
  }

  void _onSubCategorySelected(QuickOrderSubCategorySelected event, Emitter<QuickOrderState> emit) {
    emit(state.copyWith(subCategory: event.subCategory));
  }

  Future<void> _onRegionSelected(QuickOrderRegionSelected event, Emitter<QuickOrderState> emit) async {
    if (event.region.id == state.region?.id && state.districtsStatus != RequestStatus.failure) return;
    emit(state.copyWith(region: event.region, clearDistrict: true, districts: const []));
    await _loadDistricts(event.region, emit);
  }

  Future<void> _onDistrictsRetried(QuickOrderDistrictsRetried event, Emitter<QuickOrderState> emit) async {
    final region = state.region;
    if (region != null) await _loadDistricts(region, emit);
  }

  Future<void> _loadDistricts(QuickOrderPlace region, Emitter<QuickOrderState> emit) async {
    emit(state.copyWith(districtsStatus: RequestStatus.loading));
    final result = await _getDistricts(region.id);
    // Kutish paytida boshqa viloyat tanlangan bo'lsa — eski javob tashlanadi.
    if (state.region?.id != region.id) return;
    result.fold(
      (failure) => emit(state.copyWith(districtsStatus: RequestStatus.failure, districts: const [])),
      (list) => emit(state.copyWith(districtsStatus: RequestStatus.success, districts: list)),
    );
  }

  void _onDistrictSelected(QuickOrderDistrictSelected event, Emitter<QuickOrderState> emit) {
    emit(state.copyWith(district: event.district));
  }

  Future<void> _onSubmitted(QuickOrderSubmitted event, Emitter<QuickOrderState> emit) async {
    final category = state.category;
    final sub = state.subCategory;
    final region = state.region;
    if (category == null || sub == null || region == null || !state.selectsOk || state.isLoading) return;
    final district = state.district;

    final params = QuickOrderParams(
      phone: PhoneUtils.to998(event.phone),
      categoryId: category.id,
      subCategoryId: sub.id,
      regionId: region.id,
      districtId: district?.id,
      // Ustaga ko'rinadigan manzil: "Toshkent shahri, Chilonzor".
      address: [region.nameUz, if (district != null) district.nameUz].join(', '),
      priceRange: QuickOrderParams.priceRangeOf(sub.price),
      notes: event.notes,
    );
    emit(state.copyWith(status: RequestStatus.loading, params: params));
    final result = await _create(params);
    result.fold(
      (failure) => emit(state.copyWith(status: RequestStatus.failure, error: failure.message)),
      (created) => emit(state.copyWith(
        status: RequestStatus.success,
        step: QuickOrderStep.success,
        result: created,
      )),
    );
  }

  /// Yangi ariza: tanlangan hudud va yuklangan ro'yxatlar qoladi.
  void _onReset(QuickOrderReset event, Emitter<QuickOrderState> emit) {
    emit(QuickOrderState(
      categories: state.categories,
      categoriesStatus: state.categoriesStatus,
      regionsStatus: state.regionsStatus,
      regions: state.regions,
      region: state.region,
      districtsStatus: state.districtsStatus,
      districts: state.districts,
    ));
  }
}
