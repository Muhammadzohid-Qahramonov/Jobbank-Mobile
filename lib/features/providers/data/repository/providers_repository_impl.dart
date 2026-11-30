import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: ProvidersRepository)
class ProvidersRepositoryImpl implements ProvidersRepository {
  final ProvidersRemoteDataSource _remote;

  ProvidersRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, ProviderProfileEntity>> getProfile(int providerId, {bool force = false}) {
    return safeCall(() => _remote.getProfile(providerId, force: force));
  }

  @override
  Future<Either<Failure, List<ProviderPreviewEntity>>> search(String keywords) {
    return safeCall(() => _remote.search(keywords));
  }

  @override
  Future<Either<Failure, PortfolioPage>> getPortfolio(int providerId, int page) {
    return safeCall(() => _remote.getPortfolio(providerId, page));
  }
}
