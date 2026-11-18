import '../../../../../src.dart';

part 'categories_event.dart';
part 'categories_state.dart';

@injectable
class CategoriesBloc extends Bloc<CategoriesEvent, CategoriesState> {
  final GetCategoriesUseCase _getCategories;

  CategoriesBloc(this._getCategories) : super(const CategoriesState()) {
    on<CategoriesRequested>(_onLoad);
    on<CategoriesRefreshed>(_onLoad);
  }

  Future<void> _onLoad(
    CategoriesEvent event,
    Emitter<CategoriesState> emit,
  ) async {
    // Yangilashda eski ro'yxatni ko'rsatib turamiz.
    if (state.categories.isEmpty) {
      emit(state.copyWith(status: CategoriesStatus.loading));
    }

    final result = await _getCategories(const NoParams());

    result.fold(
      (failure) => emit(
        state.copyWith(status: CategoriesStatus.failure, error: failure.message),
      ),
      (categories) => emit(
        state.copyWith(status: CategoriesStatus.success, categories: categories),
      ),
    );
  }
}
