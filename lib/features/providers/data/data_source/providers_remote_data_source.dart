import '../../../../src.dart';

abstract interface class ProvidersRemoteDataSource {
  /// [force] — keshsiz (pastga tortib yangilash).
  Future<ProviderProfileModel> getProfile(int providerId, {bool force = false});

  Future<List<ProviderPreviewModel>> search(String keywords);

  /// To'liq portfolio: `GET /public/providers/{id}/portfolio?page&per_page`.
  Future<PortfolioPage> getPortfolio(int providerId, int page);
}

/// Mutaxassislar (mobil API, token shart emas).
///
/// * Profil (2.4, 2.5): `GET /public/providers/{id}` (statistika, reyting
///   taqsimoti, yo'nalishlar, portfolio) + `/services` (barcha sahifalar,
///   ≤ 5) + `/reviews` (1-sahifa).
/// * Qidiruv (1.4b "Xodimlar"): `GET /public/providers?keywords=`.
@LazySingleton(as: ProvidersRemoteDataSource)
class ProvidersRemoteDataSourceImpl implements ProvidersRemoteDataSource {
  final Dio _dio;

  ProvidersRemoteDataSourceImpl(this._dio);

  /// Xizmat tafsiloti va mutaxassis profili bir xil profilni so'raydi:
  /// javob qisqa muddat keshlanadi, bir vaqtdagi so'rovlar birlashtiriladi.
  static const Duration _profileMaxAge = Duration(minutes: 2);
  final Map<int, ({ProviderProfileModel profile, DateTime at})> _profiles = {};
  final Map<int, Future<ProviderProfileModel>> _profilesInFlight = {};

  @override
  Future<ProviderProfileModel> getProfile(int providerId, {bool force = false}) {
    final cached = _profiles[providerId];
    if (!force && cached != null && DateTime.now().difference(cached.at) < _profileMaxAge) {
      return Future.value(cached.profile);
    }
    final running = _profilesInFlight[providerId];
    if (running != null) return running;

    final future = _loadProfile(providerId);
    _profilesInFlight[providerId] = future;
    future.then(
      (profile) => _profiles[providerId] = (profile: profile, at: DateTime.now()),
      onError: (_) {},
    ).whenComplete(() => _profilesInFlight.remove(providerId));
    return future;
  }

  Future<ProviderProfileModel> _loadProfile(int providerId) {
    return dioGuard(() async {
      final results = await Future.wait([
        _dio.get(ApiConst.publicProvider(providerId)),
        _loadServices(providerId),
        _dio.get(ApiConst.publicProviderReviews(providerId)),
      ]);
      final data = _data((results[0] as Response).data);
      final services = results[1] as List<Map<String, dynamic>>;
      final reviewsData = _data((results[2] as Response).data);

      final p = jsonMap(data['provider']);
      final stats = jsonMap(data['statistics']);
      final provider = <String, dynamic>{
        'id': p['id'] ?? providerId,
        'full_name': p['full_name'],
        'avatar': p['avatar'],
        'is_verified': p['is_verified'],
        'address': _placeName(p['district_info'] ?? p['district'], AppLocale.current),
        'description': p['bio'],
        // `is_available: false` / `status: busy` — "Hozir band".
        'status': p['is_available'] == false || p['status'] == 'busy' ? 'busy' : p['status'],
        'experience_years': p['experience_years'],
        'created_at': p['registered_at'],
        'orders_count': stats['orders_count'],
      };

      // Ro'yxat endi to'liq xizmat obyektini beradi (kategoriya, reyting,
      // mavjudlik); usta ma'lumoti profildan qo'shiladi.
      final serviceModels = <ServiceModel>[
        for (final item in services)
          ServiceModel.fromJson({...item, 'provider': provider, 'provider_id': provider['id']}),
      ];
      ProviderServicesIndex.addAll(serviceModels);

      return ProviderProfileModel.fromJson({
        'provider': provider,
        'rating': stats['average_rating'],
        'reviews_count': stats['reviews_count'],
        'rating_breakdown': stats['rating_breakdown'],
        'specialties': [
          for (final (i, name) in jsonList(data['specialties']).indexed)
            if (name is Map)
              Map<String, dynamic>.from(name)
            else
              {'id': -(i + 1), 'title_uz': '$name', 'slug': ''},
        ],
        'services': [for (final s in serviceModels) s.toJson()],
        'reviews': [
          for (final review in jsonList(reviewsData['reviews'])) reviewJson(jsonMap(review)),
        ],
        // `portfolio[]` — `{id, title, description, images[], created_at}`
        // (oxirgi 12 ta).
        'portfolio': [
          for (final (i, item) in jsonList(data['portfolio']).indexed) _portfolioJson(item, i),
        ],
      });
    });
  }

  /// Mutaxassis xizmatlari — barcha sahifalar (eng ko'pi 5).
  Future<List<Map<String, dynamic>>> _loadServices(int providerId) async {
    final items = <Map<String, dynamic>>[];
    for (var page = 1; page <= 5; page++) {
      final response = await _dio.get(
        ApiConst.publicProviderServices(providerId),
        queryParameters: {ApiConst.pPage: page, 'per_page': 50},
      );
      final data = _data(response.data);
      items.addAll([for (final e in jsonList(data['services'])) jsonMap(e)]);
      final pagination = jsonMap(data['pagination']);
      if (jsonInt(pagination['current_page'], page) >= jsonInt(pagination['last_page'], 1)) break;
    }
    return items;
  }

  /// Mobil API sharhi (`{rating, comment, reply, tags, images, user}`) →
  /// [ReviewModel] JSON.
  static Map<String, dynamic> reviewJson(
    Map<String, dynamic> review, {
    int? serviceId,
    String? serviceTitle,
  }) =>
      {
        'id': review['id'],
        'author_name': jsonMap(review['user'])['full_name'] ?? review['author_name'],
        'rating': review['rating'],
        'text': review['comment'] ?? review['text'],
        'created_at': review['created_at'],
        'service_id': serviceId ?? jsonMap(review['service'])['id'],
        'service_title': serviceTitle ?? jsonMap(review['service'])['title'],
        'photos': review['images'] ?? const [],
      };

  @override
  Future<List<ProviderPreviewModel>> search(String keywords) {
    final query = keywords.trim();
    if (query.isEmpty) return Future.value(const []);
    return dioGuard(() async {
      final response = await _dio.get(
        ApiConst.publicProviders,
        queryParameters: {ApiConst.pKeywords: query, 'per_page': 50},
      );
      return [
        for (final item in jsonList(_data(response.data)['providers']))
          _preview(jsonMap(item)),
      ];
    });
  }

  static ProviderPreviewModel _preview(Map<String, dynamic> json) {
    final profession = jsonStringOrNull(json['profession_uz'] ?? json['profession']);
    return ProviderPreviewModel(
      provider: ProviderModel.fromJson({
        'id': json['id'],
        'full_name': json['full_name'],
        'avatar': json['avatar'],
        'is_verified': json['is_verified'],
        'address': _placeName(json['district'], AppLocale.current),
      }),
      rating: jsonDoubleOrNull(json['average_rating']) ?? 0,
      reviewsCount: jsonInt(json['reviews_count']),
      specialty: profession == null || profession.isEmpty
          ? null
          : CategoryModel.fromJson({
              'id': 0,
              'title_uz': profession,
              'title_ru': json['profession_ru'],
              'title_en': json['profession_en'],
              'slug': '',
            }),
      servicesCount: jsonInt(json['services_count']),
    );
  }

  /// Portfolio ishi — rasmlar to'liq URL bilan (eski format: faqat URL).
  static Map<String, dynamic> _portfolioJson(dynamic item, int index) {
    if (item is! Map) {
      return {
        'id': -(index + 1),
        'images': [if (_url(item) case final url?) url],
      };
    }
    final map = jsonMap(item);
    final images = jsonList(map['images']);
    return {
      ...map,
      'images': [
        for (final image in images.isEmpty ? [map['url'] ?? map['image']] : images)
          if (_url(image) case final url?) url,
      ],
    };
  }

  static const int _portfolioPerPage = 12;

  @override
  Future<PortfolioPage> getPortfolio(int providerId, int page) {
    return dioGuard(() async {
      final response = await _dio.get(
        ApiConst.publicProviderPortfolio(providerId),
        queryParameters: {ApiConst.pPage: page, 'per_page': _portfolioPerPage},
      );
      final data = _data(response.data);
      final items = [
        for (final (i, item) in jsonList(data['portfolio'] ?? data['items']).indexed)
          portfolioItemFromJson(_portfolioJson(item, i)),
      ];
      final pagination = jsonMap(data['pagination']);
      return PortfolioPage(
        items: items,
        hasMore: pagination.isEmpty
            ? items.length >= _portfolioPerPage
            : jsonInt(pagination['current_page'], page) < jsonInt(pagination['last_page'], page),
      );
    });
  }

  static String? _url(dynamic value) {
    final raw = value is Map ? jsonStringOrNull(value['url'] ?? value['path']) : jsonStringOrNull(value);
    if (raw == null || raw.trim().isEmpty) return null;
    return ApiConst.imageUrl(raw.trim());
  }

  static String? _placeName(dynamic value, String lang) {
    if (value is String) return value.trim().isEmpty ? null : value;
    final map = jsonMap(value);
    if (map.isEmpty) return null;
    return jsonStringOrNull(map['name_$lang'] ?? map['name_uz'] ?? map['name']);
  }

  Map<String, dynamic> _data(dynamic body) {
    final map = jsonMap(body);
    if (map['success'] == false) {
      throw ServerException(jsonStringOrNull(map['message']) ?? AppErrors.server);
    }
    return jsonMap(map['data']);
  }
}
