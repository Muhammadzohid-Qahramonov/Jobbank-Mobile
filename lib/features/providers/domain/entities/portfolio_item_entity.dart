import '../../../../src.dart';

/// Ustaning bajargan ishi (portfolio): sarlavha, tavsif va rasmlar.
class PortfolioItemEntity extends Equatable {
  final int id;
  final String title;
  final String description;

  /// To'liq URL'lar.
  final List<String> images;
  final DateTime? createdAt;

  const PortfolioItemEntity({
    required this.id,
    this.title = '',
    this.description = '',
    this.images = const [],
    this.createdAt,
  });

  @override
  List<Object?> get props => [id, title, description, images, createdAt];
}

/// Portfolio sahifasi (`GET /public/providers/{id}/portfolio`).
class PortfolioPage extends Equatable {
  final List<PortfolioItemEntity> items;
  final bool hasMore;

  const PortfolioPage({this.items = const [], this.hasMore = false});

  @override
  List<Object?> get props => [items, hasMore];
}
