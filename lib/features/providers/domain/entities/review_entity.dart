import '../../../../src.dart';

/// Mijozning ustaga qoldirgan bahosi va sharhi.
class ReviewEntity extends Equatable {
  final int id;
  final String authorName;

  /// 1..5
  final int rating;
  final String text;
  final String? serviceTitle;

  /// Qaysi xizmatga yozilgan (xizmat sahifasidagi sharhlar uchun, dizayn 2.8).
  final int? serviceId;
  final DateTime createdAt;

  /// Mijoz yuklagan rasmlar (dizayn 2.5 / 2.8 / 2.10).
  final List<String> photos;

  const ReviewEntity({
    required this.id,
    required this.authorName,
    required this.rating,
    required this.text,
    required this.createdAt,
    this.serviceTitle,
    this.serviceId,
    this.photos = const [],
  });

  @override
  List<Object?> get props => [id, authorName, rating, text, serviceTitle, serviceId, createdAt, photos];
}
