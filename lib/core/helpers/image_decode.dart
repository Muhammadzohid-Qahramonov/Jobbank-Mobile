import 'dart:math' as math;

import '../../src.dart';

/// Rasmni ko'rsatiladigan o'lchamga yaqin dekodlash uchun kenglik (px).
///
/// Serverdagi rasmlar ko'pincha 2000–4000 px; ular kichik kartada to'liq
/// o'lchamda dekodlansa, scroll paytida har kadrda katta tekstura
/// kichraytirib chiziladi va ekran qotadi. `BoxFit.cover` da rasm kattaroq
/// tomoni bo'yicha to'ldirgani uchun kattaroq tomon olinadi (×1.5 zaxira bilan).
int? imageDecodeWidth(
  BuildContext context, {
  BoxConstraints? constraints,
  double? width,
  double? height,
}) {
  final w = width ?? (constraints != null && constraints.maxWidth.isFinite ? constraints.maxWidth : null);
  final h = height ?? (constraints != null && constraints.maxHeight.isFinite ? constraints.maxHeight : null);
  final side = math.max(w ?? 0, h ?? 0);
  if (side <= 0) return null;
  final dpr = MediaQuery.devicePixelRatioOf(context);
  return (side * dpr * 1.5).clamp(64, 1600).round();
}

/// Avatar (doira) uchun: rasm [size] ga mos o'lchamda dekodlanadi.
ImageProvider avatarImage(BuildContext context, ImageProvider provider, double size) {
  final width = imageDecodeWidth(context, width: size, height: size);
  return width == null ? provider : ResizeImage(provider, width: width);
}
