import '../../../../src2.dart';
import '../../../../src.dart';

/// Viloyatlar va shaharlar (`GET /public/regions/regions`).
@lazySingleton
class GetQuickOrderRegionsUseCase extends BaseUseCase<List<QuickOrderPlace>, NoParams> {
  final QuickOrderRepository _repository;

  GetQuickOrderRegionsUseCase(this._repository);

  @override
  Future<Either<Failure, List<QuickOrderPlace>>> call(NoParams params) => _repository.getRegions();
}

/// Viloyat tumanlari (`GET /public/regions/districts?region_id=`).
@lazySingleton
class GetQuickOrderDistrictsUseCase extends BaseUseCase<List<QuickOrderPlace>, int> {
  final QuickOrderRepository _repository;

  GetQuickOrderDistrictsUseCase(this._repository);

  @override
  Future<Either<Failure, List<QuickOrderPlace>>> call(int regionId) =>
      _repository.getDistricts(regionId);
}
