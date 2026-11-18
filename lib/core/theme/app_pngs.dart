/// Rasmlar yo'llari (`assets/images/`).
///
/// 3D ikonkalar — Microsoft Fluent Emoji 3D (MIT litsenziya).
/// Widgetlarda `context.appPngs.plumbing` orqali ishlating.
abstract class AppPngs {
  static const String _services = 'assets/images/services';
  static const String _ai = 'assets/images/ai';
  static const String _home = 'assets/images/home';
  static const String _brand = 'assets/images/brand';
  static const String _onb = 'assets/images/onboarding';

  // ==================== Xizmat kategoriyalari 3D ikonkalari ====================
  static const String airConditioner = '$_services/air_conditioner.png';
  static const String appliances = '$_services/appliances.png';
  static const String cleaning = '$_services/cleaning.png';
  static const String defaultService = '$_services/default_service.png';
  static const String disinfection = '$_services/disinfection.png';
  static const String doorsWindows = '$_services/doors_windows.png';
  static const String electrical = '$_services/electrical.png';
  static const String homeRepair = '$_services/home_repair.png';
  static const String painting = '$_services/painting.png';
  static const String plumbing = '$_services/plumbing.png';
  static const String refrigerator = '$_services/refrigerator.png';
  static const String tiling = '$_services/tiling.png';
  static const String washingMachine = '$_services/washing_machine.png';

  // ==================== AI yordamchi ====================
  static const String robot = '$_ai/robot.png';
  static const String robotFull = '$_ai/robot_full.png';

  // ==================== Bosh sahifa: hero va asosiy xizmatlar fotosuratlari ====================
  static const String heroMaster = '$_home/hero_master.png';
  static const String catPlumbing = '$_home/cat_plumbing.jpg';
  static const String catElectrical = '$_home/cat_electrical.jpg';
  static const String catAppliances = '$_home/cat_appliances.jpg';
  static const String catCleaning = '$_home/cat_cleaning.jpg';
  static const String catRepair = '$_home/cat_repair.jpg';
  static const String catDisinfection = '$_home/cat_disinfection.jpg';
  static const String catIconPlumbing = '$_home/cat_icon_santexnika.jpg';
  static const String catIconElectrical = '$_home/cat_icon_elektrika.jpg';
  static const String catIconAppliances = '$_home/cat_icon_maishiy_texnika.jpg';
  static const String catIconCleaning = '$_home/cat_icon_tozalash.jpg';
  static const String catIconRepair = '$_home/cat_icon_tamirlash.jpg';
  static const String catIconDisinfection = '$_home/cat_icon_dezinfeksiya.jpg';

  // ==================== Tanishtiruv (Figma v12: 0.5–0.7) ====================
  static const String onbPlumber = '$_onb/onb_plumber.jpg';
  static const String onbElectrician = '$_onb/onb_electrician.jpg';
  static const String onbPhone = '$_onb/onb_phone.jpg';
  static const String onbStopwatch = '$_onb/onb_stopwatch.png';

  // ==================== Brend (rangli SVG — rang filtrisiz chiziladi) ====================
  static const String logoPin = '$_brand/logo_pin.svg';
  static const String logoMark = '$_brand/logo_mark.svg';
}
