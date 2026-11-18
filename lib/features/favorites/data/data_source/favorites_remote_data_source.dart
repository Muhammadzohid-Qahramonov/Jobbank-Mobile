import '../../../../src.dart';

abstract interface class FavoritesRemoteDataSource {
  /// Serverdagi sevimli xizmatlar.
  Future<List<ServiceModel>> getFavorites();

  /// Qo'shadi yoki olib tashlaydi; yangi holatni (`is_favorite`) qaytaradi.
  Future<bool> toggle(int serviceId);
}

/// Sevimlilar — mobil API (`/api/mobile/v1/user/favorites`, Bearer token).
/// Server sevimlilar ID larini 30 kunlik keshda saqlaydi.
@LazySingleton(as: FavoritesRemoteDataSource)
class FavoritesRemoteDataSourceImpl implements FavoritesRemoteDataSource {
  final Dio _dio;

  FavoritesRemoteDataSourceImpl(this._dio);

  static const int _perPage = 50;
  static const int _maxPages = 10;

  @override
  Future<List<ServiceModel>> getFavorites() {
    return dioGuard(() async {
      final items = <ServiceModel>[];
      for (var page = 1; page <= _maxPages; page++) {
        final response = await _dio.get(
          ApiConst.userFavorites,
          queryParameters: {'per_page': _perPage, 'page': page},
        );
        final data = _data(response.data);
        for (final item in jsonList(data['favorites'])) {
          items.add(ServiceModel.fromJson(jsonMap(item)));
        }
        final pagination = jsonMap(data['pagination']);
        if (jsonInt(pagination['current_page'], page) >= jsonInt(pagination['last_page'], 1)) {
          break;
        }
      }
      return items;
    });
  }

  @override
  Future<bool> toggle(int serviceId) {
    return dioGuard(() async {
      final response = await _dio.post(
        ApiConst.userFavoritesToggle,
        data: {'service_id': serviceId},
      );
      return jsonBool(_data(response.data)['is_favorite']);
    });
  }

  Map<String, dynamic> _data(dynamic body) {
    final map = jsonMap(body);
    if (map['success'] == false) {
      throw ServerException(jsonStringOrNull(map['message']) ?? AppErrors.server);
    }
    return jsonMap(map['data']);
  }
}
