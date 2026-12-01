import '../../../../../src.dart';

/// Statik sahifa holati: yuklanmoqda ([page] `null`), tayyor yoki matn yo'q
/// ([missing] — sahifa yopilib, sayt brauzerda ochiladi).
class StaticPageState extends Equatable {
  final AppPage? page;
  final bool missing;

  const StaticPageState({this.page, this.missing = false});

  @override
  List<Object?> get props => [page, missing];
}

/// `GET /public/pages/{slug}` — server matnidagi statik sahifa.
class StaticPageCubit extends Cubit<StaticPageState> {
  final Dio _dio;
  final String slug;

  StaticPageCubit(this._dio, this.slug) : super(const StaticPageState());

  Future<void> load(String lang) async {
    final page = await AppPages.load(_dio, slug, lang);
    if (isClosed) return;
    emit(page == null ? const StaticPageState(missing: true) : StaticPageState(page: page));
  }
}
