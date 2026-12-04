import 'package:flutter/services.dart';

/// Yangi bildirishnoma / xabar kelganda kichik tebranish.
///
/// Bitta hodisa bir nechta yo'ldan kelishi mumkin (push, real vaqt, ochiq
/// chat) — 1,5 soniya ichidagi takrorlar e'tiborsiz qoldiriladi, telefon
/// faqat bir marta "chertadi".
abstract final class AppHaptics {
  static DateTime? _last;

  static void notify() {
    final now = DateTime.now();
    final last = _last;
    if (last != null && now.difference(last) < const Duration(milliseconds: 1500)) return;
    _last = now;
    HapticFeedback.mediumImpact();
  }
}
