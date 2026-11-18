import '../../../../src2.dart';
import '../../../../src.dart';

@LazySingleton(as: ProvidersRepository)
class ProvidersRepositoryImpl implements ProvidersRepository {
  final ProvidersRemoteDataSource _remote;

  ProvidersRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, ProviderProfileEntity>> getProfile(int providerId) {
    return safeCall(() => _remote.getProfile(providerId));
  }

  @override
  Future<Either<Failure, List<ProviderPreviewEntity>>> search(String keywords) {
    return safeCall(() => _remote.search(keywords));
  }
}
