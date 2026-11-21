import '../../../../src2.dart';
import '../../../../src.dart';

/// Manzillar.
///
/// * **Kirgan foydalanuvchi** — serverda (`/user/addresses`): ro'yxat,
///   qo'shish, tahrirlash, o'chirish, asosiy qilish. Ro'yxat qurilmada ham
///   saqlanadi (internet bo'lmasa ko'rsatiladi). Server ID lari `srv-` bilan.
///   Serverdagi ro'yxat bo'sh, qurilmada esa manzillar bo'lsa (avval
///   mehmon sifatida qo'shilgan) — ular bir marta serverga yuklanadi.
/// * **Mehmon** — faqat qurilmada.
@LazySingleton(as: AddressRepository)
class AddressRepositoryImpl implements AddressRepository {
  final AddressLocalDataSource _local;
  final Dio _dio;
  final AuthTokenStore _tokens;

  AddressRepositoryImpl(this._local, this._dio, this._tokens);

  static const String _prefix = 'srv-';

  static int? _serverId(String id) =>
      id.startsWith(_prefix) ? int.tryParse(id.substring(_prefix.length)) : null;

  static AddressModel _fromServer(Map<String, dynamic> json) =>
      AddressModel.fromJson({...json, 'id': '$_prefix${jsonInt(json['id'])}'});

  static Map<String, dynamic> _body(AddressEntity a) => {
        'title': a.title,
        'address': a.address,
        'lat': a.point.latitude,
        'lng': a.point.longitude,
        if ((a.apartment ?? '').isNotEmpty) 'apartment': a.apartment,
        if ((a.entrance ?? '').isNotEmpty) 'entrance': a.entrance,
        if ((a.floor ?? '').isNotEmpty) 'floor': a.floor,
        if ((a.comment ?? '').isNotEmpty) 'comment': a.comment,
        'is_default': a.isDefault,
      };

  dynamic _data(dynamic body) {
    final map = jsonMap(body);
    if (map['success'] == false) {
      throw ServerException(jsonStringOrNull(map['message']) ?? AppErrors.server);
    }
    return map['data'];
  }

  Future<List<AddressModel>> _fetch() async {
    final response = await _dio.get(ApiConst.userAddresses);
    return [for (final e in jsonList(_data(response.data))) _fromServer(jsonMap(e))];
  }

  Future<AddressModel> _create(AddressEntity a) async {
    final response = await _dio.post(ApiConst.userAddresses, data: _body(a));
    return _fromServer(jsonMap(_data(response.data)));
  }

  @override
  Future<Either<Failure, List<AddressEntity>>> getAddresses() {
    return safeCall(() async {
      final cached = _local.getAddresses();
      if (!await _tokens.hasToken()) return cached;
      try {
        var items = await dioGuard(_fetch);
        // Mehmon paytida qo'shilgan manzillar — bir marta serverga.
        final pending = cached.where((e) => _serverId(e.id) == null).toList();
        if (items.isEmpty && pending.isNotEmpty) {
          for (final a in pending) {
            await dioGuard(() => _create(a));
          }
          items = await dioGuard(_fetch);
        }
        await _local.saveAddresses(items);
        return items;
      } on AppException {
        // Internet bo'lmasa — oxirgi saqlangan ro'yxat.
        return cached;
      }
    });
  }

  @override
  Future<Either<Failure, List<AddressEntity>>> saveAddress(AddressEntity address) {
    return safeCall(() async {
      if (!await _tokens.hasToken()) return _saveLocal(address);
      final id = _serverId(address.id);
      final saved = await dioGuard(() async {
        if (id == null) return _create(address);
        final response = await _dio.put(ApiConst.userAddress(id), data: _body(address));
        return _fromServer(jsonMap(_data(response.data)));
      });
      final items = _local.getAddresses().where((e) => e.id != saved.id).toList();
      final result = saved.isDefault
          ? [saved, ...items.map((e) => AddressModel.fromEntity(e.copyWith(isDefault: false)))]
          : [...items, saved];
      await _local.saveAddresses(_normalizeDefault(result));
      return _local.getAddresses();
    });
  }

  @override
  Future<Either<Failure, List<AddressEntity>>> deleteAddress(String id) {
    return safeCall(() async {
      final serverId = _serverId(id);
      if (serverId != null && await _tokens.hasToken()) {
        await dioGuard(() async {
          final response = await _dio.delete(ApiConst.userAddress(serverId));
          _data(response.data);
        });
      }
      final items = _local.getAddresses()..removeWhere((e) => e.id == id);
      // Server ham asosiy o'chsa eng yangisini asosiy qiladi.
      final result = _normalizeDefault(items, preferNewest: true);
      await _local.saveAddresses(result);
      return result;
    });
  }

  @override
  Future<Either<Failure, List<AddressEntity>>> setDefault(String id) {
    return safeCall(() async {
      final serverId = _serverId(id);
      if (serverId != null && await _tokens.hasToken()) {
        await dioGuard(() async {
          final response = await _dio.post(ApiConst.userAddressDefault(serverId));
          _data(response.data);
        });
      }
      final result = _normalizeDefault(_local.getAddresses(), preferId: id);
      await _local.saveAddresses(result);
      return result;
    });
  }

  Future<List<AddressModel>> _saveLocal(AddressEntity address) async {
    final items = _local.getAddresses();
    final model = AddressModel.fromEntity(address);
    final index = items.indexWhere((e) => e.id == model.id);
    if (index >= 0) {
      items[index] = model;
    } else {
      items.add(model);
    }
    final result = _normalizeDefault(items, preferId: model.isDefault ? model.id : null);
    await _local.saveAddresses(result);
    return result;
  }

  /// Har doim aynan bitta asosiy manzil (asosiysi birinchi).
  List<AddressModel> _normalizeDefault(
    List<AddressModel> items, {
    String? preferId,
    bool preferNewest = false,
  }) {
    if (items.isEmpty) return items;
    final current = items.where((e) => e.isDefault);
    final defaultId = preferId ??
        (current.isNotEmpty
            ? current.first.id
            : (preferNewest ? items.last.id : items.first.id));
    final result = items
        .map((e) => AddressModel.fromEntity(e.copyWith(isDefault: e.id == defaultId)))
        .toList();
    result.sort((a, b) => (b.isDefault ? 1 : 0) - (a.isDefault ? 1 : 0));
    return result;
  }
}

@LazySingleton(as: LocationRepository)
class LocationRepositoryImpl implements LocationRepository {
  final LocationDataSource _source;

  LocationRepositoryImpl(this._source);

  @override
  Future<Either<Failure, GeoPoint>> getCurrentLocation() {
    return safeCall(() => _source.getCurrentLocation());
  }

  @override
  Future<Either<Failure, String>> reverseGeocode(GeoPoint point) {
    return safeCall(() async => await _source.reverseGeocode(point) ?? '');
  }

  @override
  Future<Either<Failure, List<AddressSuggestion>>> searchAddress(String query, {GeoPoint? near}) {
    return safeCall(() => _source.searchAddress(query, near: near));
  }

  @override
  Future<Either<Failure, GeoPoint?>> resolvePoint(String searchText) {
    return safeCall(() => _source.resolvePoint(searchText));
  }
}
