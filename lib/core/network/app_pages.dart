import '../../src.dart';

/// Statik sahifa matni — `GET /public/pages/{slug}` (`privacy`, `about`,
/// `provider-terms`). Til `Accept-Language` orqali (interceptor qo'shadi).
///
/// Matn kiritilmagan sahifaga server 404 qaytaradi — bunda `null` va ilova
/// o'zidagi matnni (yoki saytdagi sahifani) ko'rsatadi.
class AppPage {
  final String title;
  final String updatedAt;
  final List<AppPageSection> sections;

  const AppPage({required this.title, required this.updatedAt, required this.sections});

  bool get isEmpty => sections.every((e) => e.title.isEmpty && e.body.isEmpty);
}

class AppPageSection {
  final String title;
  final String body;

  const AppPageSection({required this.title, required this.body});
}

abstract final class AppPages {
  static const String privacy = 'privacy';
  static const String about = 'about';

  /// Kesh: `slug:til` → sahifa (sessiya davomida).
  static final Map<String, AppPage> _cache = {};

  static Future<AppPage?> load(Dio dio, String slug, String lang) async {
    final key = '$slug:$lang';
    final cached = _cache[key];
    if (cached != null) return cached;
    try {
      final response = await dio.get(ApiConst.publicPage(slug));
      final map = jsonMap(response.data);
      if (map['success'] == false) return null;
      final data = jsonMap(map['data']);
      final page = AppPage(
        title: jsonString(data['title']),
        updatedAt: jsonString(data['updated_at']),
        sections: [
          for (final item in jsonList(data['sections']))
            AppPageSection(
              title: jsonString(jsonMap(item)['title']).trim(),
              body: jsonString(jsonMap(item)['body']).trim(),
            ),
        ],
      );
      if (page.isEmpty) return null;
      return _cache[key] = page;
    } catch (_) {
      // 404 (matn kiritilmagan) yoki tarmoq xatosi.
      return null;
    }
  }
}
