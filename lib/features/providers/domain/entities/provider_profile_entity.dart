import '../../../../src.dart';

/// Ustaning to'liq profili: ma'lumotlari, xizmatlari, baholari.
/// Ma'lumotlar backend'dan keladi — ilovada ustalar uchun alohida rol yo'q.
class ProviderProfileEntity extends Equatable {
  final ProviderEntity provider;
  final double rating;
  final int reviewsCount;

  /// Yulduzlar bo'yicha taqsimot: {5: 12, 4: 3, ...}
  final Map<int, int> ratingBreakdown;
  final List<CategoryEntity> specialties;
  final List<ServiceEntity> services;
  final List<ReviewEntity> reviews;

  /// Bajarilgan ishlar (oxirgi 12 ta; to'liq ro'yxat — portfolio sahifasi).
  final List<PortfolioItemEntity> portfolio;

  const ProviderProfileEntity({
    required this.provider,
    this.rating = 0,
    this.reviewsCount = 0,
    this.ratingBreakdown = const {},
    this.specialties = const [],
    this.services = const [],
    this.reviews = const [],
    this.portfolio = const [],
  });

  /// Portfolio'dagi barcha rasmlar.
  List<String> get portfolioImages => [for (final item in portfolio) ...item.images];

  /// Usta hozir band (`is_available: false`).
  bool get isBusy => provider.status == 'busy';

  /// Platformadagi tajriba (yil, kamida 1).
  int get yearsOnPlatform => provider.experience;

  @override
  List<Object?> get props =>
      [provider, rating, reviewsCount, ratingBreakdown, specialties, services, reviews, portfolio];
}
