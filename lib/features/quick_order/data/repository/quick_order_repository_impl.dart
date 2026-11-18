import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: QuickOrderRepository)
class QuickOrderRepositoryImpl implements QuickOrderRepository {
  final QuickOrderRemoteDataSource _remote;

  QuickOrderRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, Unit>> sendCode(QuickOrderParams params) {
    return safeCall(() async {
      await _remote.sendCode(params);
      return unit;
    });
  }

  @override
  Future<Either<Failure, Unit>> verifyCode(QuickOrderParams params, String code) {
    return safeCall(() async {
      await _remote.verifyCode(params, code);
      return unit;
    });
  }

  @override
  Future<Either<Failure, Unit>> submit(QuickOrderParams params) {
    return safeCall(() async {
      await _remote.submit(params);
      return unit;
    });
  }
}
