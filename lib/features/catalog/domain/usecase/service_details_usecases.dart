import '../../../../src2.dart';
import '../../../../src.dart';

/// `GET /public/services/{id}`.
@lazySingleton
class GetServiceUseCase extends BaseUseCase<ServiceEntity, int> {
  final CatalogRepository _repository;

  GetServiceUseCase(this._repository);

  @override
  Future<Either<Failure, ServiceEntity>> call(int params) => _repository.getService(params);
}

/// `GET /public/services/{id}/reviews` (1-sahifa).
@lazySingleton
class GetServiceReviewsUseCase extends BaseUseCase<List<ReviewEntity>, int> {
  final CatalogRepository _repository;

  GetServiceReviewsUseCase(this._repository);

  @override
  Future<Either<Failure, List<ReviewEntity>>> call(int params) =>
      _repository.getServiceReviews(params);
}

/// `GET /public/search/popular`.
@lazySingleton
class GetPopularSearchesUseCase extends BaseUseCase<List<String>, NoParams> {
  final CatalogRepository _repository;

  GetPopularSearchesUseCase(this._repository);

  @override
  Future<Either<Failure, List<String>>> call(NoParams params) =>
      _repository.getPopularSearches();
}

/// `POST /user/services/{id}/notify` — usta bo'shasa xabar berish.
@lazySingleton
class NotifyWhenAvailableUseCase extends BaseUseCase<Unit, int> {
  final CatalogRepository _repository;

  NotifyWhenAvailableUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(int params) => _repository.notifyWhenAvailable(params);
}
