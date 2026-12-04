import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: QuickOrderRepository)
class QuickOrderRepositoryImpl implements QuickOrderRepository {
  final QuickOrderRemoteDataSource _remote;

  QuickOrderRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, QuickOrderResult>> create(QuickOrderParams params) =>
      safeCall(() => _remote.create(params));

  @override
  Future<Either<Failure, List<QuickOrderPlace>>> getRegions() =>
      safeCall(() => _remote.getRegions());

  @override
  Future<Either<Failure, List<QuickOrderPlace>>> getDistricts(int regionId) =>
      safeCall(() => _remote.getDistricts(regionId));
}
