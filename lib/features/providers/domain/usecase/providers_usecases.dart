import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetProviderProfileUseCase extends BaseUseCase<ProviderProfileEntity, int> {
  final ProvidersRepository _repository;

  GetProviderProfileUseCase(this._repository);

  @override
  /// [force] — keshsiz (pastga tortib yangilash).
  Future<Either<Failure, ProviderProfileEntity>> call(int providerId, {bool force = false}) =>
      _repository.getProfile(providerId, force: force);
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

class PortfolioParams extends Equatable {
  final int providerId;
  final int page;

  const PortfolioParams(this.providerId, this.page);

  @override
  List<Object?> get props => [providerId, page];
}

/// Ustaning to'liq portfoliosi (sahifalab).
@lazySingleton
class GetProviderPortfolioUseCase extends BaseUseCase<PortfolioPage, PortfolioParams> {
  final ProvidersRepository _repository;

  GetProviderPortfolioUseCase(this._repository);

  @override
  Future<Either<Failure, PortfolioPage>> call(PortfolioParams params) =>
      _repository.getPortfolio(params.providerId, params.page);
}
