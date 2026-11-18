import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetCurrentLocationUseCase extends BaseUseCase<GeoPoint, NoParams> {
  final LocationRepository _repository;

  GetCurrentLocationUseCase(this._repository);

  @override
  Future<Either<Failure, GeoPoint>> call(NoParams params) {
    return _repository.getCurrentLocation();
  }
}

@lazySingleton
class ReverseGeocodeUseCase extends BaseUseCase<String, GeoPoint> {
  final LocationRepository _repository;

  ReverseGeocodeUseCase(this._repository);

  @override
  Future<Either<Failure, String>> call(GeoPoint params) {
    return _repository.reverseGeocode(params);
  }
}

class SearchAddressParams extends Equatable {
  final String query;

  /// Xarita markazi — yaqinroq natijalar oldinda chiqadi.
  final GeoPoint? near;

  const SearchAddressParams(this.query, {this.near});

  @override
  List<Object?> get props => [query, near];
}

@lazySingleton
class SearchAddressUseCase extends BaseUseCase<List<AddressSuggestion>, SearchAddressParams> {
  final LocationRepository _repository;

  SearchAddressUseCase(this._repository);

  @override
  Future<Either<Failure, List<AddressSuggestion>>> call(SearchAddressParams params) {
    return _repository.searchAddress(params.query, near: params.near);
  }

  /// Taklifda nuqta bo'lmasa — matn bo'yicha aniqlash.
  Future<Either<Failure, GeoPoint?>> resolvePoint(String searchText) =>
      _repository.resolvePoint(searchText);
}
