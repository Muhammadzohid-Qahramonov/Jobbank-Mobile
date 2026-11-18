import '../../../../src2.dart';
import '../../../../src.dart';

/// Saqlangan manzillar (CRUD). Barcha amallar yangi ro'yxatni qaytaradi.
abstract interface class AddressRepository {
  Future<Either<Failure, List<AddressEntity>>> getAddresses();

  /// `id` mavjud bo'lsa yangilaydi, aks holda qo'shadi.
  Future<Either<Failure, List<AddressEntity>>> saveAddress(AddressEntity address);

  Future<Either<Failure, List<AddressEntity>>> deleteAddress(String id);

  Future<Either<Failure, List<AddressEntity>>> setDefault(String id);
}

/// Joriy joylashuv va koordinatadan manzil aniqlash.
abstract interface class LocationRepository {
  Future<Either<Failure, GeoPoint>> getCurrentLocation();

  Future<Either<Failure, String>> reverseGeocode(GeoPoint point);

  Future<Either<Failure, List<AddressSuggestion>>> searchAddress(String query, {GeoPoint? near});

  Future<Either<Failure, GeoPoint?>> resolvePoint(String searchText);
}
