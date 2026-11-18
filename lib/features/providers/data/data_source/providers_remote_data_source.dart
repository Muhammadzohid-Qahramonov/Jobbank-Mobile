import '../../../../src.dart';

abstract interface class ProvidersRemoteDataSource {
  Future<ProviderProfileModel> getProfile(int providerId);

  Future<List<ProviderPreviewModel>> search(String keywords);
}

/// Mutaxassislar — mobil API'da alohida endpoint yo'q.
///
/// * Profil (2.4, 2.5): mutaxassisning ilovada ko'rilgan xizmatlaridan biri
///   ([ProviderServicesIndex]) orqali `GET /public/services/{id}` —
///   mutaxassis, statistika (reyting taqsimoti) va sharhlar.
/// * Qidiruv (1.4b "Xodimlar"): `GET /public/services?keywords=` natijasidagi
///   mutaxassislar.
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
  Future<ProviderProfileModel> getProfile(int providerId) {
    final cached = _profiles[providerId];
    if (cached != null && DateTime.now().difference(cached.at) < _profileMaxAge) {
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
    final serviceId = ProviderServicesIndex.anyServiceIdOf(providerId);
    if (serviceId == null) {
      return Future.error(ServerException(AppErrors.providerNotFound, statusCode: 404));
    }
    return dioGuard(() async {
      final response = await _dio.get(ApiConst.publicService(serviceId));
      final data = _data(response.data);
      final service = ServiceModel.fromJson(data);
      ProviderServicesIndex.addAll([service]);

      final provider = jsonMap(data['provider']);
      final stats = jsonMap(provider['statistics']);
      final breakdown = jsonMap(stats['rating_breakdown']);
      final services = ProviderServicesIndex.servicesOf(providerId);
      final lang = AppLocale.current;

      return ProviderProfileModel.fromJson({
        'provider': {
          ...provider,
          'orders_count': stats['orders_count'],
          'address': _placeName(provider['district'], lang) ?? _placeName(provider['region'], lang),
        },
        'rating': stats['average_rating'] ?? data['average_rating'],
        'reviews_count': stats['reviews_count'] ?? data['reviews_count'],
        'rating_breakdown': breakdown,
        'specialties': [
          for (final category in {
            for (final s in services)
              if (s.category != null) s.category!.id: s.category!,
          }.values)
            {
              'id': category.id,
              'title_uz': category.titleUz,
              'title_ru': category.titleRu,
              'title_en': category.titleEn,
              'slug': category.slug,
            },
        ],
        'services': [for (final s in services) s.toJson()],
        'reviews': [
          for (final review in jsonList(data['reviews']))
            {
              'id': jsonMap(review)['id'],
              'author_name': jsonMap(jsonMap(review)['user'])['full_name'],
              'rating': jsonMap(review)['rating'],
              'text': jsonMap(review)['comment'],
              'created_at': jsonMap(review)['created_at'],
              'service_id': service.id,
              'service_title': service.titleOf(lang),
            },
        ],
      });
    });
  }

  @override
  Future<List<ProviderPreviewModel>> search(String keywords) {
    final query = keywords.trim();
    if (query.isEmpty) return Future.value(const []);
    return dioGuard(() async {
      final response = await _dio.get(
        ApiConst.publicServices,
        queryParameters: {ApiConst.pKeywords: query, 'per_page': 50},
      );
      final services = [
        for (final item in jsonList(_data(response.data)['services']))
          ServiceModel.fromJson(jsonMap(item)),
      ];
      ProviderServicesIndex.addAll(services);

      final byProvider = <int, List<ServiceModel>>{};
      for (final s in services) {
        final id = s.provider?.id;
        if (id != null && id != 0) (byProvider[id] ??= []).add(s);
      }
      return [
        for (final entry in byProvider.entries)
          ProviderPreviewModel(
            provider: entry.value.first.provider!,
            rating: _average([for (final s in entry.value) if ((s.rating ?? 0) > 0) s.rating!]),
            specialty: entry.value.first.category,
            servicesCount: entry.value.length,
          ),
      ];
    });
  }

  static double _average(List<double> values) =>
      values.isEmpty ? 0 : values.reduce((a, b) => a + b) / values.length;

  static String? _placeName(dynamic value, String lang) {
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
