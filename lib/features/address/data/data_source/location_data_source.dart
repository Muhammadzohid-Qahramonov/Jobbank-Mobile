import 'package:yandex_mapkit/yandex_mapkit.dart' as ym;

import '../../../../src2.dart';
import '../../../../src.dart';

abstract interface class LocationDataSource {
  /// GPS orqali joriy joylashuv. Xatoda [LocationException] tashlaydi.
  Future<GeoPoint> getCurrentLocation();

  /// Koordinatadan manzil matni (Yandex MapKit search).
  Future<String?> reverseGeocode(GeoPoint point);

  /// Manzil va joy nomlari bo'yicha takliflar (O'zbekiston), 6 tagacha.
  Future<List<AddressSuggestion>> searchAddress(String query, {GeoPoint? near});

  /// Taklifda nuqta bo'lmasa — matn bo'yicha nuqtani aniqlash.
  Future<GeoPoint?> resolvePoint(String searchText);
}

@LazySingleton(as: LocationDataSource)
class LocationDataSourceImpl implements LocationDataSource {
  final GeolocatorService _geolocator;

  LocationDataSourceImpl(this._geolocator);

  @override
  Future<GeoPoint> getCurrentLocation() async {
    if (!await _geolocator.isLocationServiceEnabled()) {
      throw const LocationException(LocationErrorReason.serviceDisabled);
    }

    var permission = await _geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(LocationErrorReason.permissionDeniedForever);
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.unableToDetermine) {
      throw const LocationException(LocationErrorReason.permissionDenied);
    }

    try {
      final position = await _geolocator.getCurrentPosition();
      return GeoPoint(position.latitude, position.longitude);
    } catch (_) {
      throw const LocationException(LocationErrorReason.unknown);
    }
  }

  /// O'zbekiston chegarasi (qidiruv shu hudud bilan cheklanadi).
  static const ym.BoundingBox _uzbekistan = ym.BoundingBox(
    southWest: ym.Point(latitude: 37.17, longitude: 55.99),
    northEast: ym.Point(latitude: 45.59, longitude: 73.15),
  );

  static final RegExp _country = RegExp(
    r"^(O[ʻ'‘`]?zbekiston|Uzbekistan|Узбекистан|Ўзбекистон)(,\s*)?|"
    r"(,\s*)?(O[ʻ'‘`]?zbekiston|Uzbekistan|Узбекистан|Ўзбекистон)$",
    caseSensitive: false,
  );

  /// "Oʻzbekiston, Toshkent, ..." → "Toshkent, ...".
  static String _withoutCountry(String text) => text.replaceAll(_country, '').trim();

  @override
  Future<String?> reverseGeocode(GeoPoint point) async {
    final (session, futureResult) = await ym.YandexSearch.searchByPoint(
      point: ym.Point(latitude: point.latitude, longitude: point.longitude),
      zoom: 17,
      searchOptions: const ym.SearchOptions(
        searchType: ym.SearchType.geo,
        geometry: false,
      ),
    );
    try {
      final result = await futureResult;
      final items = result.items;
      if (items == null || items.isEmpty) return null;
      final address = items.first.toponymMetadata?.address;
      final components = address?.addressComponents ?? const {};
      // "Toshkent, Chilonzor tumani, Bunyodkor ko'chasi, 12" — mamlakat va
      // viloyatsiz, o'qilishi oson tartibda.
      final parts = [
        components[ym.SearchComponentKind.locality],
        components[ym.SearchComponentKind.district],
        components[ym.SearchComponentKind.street],
        components[ym.SearchComponentKind.house],
      ].whereType<String>().where((e) => e.trim().isNotEmpty).toList();
      if (parts.length >= 2) return parts.join(', ');
      final formatted = _withoutCountry(address?.formattedAddress ?? '');
      if (formatted.isNotEmpty) return formatted;
      final name = items.first.name;
      return name.isEmpty ? null : name;
    } finally {
      await session.close();
    }
  }

  @override
  Future<List<AddressSuggestion>> searchAddress(String query, {GeoPoint? near}) async {
    // Yandex Suggest: manzillar (geo) va joy nomlari — metro, savdo markazi,
    // tashkilotlar (biz) — faqat O'zbekiston hududida.
    final user = near == null ? null : ym.Point(latitude: near.latitude, longitude: near.longitude);
    final results = await Future.wait([
      _suggest(query, ym.SuggestType.geo, user),
      _suggest(query, ym.SuggestType.biz, user),
    ]);
    final seen = <String>{};
    final out = <AddressSuggestion>[];
    for (final item in [...results[0], ...results[1]]) {
      final key = '${item.title}|${item.subtitle}'.toLowerCase();
      if (seen.add(key)) out.add(item);
      if (out.length == 6) break;
    }
    return out;
  }

  Future<List<AddressSuggestion>> _suggest(
    String query,
    ym.SuggestType type,
    ym.Point? user,
  ) async {
    final (session, futureResult) = await ym.YandexSuggest.getSuggestions(
      text: query,
      boundingBox: _uzbekistan,
      suggestOptions: ym.SuggestOptions(
        suggestType: type,
        suggestWords: false,
        strictBounds: true,
        userPosition: user,
      ),
    );
    try {
      final result = await futureResult;
      return [
        for (final item in result.items ?? const <ym.SuggestItem>[])
          if (item.title.trim().isNotEmpty)
            AddressSuggestion(
              title: item.title.trim(),
              subtitle: _withoutCountry(item.subtitle ?? ''),
              point: item.center == null
                  ? null
                  : GeoPoint(item.center!.latitude, item.center!.longitude),
              searchText: item.searchText.isNotEmpty ? item.searchText : item.displayText,
            ),
      ];
    } catch (_) {
      return const [];
    } finally {
      await session.close();
    }
  }

  @override
  Future<GeoPoint?> resolvePoint(String searchText) async {
    final (session, futureResult) = await ym.YandexSearch.searchByText(
      searchText: searchText,
      geometry: ym.Geometry.fromBoundingBox(_uzbekistan),
      searchOptions: const ym.SearchOptions(geometry: true, resultPageSize: 1),
    );
    try {
      final result = await futureResult;
      for (final item in result.items ?? const <ym.SearchItem>[]) {
        for (final geometry in item.geometry) {
          final p = geometry.point;
          if (p != null) return GeoPoint(p.latitude, p.longitude);
        }
      }
      return null;
    } finally {
      await session.close();
    }
  }
}
