import 'dart:convert';

/// JSON'dan xavfsiz o'qish uchun yordamchilar.
/// Backend ba'zi raqamlarni string ("1200000.00"), bool'ni int (1/0)
/// ko'rinishida qaytaradi, shuning uchun turlarni normallashtiramiz.

double? jsonDoubleOrNull(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

double jsonDouble(dynamic value, [double fallback = 0]) =>
    jsonDoubleOrNull(value) ?? fallback;

int? jsonIntOrNull(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

int jsonInt(dynamic value, [int fallback = 0]) =>
    jsonIntOrNull(value) ?? fallback;

bool jsonBool(dynamic value, [bool fallback = false]) {
  if (value == null) return fallback;
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final v = value.toLowerCase();
    return v == '1' || v == 'true';
  }
  return fallback;
}

String jsonString(dynamic value, [String fallback = '']) {
  if (value == null) return fallback;
  return value.toString();
}

String? jsonStringOrNull(dynamic value) {
  if (value == null) return null;
  final s = value.toString();
  return s.isEmpty ? null : s;
}

DateTime? jsonDate(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}

/// Javob ma'lumotini Map'ga aylantiradi (Map, JSON-string yoki boshqa).
Map<String, dynamic> jsonMap(dynamic data) {
  if (data is Map<String, dynamic>) return data;
  if (data is Map) return Map<String, dynamic>.from(data);
  if (data is String && data.trim().startsWith('{')) {
    try {
      final decoded = jsonDecode(data);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
  }
  return <String, dynamic>{};
}

/// `["a.jpg", "b.jpg"]` yoki `[{"path": "a.jpg"}, ...]` → satrlar ro'yxati.
List<String> jsonStringList(dynamic value, {String key = 'path'}) {
  if (value is! List) return const [];
  final out = <String>[];
  for (final item in value) {
    if (item is String && item.isNotEmpty) {
      out.add(item);
    } else if (item is Map) {
      // `{path}` yoki `{url}` ko'rinishidagi obyekt.
      final v = item[key] ?? item['url'] ?? item['path'];
      if (v is String && v.isNotEmpty) out.add(v);
    }
  }
  return out;
}

/// Ro'yxat bo'lmasa — bo'sh ro'yxat.
List<dynamic> jsonList(dynamic value) => value is List ? value : const [];
