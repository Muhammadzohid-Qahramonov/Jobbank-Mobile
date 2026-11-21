import '../../../../src.dart';

class ReviewModel extends ReviewEntity {
  const ReviewModel({
    required super.id,
    required super.authorName,
    required super.rating,
    required super.text,
    required super.createdAt,
    super.serviceTitle,
    super.serviceId,
    super.photos,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final rating = jsonInt(json['rating'], 5);
    return ReviewModel(
      id: jsonInt(json['id']),
      authorName: jsonString(json['author_name']),
      rating: rating < 1 ? 1 : (rating > 5 ? 5 : rating),
      text: jsonString(json['text']),
      serviceTitle: jsonStringOrNull(json['service_title']),
      serviceId: json['service_id'] == null ? null : jsonInt(json['service_id']),
      createdAt: jsonDate(json['created_at']) ?? DateTime.now(),
      // API: `photos` — ["uploads/...", ...].
      photos: jsonStringList(json['photos']),
    );
  }
}

List<T> _list<T>(dynamic value, T Function(Map<String, dynamic>) parse) =>
    (value as List<dynamic>?)
        ?.whereType<Map>()
        .map((e) => parse(Map<String, dynamic>.from(e)))
        .toList() ??
    <T>[];

class ProviderPreviewModel extends ProviderPreviewEntity {
  const ProviderPreviewModel({
    required super.provider,
    super.rating,
    super.reviewsCount,
    super.specialty,
    super.servicesCount,
  });

  factory ProviderPreviewModel.fromJson(Map<String, dynamic> json) {
    final specialty = json['specialty'];
    return ProviderPreviewModel(
      provider: ProviderModel.fromJson(jsonMap(json['provider'])),
      rating: jsonDouble(json['rating']),
      reviewsCount: jsonInt(json['reviews_count']),
      specialty: specialty is Map
          ? CategoryModel.fromJson(Map<String, dynamic>.from(specialty))
          : null,
      servicesCount: jsonInt(json['services_count']),
    );
  }
}

class ProviderProfileModel extends ProviderProfileEntity {
  const ProviderProfileModel({
    required super.provider,
    super.rating,
    super.reviewsCount,
    super.ratingBreakdown,
    super.specialties,
    super.services,
    super.reviews,
    super.portfolio,
  });

  /// `GET /api/providers/{id}` javobi.
  factory ProviderProfileModel.fromJson(Map<String, dynamic> json) {
    final breakdown = <int, int>{};
    final raw = json['rating_breakdown'];
    if (raw is Map) {
      raw.forEach((k, v) {
        final star = int.tryParse('$k');
        if (star != null) breakdown[star] = jsonInt(v);
      });
    }
    return ProviderProfileModel(
      provider: ProviderModel.fromJson(jsonMap(json['provider'])),
      rating: jsonDouble(json['rating']),
      reviewsCount: jsonInt(json['reviews_count']),
      ratingBreakdown: breakdown,
      specialties: _list(json['specialties'], CategoryModel.fromJson),
      services: _list(json['services'], ServiceModel.fromJson),
      reviews: _list(json['reviews'], ReviewModel.fromJson),
      portfolio: [
        for (final item in jsonList(json['portfolio']))
          if (item is Map) portfolioItemFromJson(jsonMap(item)),
      ],
    );
  }
}

/// `{id, title, description, images[], created_at}` (rasmlar — to'liq URL).
PortfolioItemEntity portfolioItemFromJson(Map<String, dynamic> json) => PortfolioItemEntity(
      id: jsonInt(json['id']),
      title: jsonString(json['title']).trim(),
      description: jsonString(json['description']).trim(),
      images: [
        for (final image in jsonList(json['images']))
          if ('$image'.trim().isNotEmpty) '$image'.trim(),
      ],
      createdAt: jsonDate(json['created_at']),
    );
