import '../../../../../src.dart';

part 'quick_order_event.dart';
part 'quick_order_state.dart';

@injectable
class QuickOrderBloc extends Bloc<QuickOrderEvent, QuickOrderState> {
  final GetCategoriesUseCase _getCategories;
  final SendQuickOrderCodeUseCase _sendCode;
  final ConfirmQuickOrderUseCase _confirm;

  QuickOrderBloc(this._getCategories, this._sendCode, this._confirm)
      : super(const QuickOrderState()) {
    on<QuickOrderStarted>(_onStarted);
    on<QuickOrderCategorySelected>(_onCategorySelected);
    on<QuickOrderSubCategorySelected>(_onSubCategorySelected);
    on<QuickOrderDistrictSelected>(_onDistrictSelected);
    on<QuickOrderSubmitted>(_onSubmitted);
    on<QuickOrderCodeSubmitted>(_onCodeSubmitted);
    on<QuickOrderCodeResent>(_onCodeResent);
    on<QuickOrderEditRequested>(_onEditRequested);
    on<QuickOrderReset>(_onReset);
  }

  Future<void> _onStarted(
    QuickOrderStarted event,
    Emitter<QuickOrderState> emit,
  ) async {
    emit(state.copyWith(categoriesStatus: RequestStatus.loading));
    final result = await _getCategories(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          categoriesStatus: RequestStatus.failure,
          error: failure.message,
        ),
      ),
      (categories) => emit(
        state.copyWith(
          categoriesStatus: RequestStatus.success,
          categories: categories,
        ),
      ),
    );
  }

  void _onCategorySelected(
    QuickOrderCategorySelected event,
    Emitter<QuickOrderState> emit,
  ) {
    if (event.category.id == state.category?.id) return;
    emit(state.copyWith(category: event.category, clearSubCategory: true));
  }

  void _onSubCategorySelected(
    QuickOrderSubCategorySelected event,
    Emitter<QuickOrderState> emit,
  ) {
    emit(state.copyWith(subCategory: event.subCategory));
  }

  void _onDistrictSelected(
    QuickOrderDistrictSelected event,
    Emitter<QuickOrderState> emit,
  ) {
    emit(state.copyWith(districtSlug: event.districtSlug));
  }

  Future<void> _onSubmitted(
    QuickOrderSubmitted event,
    Emitter<QuickOrderState> emit,
  ) async {
    final category = state.category;
    final sub = state.subCategory;
    final district = state.districtSlug;
    if (category == null || sub == null || district == null) return;

    final params = QuickOrderParams(
      phone: PhoneUtils.to998(event.phone),
      categoryId: category.id,
      subCategoryId: sub.id,
      priceRange: sub.price?.toStringAsFixed(2) ?? '',
      region: district,
      notes: event.notes,
    );
    emit(state.copyWith(status: RequestStatus.loading, params: params));
    await _send(params, emit);
  }

  Future<void> _onCodeResent(
    QuickOrderCodeResent event,
    Emitter<QuickOrderState> emit,
  ) async {
    final params = state.params;
    if (params == null) return;
    emit(state.copyWith(status: RequestStatus.loading));
    await _send(params, emit);
  }

  /// Mobil API'da SMS tasdiqlash yo'q: ariza darhol yaratiladi va
  /// muvaffaqiyat ekrani (4.3) ochiladi.
  Future<void> _send(QuickOrderParams params, Emitter<QuickOrderState> emit) async {
    final result = await _sendCode(params);
    result.fold(
      (failure) => emit(
        state.copyWith(status: RequestStatus.failure, error: failure.message),
      ),
      (orderId) => emit(
        state.copyWith(
          status: RequestStatus.success,
          step: QuickOrderStep.success,
          orderId: orderId,
        ),
      ),
    );
  }

  Future<void> _onCodeSubmitted(
    QuickOrderCodeSubmitted event,
    Emitter<QuickOrderState> emit,
  ) async {
    final params = state.params;
    if (params == null || state.isLoading) return;
    emit(state.copyWith(status: RequestStatus.loading));

    final result = await _confirm(
      ConfirmQuickOrderParams(order: params, code: event.code),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(status: RequestStatus.failure, error: failure.message),
      ),
      (_) => emit(
        state.copyWith(
          status: RequestStatus.success,
          step: QuickOrderStep.success,
        ),
      ),
    );
  }

  void _onEditRequested(
    QuickOrderEditRequested event,
    Emitter<QuickOrderState> emit,
  ) {
    emit(state.copyWith(step: QuickOrderStep.form, status: RequestStatus.initial));
  }

  void _onReset(QuickOrderReset event, Emitter<QuickOrderState> emit) {
    emit(
      QuickOrderState(
        categories: state.categories,
        categoriesStatus: state.categoriesStatus,
      ),
    );
  }
}
