import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

/// Qurilma kuchiga qarab "yengil" rejim.
///
/// Liquid glass (shader linzali pastki menyu) va fonni xiralashtirish
/// (BackdropFilter) har kadrda GPU'da qayta hisoblanadi. Android
/// emulyatorida GPU ko'pincha dasturiy (SwiftShader) — ekran butunlay qotib
/// qoladi; kuchsiz telefonlarda ham sekinlashadi. Yengil rejimda:
/// * pastki menyu — statik shisha (linza animatsiyasisiz);
/// * xiralashtirish o'chadi, shisha o'rniga zichroq yarim shaffof rang.
abstract final class DevicePerf {
  /// `true` — Android emulyatori yoki kam xotirali (≤ 3 GB) Android telefon.
  static bool lite = false;

  static Future<void> init() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      final info = await DeviceInfoPlugin().androidInfo;
      final ram = info.physicalRamSize; // MB
      lite = !info.isPhysicalDevice || info.isLowRamDevice || (ram > 0 && ram <= 3072);
      if (kDebugMode) {
        debugPrint('[DevicePerf] emulator=${!info.isPhysicalDevice} lowRam=${info.isLowRamDevice} '
            'ram=${ram}MB → lite=$lite');
      }
    } catch (_) {
      lite = false;
    }
  }
}
