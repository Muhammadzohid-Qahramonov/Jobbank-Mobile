import 'package:yandex_mapkit/yandex_mapkit.dart' as ym;

import '../../../../src.dart';

/// Yandex xaritasi kamerasini kerakli joyga ishonchli surish.
///
/// Xarita sahifa ochilish animatsiyasi paytida (hali o'lchami yo'q holatda)
/// yaratilsa, `onMapCreated` dagi birinchi `moveCamera` e'tiborsiz qoladi va
/// xarita butun dunyoni ko'rsatib turadi. Shu sababli kamera joyiga
/// kelganini tekshirib, kelmagan bo'lsa bir necha marta qayta suriladi.
///
/// [cancelled] `true` qaytarsa (masalan, foydalanuvchi xaritani o'zi
/// surgan bo'lsa) qayta urinish to'xtatiladi.
Future<void> moveMapCameraReliably(
  ym.YandexMapController controller,
  GeoPoint point,
  double zoom, {
  bool Function()? cancelled,
}) async {
  final target = ym.CameraPosition(
    target: ym.Point(latitude: point.latitude, longitude: point.longitude),
    zoom: zoom,
  );
  const delays = [0, 150, 300, 600, 1000, 1500];
  for (final ms in delays) {
    if (ms > 0) await Future<void>.delayed(Duration(milliseconds: ms));
    if (cancelled?.call() ?? false) return;
    try {
      await controller.moveCamera(ym.CameraUpdate.newCameraPosition(target));
      final now = await controller.getCameraPosition();
      final reached = (now.zoom - zoom).abs() < 0.5 &&
          (now.target.latitude - point.latitude).abs() < 0.001 &&
          (now.target.longitude - point.longitude).abs() < 0.001;
      if (reached) return;
    } catch (_) {
      // Xarita hali tayyor emas — keyingi urinish.
    }
  }
}
