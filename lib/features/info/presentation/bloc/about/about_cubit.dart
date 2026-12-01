import '../../../../../src.dart';

/// "Biz haqimizda": statistika (`GET /public/stats`) va server matni
/// (`/public/pages/about`, kiritilmagan bo'lsa — ilovadagi matn).
class AboutState extends Equatable {
  final PublicStats? stats;
  final AppPage? about;

  /// [about] qaysi til uchun so'ralgan.
  final String? aboutLang;

  const AboutState({this.stats, this.about, this.aboutLang});

  @override
  List<Object?> get props => [stats, about, aboutLang];
}

class AboutCubit extends Cubit<AboutState> {
  final Dio _dio;

  AboutCubit(this._dio) : super(AboutState(stats: PublicStats.cached));

  /// Statistika; [force] — keshsiz (pastga tortib yangilash).
  Future<void> loadStats({bool force = false}) async {
    final stats = await PublicStats.load(_dio, force: force);
    if (isClosed || stats == null) return;
    emit(AboutState(stats: stats, about: state.about, aboutLang: state.aboutLang));
  }

  /// Til o'zgarganda server matni qayta olinadi.
  Future<void> loadAbout(String lang) async {
    if (state.aboutLang == lang) return;
    emit(AboutState(stats: state.stats, about: state.about, aboutLang: lang));
    final page = await AppPages.load(_dio, AppPages.about, lang);
    if (isClosed || state.aboutLang != lang) return;
    emit(AboutState(stats: state.stats, about: page, aboutLang: lang));
  }
}
