/// O'zbek lotin yozuvini kirill yozuviga o'giradi ("Ўзбекча (кирилл)" tili).
///
/// Ilova matnlari va backend ma'lumotlari lotinda keladi — kirill tili
/// tanlanganda ular shu funksiya orqali ko'rsatiladi. Brend nomlari, qisqartmalar
/// (SMS, AI), raqamlar, e-pochta va havolalar o'zgarmaydi.
abstract final class UzCyrillic {
  static final Map<String, String> _cache = {};

  /// Tarjima qilinmaydigan so'zlar.
  static const Set<String> _keep = {
    'jobbank',
    'jobbank.uz',
    'ariston',
    'android',
    'ios',
  };

  static const Map<String, String> _single = {
    'a': 'а', 'b': 'б', 'd': 'д', 'e': 'е', 'f': 'ф', 'g': 'г', 'h': 'ҳ',
    'i': 'и', 'j': 'ж', 'k': 'к', 'l': 'л', 'm': 'м', 'n': 'н', 'o': 'о',
    'p': 'п', 'q': 'қ', 'r': 'р', 's': 'с', 't': 'т', 'u': 'у', 'v': 'в',
    'x': 'х', 'y': 'й', 'z': 'з', 'c': 'с', 'w': 'в',
  };

  static const String _vowels = 'aeiouAEIOU';
  static final RegExp _apostrophe = RegExp("['ʻʼ‘’`]");
  static final RegExp _token = RegExp(r"[A-Za-zʻʼ‘’'`]+(?:[.\-@/][A-Za-z0-9]+)*");

  static String convert(String input) {
    if (input.isEmpty) return input;
    final cached = _cache[input];
    if (cached != null) return cached;
    final out = input.replaceAllMapped(_token, (m) => _word(m.group(0)!));
    if (_cache.length > 4000) _cache.clear();
    return _cache[input] = out;
  }

  static String _word(String w) {
    final lower = w.toLowerCase();
    if (_keep.contains(lower)) return w;
    // E-pochta, havola, domen.
    if (w.contains('@') || w.contains('://') || w.contains('.')) return w;
    // Qisqartmalar: SMS, AI, JB, JPG...
    final letters = w.replaceAll(_apostrophe, '');
    if (letters.length >= 2 && letters == letters.toUpperCase() && letters != letters.toLowerCase()) {
      return w;
    }

    final b = StringBuffer();
    var i = 0;
    String at(int k) => k < w.length ? w[k] : '';
    bool isApos(String ch) => ch.isNotEmpty && _apostrophe.hasMatch(ch);
    bool upper(String ch) => ch != ch.toLowerCase();
    String cased(String cyr, bool up, {bool whole = false}) {
      if (!up) return cyr;
      // Butun so'z katta harflarda bo'lsa — hammasi katta.
      if (whole) return cyr.toUpperCase();
      return cyr[0].toUpperCase() + cyr.substring(1);
    }

    final allUpper = letters.length > 1 && letters == letters.toUpperCase();

    while (i < w.length) {
      final ch = at(i);
      final lc = ch.toLowerCase();
      final next = at(i + 1).toLowerCase();
      final up = upper(ch);

      // o' → ў, g' → ғ
      if ((lc == 'o' || lc == 'g') && isApos(at(i + 1))) {
        b.write(cased(lc == 'o' ? 'ў' : 'ғ', up, whole: allUpper));
        i += 2;
        continue;
      }
      // Tutuq belgisi → ъ
      if (isApos(ch)) {
        b.write('ъ');
        i++;
        continue;
      }
      // sh, ch
      if (lc == 's' && next == 'h') {
        b.write(cased('ш', up, whole: allUpper));
        i += 2;
        continue;
      }
      if (lc == 'c' && next == 'h') {
        b.write(cased('ч', up, whole: allUpper));
        i += 2;
        continue;
      }
      // ksiya → кция (Dezinfeksiya), tsi → ци (Konditsioner)
      if (lc == 'k' && w.toLowerCase().startsWith('siya', i + 1)) {
        b.write(cased('кц', up, whole: allUpper));
        i += 2;
        continue;
      }
      if (lc == 't' && next == 's' && at(i + 2).toLowerCase() == 'i') {
        b.write(cased('ц', up, whole: allUpper));
        i += 2;
        continue;
      }
      // yo', yo, yu, ya, ye
      if (lc == 'y') {
        if (next == 'o' && isApos(at(i + 2))) {
          b.write(cased('йў', up, whole: allUpper));
          i += 3;
          continue;
        }
        final pair = switch (next) {
          'o' => 'ё',
          'u' => 'ю',
          'a' => 'я',
          'e' => 'е',
          _ => null,
        };
        if (pair != null) {
          b.write(cased(pair, up, whole: allUpper));
          i += 2;
          continue;
        }
      }
      // e so'z boshida yoki unlidan keyin → э
      if (lc == 'e') {
        final prev = i == 0 ? '' : at(i - 1);
        final startOfWord = i == 0 || isApos(prev);
        final afterVowel = prev.isNotEmpty && _vowels.contains(prev);
        b.write(cased(startOfWord || afterVowel ? 'э' : 'е', up, whole: allUpper));
        i++;
        continue;
      }
      final cyr = _single[lc];
      b.write(cyr == null ? ch : cased(cyr, up, whole: allUpper));
      i++;
    }
    return b.toString();
  }
}
