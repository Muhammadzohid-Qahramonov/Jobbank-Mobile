/// STATIK REJIM: hozircha ilova backendga murojaat qilmaydi — data source'lar
/// namuna (statik) ma'lumot qaytaradi. Haqiqiy API kodi har bir data source'da
/// `// API:` belgisi bilan izohga olingan.
///
/// Backendga ulash: loyihada `// API:` ni qidiring, izohdagi kodni yoqing va
/// statik qismni olib tashlang.
abstract class StaticMode {
  /// Real so'rovga o'xshab ko'rinishi uchun qisqa kechikish (yuklanish holati).
  static Future<void> delay([int milliseconds = 600]) =>
      Future<void>.delayed(Duration(milliseconds: milliseconds));
}
