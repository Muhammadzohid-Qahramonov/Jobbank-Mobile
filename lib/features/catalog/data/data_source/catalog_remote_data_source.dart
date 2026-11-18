import '../../../../src.dart';

abstract interface class CatalogRemoteDataSource {
  Future<List<CategoryModel>> getCategories();

  Future<ServicesResultModel> getServices({
    int? categoryId,
    String? keywords,
    int page,
    ServiceFilter filter,
  });

  Future<List<BannerModel>> getBanners();

  Future<List<ServiceModel>> getTopServices({
    int? categoryId,
    int? subCategoryId,
    int limit,
  });
}

/// Katalog — mobil API ochiq endpointlari (`/api/mobile/v1/public/*`,
/// token shart emas).
///
/// * Kategoriyalar: `GET /public/categories` (subkategoriyalar `children` da).
/// * Xizmatlar: `GET /public/services` — `keywords`, `category_id` (vergul
///   bilan), `sub_category_id`, `min_price`, `max_price`, `page`, `per_page`.
///   Reyting bo'yicha filtr API'da yo'q — sahifa ichida qo'llanadi.
/// * Bannerlar: `GET /public/stories` (bo'sh bo'lsa — ilovaning o'z
///   bannerlari).
@LazySingleton(as: CatalogRemoteDataSource)
class CatalogRemoteDataSourceImpl implements CatalogRemoteDataSource {
  final Dio _dio;

  CatalogRemoteDataSourceImpl(this._dio);

  static const int _perPage = 20;

  @override
  Future<List<CategoryModel>> getCategories() {
    return dioGuard(() async {
      final response = await _dio.get(ApiConst.publicCategories);
      return [
        for (final item in jsonList(_body(response.data)))
          CategoryModel.fromJson(jsonMap(item)),
      ];
    });
  }

  @override
  Future<ServicesResultModel> getServices({
    int? categoryId,
    String? keywords,
    int page = 1,
    ServiceFilter filter = ServiceFilter.empty,
  }) {
    final categoryIds = filter.categoryIds.isNotEmpty
        ? filter.categoryIds
        : {if (categoryId != null) categoryId};
    final query = [keywords, filter.query]
        .whereType<String>()
        .map((q) => q.trim())
        .where((q) => q.isNotEmpty)
        .join(' ');
    return dioGuard(() async {
      final response = await _dio.get(
        ApiConst.publicServices,
        queryParameters: {
          if (query.isNotEmpty) ApiConst.pKeywords: query,
          if (categoryIds.isNotEmpty) ApiConst.pCategoryId: categoryIds.join(','),
          if (filter.subCategoryId != null) 'sub_category_id': filter.subCategoryId,
          if (filter.minPrice != null) 'min_price': filter.minPrice,
          if (filter.maxPrice != null) 'max_price': filter.maxPrice,
          ApiConst.pPage: page,
          'per_page': _perPage,
        },
      );
      final result = ServicesResultModel.fromJson(jsonMap(_body(response.data)));
      final models = result.services.whereType<ServiceModel>();
      ProviderServicesIndex.addAll(models);

      final minRating = filter.minRating;
      if (minRating == null) return result;
      return ServicesResultModel(
        services: [for (final s in result.services) if ((s.rating ?? 0) >= minRating) s],
        totalCount: result.totalCount,
        hasMore: result.hasMore,
      );
    });
  }

  @override
  Future<List<BannerModel>> getBanners() async {
    try {
      final stories = await dioGuard(() async {
        final response = await _dio.get(ApiConst.publicStories);
        return [
          for (final item in jsonList(_body(response.data))) _story(jsonMap(item)),
        ];
      });
      if (stories.isNotEmpty) return stories;
    } on AppException {
      // Bannerlar ixtiyoriy — xatoda ilovaning o'z bannerlari ko'rsatiladi.
    }
    return CatalogStaticData.banners();
  }

  @override
  Future<List<ServiceModel>> getTopServices({
    int? categoryId,
    int? subCategoryId,
    int limit = 5,
  }) {
    // API'da tartiblash yo'q: server TOP xizmatlarni birinchi qaytaradi.
    return dioGuard(() async {
      final response = await _dio.get(
        ApiConst.publicServices,
        queryParameters: {
          if (categoryId != null) ApiConst.pCategoryId: categoryId,
          if (subCategoryId != null) 'sub_category_id': subCategoryId,
          'per_page': limit,
        },
      );
      final result = ServicesResultModel.fromJson(jsonMap(_body(response.data)));
      final models = result.services.whereType<ServiceModel>().toList();
      ProviderServicesIndex.addAll(models);
      return models.take(limit).toList();
    });
  }

  /// `{success, data}` — `data` ni qaytaradi.
  dynamic _body(dynamic body) {
    final map = jsonMap(body);
    if (map['success'] == false) {
      throw ServerException(jsonStringOrNull(map['message']) ?? AppErrors.server);
    }
    return map['data'];
  }

  /// `GET /public/stories` elementi → banner.
  BannerModel _story(Map<String, dynamic> json) {
    final title = jsonString(json['title']);
    final link = jsonStringOrNull(json['link_url']);
    final color = jsonStringOrNull(json['bg_color']);
    return BannerModel.fromJson({
      'id': json['id'],
      'title_uz': title,
      'title_ru': title,
      'title_en': title,
      'subtitle_uz': json['button_text'],
      'subtitle_ru': json['button_text'],
      'subtitle_en': json['button_text'],
      'image': json['image_url'],
      if (color != null) 'colors': [color],
      'action': link == null || link.isEmpty ? 'none' : 'url',
      'action_value': link,
    });
  }
}

/// Mutaxassis → uning ilovada ko'rilgan xizmatlari.
///
/// Mobil API'da mutaxassis profili uchun alohida endpoint yo'q: profil
/// (statistika, sharhlar) uning xizmatlaridan biri orqali
/// `GET /public/services/{id}` dan olinadi. Bu indeks katalog va
/// buyurtmalardan to'ldiriladi.
abstract final class ProviderServicesIndex {
  static final Map<int, Map<int, ServiceModel>> _services = {};
  static final Map<int, Set<int>> _refs = {};

  static void addAll(Iterable<ServiceModel> services) {
    for (final service in services) {
      final providerId = service.provider?.id ?? service.providerId;
      if (providerId == null || providerId == 0) continue;
      (_services[providerId] ??= {})[service.id] = service;
    }
  }

  /// Faqat ID lar ma'lum bo'lganda (masalan, buyurtmadan).
  static void addRef(int providerId, int serviceId) {
    if (providerId == 0 || serviceId == 0) return;
    (_refs[providerId] ??= {}).add(serviceId);
  }

  static List<ServiceModel> servicesOf(int providerId) =>
      List.of(_services[providerId]?.values ?? const <ServiceModel>[]);

  static int? anyServiceIdOf(int providerId) {
    final known = _services[providerId];
    if (known != null && known.isNotEmpty) return known.keys.first;
    final refs = _refs[providerId];
    return refs == null || refs.isEmpty ? null : refs.first;
  }
}
