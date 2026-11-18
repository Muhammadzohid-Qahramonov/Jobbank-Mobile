import 'dart:math' as math;

import '../../../../src.dart';

/// Geografik nuqta (xarita kutubxonasiga bog'liq emas).
class GeoPoint extends Equatable {
  final double latitude;
  final double longitude;

  const GeoPoint(this.latitude, this.longitude);

  /// Toshkent markazi — standart boshlang'ich nuqta.
  static const GeoPoint tashkent = GeoPoint(41.311081, 69.240562);

  /// Ikki nuqta orasidagi masofa (metr, haversine).
  double distanceTo(GeoPoint other) {
    const r = 6371000.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(other.latitude - latitude);
    final dLon = rad(other.longitude - longitude);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(latitude)) * math.cos(rad(other.latitude)) * math.pow(math.sin(dLon / 2), 2);
    return 2 * r * math.asin(math.sqrt(a));
  }

  @override
  List<Object?> get props => [latitude, longitude];
}

/// Xaritadan tanlangan joy: nuqta + aniqlangan manzil matni.
class PickedLocation extends Equatable {
  final GeoPoint point;
  final String address;

  const PickedLocation({required this.point, required this.address});

  @override
  List<Object?> get props => [point, address];
}

/// Manzil qidiruvi natijasi (dizayn 7.2b): "Bunyodkor shoh ko'chasi, 12" ·
/// "Chilonzor tumani, Toshkent".
class AddressSuggestion extends Equatable {
  final String title;
  final String subtitle;

  /// Joy nuqtasi. Ba'zi takliflarda bo'lmaydi — tanlanganda [searchText]
  /// bo'yicha aniqlanadi.
  final GeoPoint? point;

  /// Nuqtani aniqlash uchun to'liq qidiruv matni.
  final String searchText;

  const AddressSuggestion({
    required this.title,
    this.subtitle = '',
    this.point,
    this.searchText = '',
  });

  /// Pin ostidagi to'liq manzil: "Chilonzor tumani, Bunyodkor shoh ko'chasi, 12".
  String get fullAddress {
    final district = subtitle.split(',').first.trim();
    return district.isEmpty ? title : '$district, $title';
  }

  @override
  List<Object?> get props => [title, subtitle, point, searchText];
}
