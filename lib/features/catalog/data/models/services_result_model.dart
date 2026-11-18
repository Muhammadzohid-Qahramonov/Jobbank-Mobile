import '../../../../src.dart';

class ServicesResultModel extends ServicesResult {
  const ServicesResultModel({
    required super.services,
    required super.totalCount,
    required super.hasMore,
  });

  factory ServicesResultModel.fromJson(Map<String, dynamic> json) {
    return ServicesResultModel(
      services: (json['services'] as List<dynamic>?)
              ?.whereType<Map>()
              .map((e) => ServiceModel.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          const [],
      totalCount: jsonInt(json['total_count']),
      hasMore: jsonBool(json['has_more']),
    );
  }
}
