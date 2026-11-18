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
      // Mobil API: `pagination {total, current_page, last_page, has_more_pages}`.
      totalCount: json['total_count'] != null
          ? jsonInt(json['total_count'])
          : jsonInt(jsonMap(json['pagination'])['total']),
      hasMore: json['has_more'] != null
          ? jsonBool(json['has_more'])
          : _hasMore(jsonMap(json['pagination'])),
    );
  }

  static bool _hasMore(Map<String, dynamic> pagination) {
    if (pagination['has_more_pages'] != null) return jsonBool(pagination['has_more_pages']);
    return jsonInt(pagination['current_page'], 1) < jsonInt(pagination['last_page'], 1);
  }
}
