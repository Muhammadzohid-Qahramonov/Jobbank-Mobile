import '../../../../src.dart';

/// Ro'yxatlar (qidiruv) uchun usta haqida qisqa ma'lumot.
class ProviderPreviewEntity extends Equatable {
  final ProviderEntity provider;
  final double rating;
  final int reviewsCount;

  /// Asosiy yo'nalishi (masalan "Santexnika xizmati").
  final CategoryEntity? specialty;
  final int servicesCount;

  const ProviderPreviewEntity({
    required this.provider,
    this.rating = 0,
    this.reviewsCount = 0,
    this.specialty,
    this.servicesCount = 0,
  });

  @override
  List<Object?> get props => [provider, rating, reviewsCount, specialty, servicesCount];
}
