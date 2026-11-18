import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: AddressRepository)
class AddressRepositoryImpl implements AddressRepository {
  final AddressLocalDataSource _local;

  AddressRepositoryImpl(this._local);

  @override
  Future<Either<Failure, List<AddressEntity>>> getAddresses() {
    return safeCall(() async => _local.getAddresses());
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
      await _local.saveAddresses(result);
      return result;
    });
  }

  @override
  Future<Either<Failure, List<AddressEntity>>> deleteAddress(String id) {
    return safeCall(() async {
      final items = _local.getAddresses()..removeWhere((e) => e.id == id);
      final result = _normalizeDefault(items);
      await _local.saveAddresses(result);
      return result;
    });
  }

  @override
  Future<Either<Failure, List<AddressEntity>>> setDefault(String id) {
    return safeCall(() async {
      final result = _normalizeDefault(_local.getAddresses(), preferId: id);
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
