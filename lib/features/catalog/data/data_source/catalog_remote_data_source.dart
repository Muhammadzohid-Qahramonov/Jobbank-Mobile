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

  /// Xizmat tafsiloti: galereya, mavjudlik, usta statistikasi.
  Future<ServiceModel> getService(int id);

  /// Xizmat sharhlari (sahifalab).
  Future<List<ReviewModel>> getServiceReviews(int serviceId, {int page});

  /// Ommabop qidiruvlar (chiplar).
  Future<List<String>> getPopularSearches();

  /// "Usta bo'shasa xabar bering" obunasi (🔒).
  Future<void> notifyWhenAvailable(int serviceId);
}

/// Katalog — mobil API ochiq endpointlari (`/api/mobile/v1/public/*`,
/// token shart emas).
///
/// * Kategoriyalar: `GET /public/categories` (subkategoriyalar `children` da).
/// * Xizmatlar: `GET /public/services` — `keywords`, `category_id` (vergul
///   bilan), `sub_category_id`, `min_price`, `max_price`, `min_rating`,
///   `sort`, `page`, `per_page`.
/// * Tafsilot: `GET /public/services/{id}`, sharhlar — `/reviews`.
/// * Ommabop qidiruvlar: `GET /public/search/popular`.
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
          // Reyting va tartib serverda (`total` ham to'g'ri chiqadi).
          if (filter.minRating != null) 'min_rating': filter.minRating,
          if (filter.sort != null) 'sort': filter.sort,
          ApiConst.pPage: page,
          'per_page': _perPage,
        },
      );
      final result = ServicesResultModel.fromJson(jsonMap(_body(response.data)));
      ProviderServicesIndex.addAll(result.services.whereType<ServiceModel>());
      return result;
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
    return FallbackBanners.banners();
  }

  @override
  Future<List<ServiceModel>> getTopServices({
    int? categoryId,
    int? subCategoryId,
    int limit = 5,
  }) {
    return dioGuard(() async {
      final response = await _dio.get(
        ApiConst.publicServices,
        queryParameters: {
          if (categoryId != null) ApiConst.pCategoryId: categoryId,
          if (subCategoryId != null) 'sub_category_id': subCategoryId,
          // Bajarilgan buyurtmalar soni bo'yicha.
          'sort': 'popular',
          'per_page': limit,
        },
      );
      final result = ServicesResultModel.fromJson(jsonMap(_body(response.data)));
      final models = result.services.whereType<ServiceModel>().toList();
      ProviderServicesIndex.addAll(models);
      return models.take(limit).toList();
    });
  }

  @override
  Future<ServiceModel> getService(int id) {
    return dioGuard(() async {
      final response = await _dio.get(ApiConst.publicService(id));
      final model = ServiceModel.fromJson(jsonMap(_body(response.data)));
      ProviderServicesIndex.addAll([model]);
      return model;
    });
  }

  @override
  Future<List<ReviewModel>> getServiceReviews(int serviceId, {int page = 1}) {
    return dioGuard(() async {
      final response = await _dio.get(
        ApiConst.publicServiceReviews(serviceId),
        queryParameters: {ApiConst.pPage: page},
      );
      return [
        for (final item in jsonList(jsonMap(_body(response.data))['reviews']))
          ReviewModel.fromJson(
            ProvidersRemoteDataSourceImpl.reviewJson(jsonMap(item), serviceId: serviceId),
          ),
      ];
    });
  }

  /// Sessiya davomida bir marta.
  List<String>? _popular;

  @override
  Future<List<String>> getPopularSearches() async {
    final cached = _popular;
    if (cached != null) return cached;
    return dioGuard(() async {
      final response = await _dio.get(ApiConst.popularSearches);
      return _popular = [
        for (final e in jsonList(_body(response.data)))
          if ('$e'.trim().isNotEmpty) '$e'.trim(),
      ];
    });
  }

  @override
  Future<void> notifyWhenAvailable(int serviceId) {
    return dioGuard(() async {
      final response = await _dio.post(ApiConst.serviceNotify(serviceId));
      _body(response.data);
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
