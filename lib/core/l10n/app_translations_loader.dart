import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Locale;

import '../constants/app_locale.dart';
import 'uz_cyrillic.dart';

/// `assets/translations/*.json` yuklovchisi. O'zbek kirill (`uz-Cyrl`) uchun
/// alohida fayl yo'q — lotin `uz.json` matnlari [UzCyrillic] bilan o'giriladi
/// (`{name}` kabi o'rinbosarlar o'zgarmaydi).
class AppTranslationsLoader extends AssetLoader {
  const AppTranslationsLoader();

  static final RegExp _placeholder = RegExp(r'(\{\w+\})');

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async {
    final cyrillic = locale.scriptCode == 'Cyrl';
    final file = cyrillic ? AppLocale.uz : locale.languageCode;
    final raw = await rootBundle.loadString('$path/$file.json');
    final data = json.decode(raw) as Map<String, dynamic>;
    if (!cyrillic) return data;
    return data.map((key, value) => MapEntry(key, value is String ? _toCyrillic(value) : value));
  }

  static String _toCyrillic(String text) {
    final out = StringBuffer();
    var last = 0;
    for (final m in _placeholder.allMatches(text)) {
      out
        ..write(UzCyrillic.convert(text.substring(last, m.start)))
        ..write(m.group(0));
      last = m.end;
    }
    out.write(UzCyrillic.convert(text.substring(last)));
    return out.toString();
  }
}
