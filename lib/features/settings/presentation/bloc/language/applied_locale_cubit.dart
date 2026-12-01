import '../../../../../src.dart';

/// Ilovada qo'llangan til ([AppLocaleScope] uchun).
///
/// Til tanlanganda easy_localization tarjimalarni yuklaydi; til kodi faqat
/// tarjimalar yuklangandan keyin almashadi, aks holda sahifalar yangi til
/// kodi bilan, lekin hali eski tarjimalar bilan qayta chiziladi.
class AppliedLocaleCubit extends Cubit<String> {
  AppliedLocaleCubit() : super(AppLocale.uz);

  /// Oxirgi so'ralgan til — yuklanish orasida boshqasi tanlansa, eskisi
  /// qo'llanmaydi.
  String? _requested;

  /// Til so'raldi (tarjimalar yuklanmoqda).
  void request(String code) => _requested = code;

  /// Tarjimalar yuklandi — hali ham so'ralgan til bo'lsa qo'llanadi.
  void loaded(String code) {
    if (_requested == code && state != code) emit(code);
  }
}
