import '../../src.dart';

/// Rasmlar (ThemeExtension). Widgetlarda: `context.appPngs.plumbing`.
class AppThemePngs extends ThemeExtension<AppThemePngs> {
  final String airConditioner;
  final String appliances;
  final String cleaning;
  final String defaultService;
  final String disinfection;
  final String doorsWindows;
  final String electrical;
  final String homeRepair;
  final String painting;
  final String plumbing;
  final String refrigerator;
  final String tiling;
  final String washingMachine;
  final String robot;
  final String robotFull;
  final String heroMaster;
  final String catPlumbing;
  final String catElectrical;
  final String catAppliances;
  final String catCleaning;
  final String catRepair;
  final String catDisinfection;
  final String catIconPlumbing;
  final String catIconElectrical;
  final String catIconAppliances;
  final String catIconCleaning;
  final String catIconRepair;
  final String catIconDisinfection;
  final String logoPin;
  final String logoMark;

  const AppThemePngs({
    required this.airConditioner,
    required this.appliances,
    required this.cleaning,
    required this.defaultService,
    required this.disinfection,
    required this.doorsWindows,
    required this.electrical,
    required this.homeRepair,
    required this.painting,
    required this.plumbing,
    required this.refrigerator,
    required this.tiling,
    required this.washingMachine,
    required this.robot,
    required this.robotFull,
    required this.heroMaster,
    required this.catPlumbing,
    required this.catElectrical,
    required this.catAppliances,
    required this.catCleaning,
    required this.catRepair,
    required this.catDisinfection,
    required this.catIconPlumbing,
    required this.catIconElectrical,
    required this.catIconAppliances,
    required this.catIconCleaning,
    required this.catIconRepair,
    required this.catIconDisinfection,
    required this.logoPin,
    required this.logoMark,
  });

  factory AppThemePngs.value() => const AppThemePngs(
        airConditioner: AppPngs.airConditioner,
        appliances: AppPngs.appliances,
        cleaning: AppPngs.cleaning,
        defaultService: AppPngs.defaultService,
        disinfection: AppPngs.disinfection,
        doorsWindows: AppPngs.doorsWindows,
        electrical: AppPngs.electrical,
        homeRepair: AppPngs.homeRepair,
        painting: AppPngs.painting,
        plumbing: AppPngs.plumbing,
        refrigerator: AppPngs.refrigerator,
        tiling: AppPngs.tiling,
        washingMachine: AppPngs.washingMachine,
        robot: AppPngs.robot,
        robotFull: AppPngs.robotFull,
        heroMaster: AppPngs.heroMaster,
        catPlumbing: AppPngs.catPlumbing,
        catElectrical: AppPngs.catElectrical,
        catAppliances: AppPngs.catAppliances,
        catCleaning: AppPngs.catCleaning,
        catRepair: AppPngs.catRepair,
        catDisinfection: AppPngs.catDisinfection,
        catIconPlumbing: AppPngs.catIconPlumbing,
        catIconElectrical: AppPngs.catIconElectrical,
        catIconAppliances: AppPngs.catIconAppliances,
        catIconCleaning: AppPngs.catIconCleaning,
        catIconRepair: AppPngs.catIconRepair,
        catIconDisinfection: AppPngs.catIconDisinfection,
        logoPin: AppPngs.logoPin,
        logoMark: AppPngs.logoMark,
      );

  @override
  AppThemePngs copyWith({
    String? airConditioner,
    String? appliances,
    String? cleaning,
    String? defaultService,
    String? disinfection,
    String? doorsWindows,
    String? electrical,
    String? homeRepair,
    String? painting,
    String? plumbing,
    String? refrigerator,
    String? tiling,
    String? washingMachine,
    String? robot,
    String? robotFull,
    String? heroMaster,
    String? catPlumbing,
    String? catElectrical,
    String? catAppliances,
    String? catCleaning,
    String? catRepair,
    String? catDisinfection,
    String? catIconPlumbing,
    String? catIconElectrical,
    String? catIconAppliances,
    String? catIconCleaning,
    String? catIconRepair,
    String? catIconDisinfection,
    String? logoPin,
    String? logoMark,
  }) {
    return AppThemePngs(
      airConditioner: airConditioner ?? this.airConditioner,
      appliances: appliances ?? this.appliances,
      cleaning: cleaning ?? this.cleaning,
      defaultService: defaultService ?? this.defaultService,
      disinfection: disinfection ?? this.disinfection,
      doorsWindows: doorsWindows ?? this.doorsWindows,
      electrical: electrical ?? this.electrical,
      homeRepair: homeRepair ?? this.homeRepair,
      painting: painting ?? this.painting,
      plumbing: plumbing ?? this.plumbing,
      refrigerator: refrigerator ?? this.refrigerator,
      tiling: tiling ?? this.tiling,
      washingMachine: washingMachine ?? this.washingMachine,
      robot: robot ?? this.robot,
      robotFull: robotFull ?? this.robotFull,
      heroMaster: heroMaster ?? this.heroMaster,
      catPlumbing: catPlumbing ?? this.catPlumbing,
      catElectrical: catElectrical ?? this.catElectrical,
      catAppliances: catAppliances ?? this.catAppliances,
      catCleaning: catCleaning ?? this.catCleaning,
      catRepair: catRepair ?? this.catRepair,
      catDisinfection: catDisinfection ?? this.catDisinfection,
      catIconPlumbing: catIconPlumbing ?? this.catIconPlumbing,
      catIconElectrical: catIconElectrical ?? this.catIconElectrical,
      catIconAppliances: catIconAppliances ?? this.catIconAppliances,
      catIconCleaning: catIconCleaning ?? this.catIconCleaning,
      catIconRepair: catIconRepair ?? this.catIconRepair,
      catIconDisinfection: catIconDisinfection ?? this.catIconDisinfection,
      logoPin: logoPin ?? this.logoPin,
      logoMark: logoMark ?? this.logoMark,
    );
  }

  @override
  AppThemePngs lerp(covariant ThemeExtension<AppThemePngs>? other, double t) =>
      t < 0.5 ? this : (other is AppThemePngs ? other : this);
}
