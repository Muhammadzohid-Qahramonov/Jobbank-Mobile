import '../l10n/uz_cyrillic.dart';
import 'app_locale.dart';

/// Toshkent shahri tumanlari. `slug` backendga yuboriladi
/// (tezkor buyurtmada `region`, usta profilida `address`).
class District {
  final String slug;
  final String uz;
  final String ru;
  final String en;

  const District(this.slug, this.uz, this.ru, this.en);

  String nameOf(String lang) {
    switch (lang) {
      case 'ru':
        return ru;
      case 'en':
        return en;
      case AppLocale.uzCyrl:
        return UzCyrillic.convert(uz);
      default:
        return uz;
    }
  }
}

abstract class Districts {
  static const List<District> all = [
    District('bektemir', 'Bektemir tumani', 'Бектемирский район', 'Bektemir district'),
    District('chilonzor', 'Chilonzor tumani', 'Чиланзарский район', 'Chilanzar district'),
    District('mirzo-ulugbek', "Mirzo Ulug'bek tumani", 'Мирзо-Улугбекский район', 'Mirzo Ulugbek district'),
    District('olmazor', 'Olmazor tumani', 'Алмазарский район', 'Almazar district'),
    District('sergeli', 'Sergeli tumani', 'Сергелийский район', 'Sergeli district'),
    District('shayxontohur', 'Shayxontohur tumani', 'Шайхантахурский район', 'Shaykhantakhur district'),
    District('uchtepa', 'Uchtepa tumani', 'Учтепинский район', 'Uchtepa district'),
    District('yakkasaroy', 'Yakkasaroy tumani', 'Яккасарайский район', 'Yakkasaray district'),
    District('yashnobod', 'Yashnobod tumani', 'Яшнабадский район', 'Yashnobod district'),
    District('yunusobod', 'Yunusobod tumani', 'Юнусабадский район', 'Yunusabad district'),
    District('yangihayot', 'Yangihayot tumani', 'Янгихаётский район', 'Yangihayot district'),
    District('mirobod', 'Mirobod tumani', 'Мирабадский район', 'Mirabad district'),
  ];

  static District? bySlug(String? slug) {
    if (slug == null || slug.isEmpty) return null;
    for (final district in all) {
      if (district.slug == slug) return district;
    }
    return null;
  }
}
