import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetAddressesUseCase extends BaseUseCase<List<AddressEntity>, NoParams> {
  final AddressRepository _repository;

  GetAddressesUseCase(this._repository);

  @override
  Future<Either<Failure, List<AddressEntity>>> call(NoParams params) {
    return _repository.getAddresses();
  }
}

@lazySingleton
class SaveAddressUseCase extends BaseUseCase<List<AddressEntity>, AddressEntity> {
  final AddressRepository _repository;

  SaveAddressUseCase(this._repository);

  @override
  Future<Either<Failure, List<AddressEntity>>> call(AddressEntity params) {
    return _repository.saveAddress(params);
  }
}

/// Parametr — manzil `id` si.
@lazySingleton
class DeleteAddressUseCase extends BaseUseCase<List<AddressEntity>, String> {
  final AddressRepository _repository;

  DeleteAddressUseCase(this._repository);

  @override
  Future<Either<Failure, List<AddressEntity>>> call(String params) {
    return _repository.deleteAddress(params);
  }
}

/// Parametr — manzil `id` si.
@lazySingleton
class SetDefaultAddressUseCase extends BaseUseCase<List<AddressEntity>, String> {
  final AddressRepository _repository;

  SetDefaultAddressUseCase(this._repository);

  @override
  Future<Either<Failure, List<AddressEntity>>> call(String params) {
    return _repository.setDefault(params);
  }
}
