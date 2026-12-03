import 'package:flutter/rendering.dart' show RenderEditable, HitTestResult;

import '../../../../src.dart';

/// Butun ilova bo'ylab: matn maydoni fokusda turganda ekranning boshqa
/// joyiga bosilsa klaviatura yopiladi (iOS'da tizim buni o'zi qilmaydi).
///
/// Matn maydonining o'ziga (tozalash ✕ va boshqa bezaklari bilan) va
/// [TextFieldTapRegion] ichidagi tugmalarga (masalan chatdagi "Yuborish")
/// bosilganda klaviatura yopilmaydi. `main.dart` da `MaterialApp.builder`
/// ichida — sahifalar, oynalar (bottom sheet) va dialoglarning hammasiga
/// ta'sir qiladi.
class KeyboardDismisser extends StatelessWidget {
  final Widget child;

  const KeyboardDismisser({super.key, required this.child});

  static void _onPointerDown(PointerDownEvent event) {
    final focus = FocusManager.instance.primaryFocus;
    final focusContext = focus?.context;
    if (focus == null || focusContext == null) return;
    // Faqat matn maydoni fokusda bo'lsa (boshqa fokuslarga tegilmaydi).
    if (focusContext.widget is! EditableText &&
        focusContext.findAncestorStateOfType<EditableTextState>() == null) {
      return;
    }
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(result, event.position, event.viewId);
    for (final entry in result.path) {
      final target = entry.target;
      if (target is RenderEditable) return;
      if (target is RenderTapRegion && target.groupId == EditableText) return;
    }
    focus.unfocus();
  }

  @override
  Widget build(BuildContext context) => Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: _onPointerDown,
        child: child,
      );
}
