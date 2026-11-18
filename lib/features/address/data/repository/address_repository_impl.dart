import '../../../../src2.dart';
import '../../../../src.dart';

/// Manzillar.
///
/// * Ro'yxat qurilmada saqlanadi (mobil API'da manzillar ro'yxati yo'q).
/// * Kirgan foydalanuvchida **asosiy manzil** profil bilan sinxronlanadi:
///   - o'qishda `GET /user/profile` ([ProfileCache]) → `my_address` ro'yxatga asosiy manzil
///     sifatida olinadi;
///   - asosiy manzil o'zgarsa (yangi, tahrir, "Asosiy qilish", o'chirish)
///     avval `PUT /user/profile {address, lat, lng, place_address}`, so'ng
///     lokal saqlanadi — server xato bersa hech narsa o'zgarmaydi.
@LazySingleton(as: AddressRepository)
class AddressRepositoryImpl implements AddressRepository {
  final AddressLocalDataSource _local;
  final Dio _dio;
  final AuthTokenStore _tokens;

  AddressRepositoryImpl(this._local, this._dio, this._tokens);

  static const String _serverId = 'server-default';

  @override
  Future<Either<Failure, List<AddressEntity>>> getAddresses() {
    return safeCall(() async {
      final items = _local.getAddresses();
      if (!await _tokens.hasToken()) return items;
      try {
        final merged = await _mergeServerAddress(items);
        if (!identical(merged, items)) await _local.saveAddresses(merged);
        return merged;
      } on AppException {
        // Server javob bermasa — lokal ro'yxat.
        return items;
      } on DioException {
        return items;
      }
    });
  }

  @override
  Future<Either<Failure, List<AddressEntity>>> saveAddress(AddressEntity address) {
    return safeCall(() async {
      final items = _local.getAddresses();
      final model = AddressModel.fromEntity(address);
      final index = items.indexWhere((e) => e.id == model.id);
      if (index >= 0) {
        items[index] = model;
      } else {
        items.add(model);
      }
      final result = _normalizeDefault(items, preferId: model.isDefault ? model.id : null);
      await _syncDefault(before: _local.getAddresses(), after: result);
      await _local.saveAddresses(result);
      return result;
    });
  }

  @override
  Future<Either<Failure, List<AddressEntity>>> deleteAddress(String id) {
    return safeCall(() async {
      final items = _local.getAddresses()..removeWhere((e) => e.id == id);
      final result = _normalizeDefault(items);
      await _syncDefault(before: _local.getAddresses(), after: result);
      await _local.saveAddresses(result);
      return result;
    });
  }

  @override
  Future<Either<Failure, List<AddressEntity>>> setDefault(String id) {
    return safeCall(() async {
      final result = _normalizeDefault(_local.getAddresses(), preferId: id);
      await _syncDefault(before: _local.getAddresses(), after: result);
      await _local.saveAddresses(result);
      return result;
    });
  }

  /// Har doim aynan bitta asosiy manzil bo'lishini ta'minlaydi.
  List<AddressModel> _normalizeDefault(List<AddressModel> items, {String? preferId}) {
    if (items.isEmpty) return items;
    final defaultId = preferId ??
        items.firstWhere((e) => e.isDefault, orElse: () => items.first).id;
    return items
        .map((e) => AddressModel.fromEntity(e.copyWith(isDefault: e.id == defaultId)))
        .toList();
  }

  // ==================== SERVER (profil `my_address`) ====================

  static AddressModel? _defaultOf(List<AddressModel> items) {
    for (final e in items) {
      if (e.isDefault) return e;
    }
    return null;
  }

  /// Asosiy manzil o'zgargan bo'lsa — serverga.
  Future<void> _syncDefault({
    required List<AddressModel> before,
    required List<AddressModel> after,
  }) async {
    if (!await _tokens.hasToken()) return;
    final next = _defaultOf(after);
    // Server manzilni tozalashga ruxsat bermaydi — oxirgi manzil o'chsa qoladi.
    if (next == null) return;
    final prev = _defaultOf(before);
    final changed = prev == null ||
        prev.id != next.id ||
        prev.address != next.address ||
        prev.point != next.point;
    if (!changed) return;

    await dioGuard(() async {
      final response = await _dio.put(
        ApiConst.userProfile,
        data: {
          'address': next.address,
          'place_address': next.address,
          'lat': next.point.latitude,
          'lng': next.point.longitude,
        },
      );
      final map = jsonMap(response.data);
      if (map['success'] == false) {
        throw ServerException(jsonStringOrNull(map['message']) ?? AppErrors.server);
      }
      // Profil o'zgardi — keyingi o'qishda serverdan yangisi olinadi.
      ProfileCache.invalidate();
    });
  }

  /// Serverdagi manzil ro'yxatda bo'lmasa — asosiy manzil sifatida qo'shiladi.
  Future<List<AddressModel>> _mergeServerAddress(List<AddressModel> items) async {
    // Splash allaqachon so'ragan profil keshdan olinadi (takroriy so'rov yo'q).
    final user = await ProfileCache.user(_dio);
    final my = jsonMap(user['my_address']);
    if (!jsonBool(my['has_address'])) return items;

    final text = jsonString(my['place_address'] ?? my['full_address'] ?? my['address']).trim();
    if (text.isEmpty) return items;
    final same = items.where((e) => e.address.trim() == text);
    if (same.isNotEmpty) {
      return same.first.isDefault ? items : _normalizeDefault(items, preferId: same.first.id);
    }

    final lat = jsonDoubleOrNull(my['lat']);
    final lng = jsonDoubleOrNull(my['lng']);
    final server = AddressModel(
      id: _serverId,
      title: AppStrings(AppLocale.current).addressHome,
      address: text,
      // Koordinata bo'lmasa — Toshkent markazi (xaritada keyin aniqlanadi).
      point: GeoPoint(lat ?? 41.3111, lng ?? 69.2797),
      isDefault: true,
    );
    return _normalizeDefault(
      [server, ...items.where((e) => e.id != _serverId)],
      preferId: _serverId,
    );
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
