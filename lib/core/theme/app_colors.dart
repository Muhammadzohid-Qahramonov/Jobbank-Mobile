import "../../src.dart";

/// Ilovaning barcha ranglari (palitra). Nomlar — rangning HEX kodi.
///
/// ⚠️ Widgetlarda bu yerdan to'g'ridan-to'g'ri foydalanmang — rejimga
/// (yorug'/tungi) mos rang uchun `context.color.primary` kabi
/// [AppThemeColors] orqali oling. Bu klass faqat tema fayllari uchun.
abstract class AppColors {
  static const transparent = Color(0x00000000);
  static const c000000 = Color(0xFF000000);
  static const cFFFFFF = Color(0xFFFFFFFF);

  // ==================== BREND (jobbank.uz ko'k) ====================
  static const c2563EB = Color(0xFF2563EB); // primary
  static const c1D4ED8 = Color(0xFF1D4ED8); // primary (to'q)
  static const c1E40AF = Color(0xFF1E40AF); // Tezkor FAB gradienti oxiri (tungi)
  static const c2F5FD0 = Color(0xFF2F5FD0); // profil kartasi gradienti boshi (tungi)
  static const c172E7A = Color(0xFF172E7A); // profil kartasi gradienti oxiri (tungi)
  static const c3B82F6 = Color(0xFF3B82F6); // primary (tungi rejim)
  static const c60A5FA = Color(0xFF60A5FA); // gradient boshi / info (tungi)
  static const c38BDF8 = Color(0xFF38BDF8); // logo gradienti
  static const cE8EFFE = Color(0xFFE8EFFE); // primary och fon

  // ==================== YORUG' REJIM ====================
  static const cF5F7FB = Color(0xFFF5F7FB); // och kulrang yuza
  static const cE5E7EB = Color(0xFFE5E7EB); // chegara / divider
  static const cF3F4F6 = Color(0xFFF3F4F6); // ikkinchi darajali yuza
  static const c111827 = Color(0xFF111827); // asosiy matn
  static const c6B7280 = Color(0xFF6B7280); // ikkinchi darajali matn
  static const c9CA3AF = Color(0xFF9CA3AF); // hint / o'chiq ikonka

  // ==================== TUNGI REJIM (Figma "(Dark)" ekranlari) ====================
  static const c0A0F1C = Color(0xFF0A0F1C); // scaffold foni, pastki menyu
  static const c121A2B = Color(0xFF121A2B); // AppBar foni
  static const c1A2436 = Color(0xFF1A2436); // yuza (card, sheet, input)
  static const c253149 = Color(0xFF253149); // ikkinchi darajali yuza (tab bar, chat input)
  static const c334360 = Color(0xFF334360); // chegara / divider
  static const c1E3563 = Color(0xFF1E3563); // primary och fon (tungi)
  static const cF1F5F9 = Color(0xFFF1F5F9); // AppBar foni (yorug') / asosiy matn (tungi)
  static const c94A3B8 = Color(0xFF94A3B8); // ikkinchi darajali matn
  static const c7D8BA3 = Color(0xFF7D8BA3); // hint (tungi)
  static const c0C1530 = Color(0xFF0C1530); // splash gradienti o'rtasi (tungi)

  // ==================== BOSH SAHIFA GRADIENTI ====================
  static const cC9DCFA = Color(0xFFC9DCFA); // yorug' — yuqori
  static const cE8F0FD = Color(0xFFE8F0FD); // yorug' — o'rta
  static const cF5F8FE = Color(0xFFF5F8FE); // yorug' — past
  static const c171F33 = Color(0xFF171F33); // toast foni
  static const cCCD6E5 = Color(0xFFCCD6E5); // toast matni
  static const c15305F = Color(0xFF15305F); // tungi — yuqori
  static const c0F1C36 = Color(0xFF0F1C36); // tungi — o'rta
  static const c1F3B8A = Color(0xFF1F3B8A); // bosh sahifa soyalari
  static const c0F1733 = Color(0xFF0F1733); // karta / panel soyalari
  static const c0F1729 = Color(0xFF0F1729); // kartochka soyalari
  static const c0A0F1F = Color(0xFF0A0F1F); // modal qoplama (scrim)
  static const c1E293B = Color(0xFF1E293B); // tanishtiruv chiplari foni (tungi)
  static const cEAF2FF = Color(0xFFEAF2FF); // tanishtiruv 3 — hero foni
  static const c172554 = Color(0xFF172554); // tanishtiruv 3 — sekundomer raqami
  static const c0F1A40 = Color(0xFF0F1A40); // tanishtiruv chiplari soyasi
  static const c93C5FD = Color(0xFF93C5FD); // tanishtiruv to'lqin aksenti oxiri
  // Profil (Figma v12: 6.2)
  static const cEEF3FA = Color(0xFFEEF3FA); // profil sahifasi foni (yorug')
  static const cC7DBFB = Color(0xFFC7DBFB); // profil tepasidagi nur (yorug')
  static const c1E3A8A = Color(0xFF1E3A8A); // profil tepasidagi nur (tungi)
  static const c1F4099 = Color(0xFF1F4099); // avatar soyasi
  static const c4AA8F8 = Color(0xFF4AA8F8); // "Tezkor ariza" kartasi gradienti boshi
  static const c93CDFC = Color(0xFF93CDFC); // "Tezkor ariza" kartasi gradienti oxiri
  static const c1A4DCC = Color(0xFF1A4DCC); // tezkor kartalar soyasi
  static const c0F1F4D = Color(0xFF0F1F4D); // menyu kartalari soyasi
  static const c0F172A = Color(0xFF0F172A); // "Yuborish" tugmasi matni
  static const cFDECEC = Color(0xFFFDECEC); // "Chiqish" tugmasi foni (yorug')
  static const c05080D = Color(0xFF05080D); // to'liq ekranli rasm ko'rish foni
  static const c113399 = Color(0xFF113399); // "Biz haqimizda" hero gradienti oxiri

  // ==================== HOLATLAR ====================
  static const c16A34A = Color(0xFF16A34A); // success
  static const c22C55E = Color(0xFF22C55E); // success (tungi)
  static const cDC2626 = Color(0xFFDC2626); // danger
  static const cF87171 = Color(0xFFF87171); // danger (tungi)
  static const cF59E0B = Color(0xFFF59E0B); // warning
  static const cD97706 = Color(0xFFD97706); // warning (to'q, gradient)
  static const cFBBF24 = Color(0xFFFBBF24); // warning (tungi)
  static const cEF4444 = Color(0xFFEF4444); // favorite (yurak)

  // ==================== QOPLAMALAR ====================
  static const cCC0B1F4D = Color(0xCC0B1F4D); // rasm ustidagi to'q qoplama

  // Figma v13
  static const c0F2A6B = Color(0xFF0F2A6B); // sekundomer raqami
  static const c4ADE80 = Color(0xFF4ADE80); // tasdiq belgisi gradienti
  static const cBFDBFE = Color(0xFFBFDBFE); // sekundomer yuzi hoshiyasi
  static const cEEF4FF = Color(0xFFEEF4FF); // sekundomer yuzi
  static const c1D5EF0 = Color(0xFF1D5EF0); // tanishtiruv swoosh boshi
  static const c7CB6FB = Color(0xFF7CB6FB); // swoosh
  static const cA5CDFD = Color(0xFFA5CDFD); // swoosh oxiri
  static const c1C4DD9 = Color(0xFF1C4DD9); // sekundomer soyasi
  static const c1A4099 = Color(0xFF1A4099); // sekundomer ichki soya
  static const c17A34A = Color(0xFF17A34A); // tasdiq belgisi soyasi
  static const c172454 = Color(0xFF172454); // topildi kartasi soyasi
}
