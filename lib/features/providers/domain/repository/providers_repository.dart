import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class ProvidersRepository {
  /// Ustaning to'liq profili.
  /// [force] — keshsiz (pastga tortib yangilash).
  Future<Either<Failure, ProviderProfileEntity>> getProfile(int providerId, {bool force = false});

  /// Ism, yo'nalish yoki xizmat nomi bo'yicha ustalarni qidirish.
  Future<Either<Failure, List<ProviderPreviewEntity>>> search(String keywords);

  /// To'liq portfolio (sahifalab).
  Future<Either<Failure, PortfolioPage>> getPortfolio(int providerId, int page);
}
