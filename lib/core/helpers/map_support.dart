import 'dart:io';

/// Yandex MapKit iOS simulyatorida Vulkan (MoltenVK) bilan chiziladi va
/// yangi simulyatorlarda (iOS 26+) `YMK_VulkanRenderer` oqimida yiqiladi
/// (SIGABRT). Haqiqiy iPhone'da Metal ishlatiladi — muammo yo'q.
///
/// Xarita simulyatorda ham ko'rsatiladi. Agar simulyator yana yiqilsa,
/// ilovani `--dart-define=SIM_MAP_OFF=true` bilan ishga tushiring — shunda
/// simulyatorda xarita o'rniga belgi chiqadi (qidiruv orqali tanlash ishlaydi).
abstract final class MapSupport {
  static final bool isIosSimulator =
      Platform.isIOS && Platform.environment.containsKey('SIMULATOR_DEVICE_NAME');

  static const bool _simMapOff = bool.fromEnvironment('SIM_MAP_OFF');

  /// Xarita chizilsa bo'ladimi.
  static bool get canRenderMap => !(_simMapOff && isIosSimulator);
}
