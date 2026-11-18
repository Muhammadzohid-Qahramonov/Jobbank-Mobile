import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetProviderProfileUseCase extends BaseUseCase<ProviderProfileEntity, int> {
  final ProvidersRepository _repository;

  GetProviderProfileUseCase(this._repository);

  @override
  Future<Either<Failure, ProviderProfileEntity>> call(int providerId) =>
      _repository.getProfile(providerId);
}

@lazySingleton
class SearchProvidersUseCase
    extends BaseUseCase<List<ProviderPreviewEntity>, String> {
  final ProvidersRepository _repository;

  SearchProvidersUseCase(this._repository);

  @override
  Future<Either<Failure, List<ProviderPreviewEntity>>> call(String keywords) =>
      _repository.search(keywords);
}
