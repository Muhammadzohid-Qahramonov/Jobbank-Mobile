import 'package:flutter/gestures.dart';

import '../../src.dart';

/// Bosilganda bolasini biroz kichraytiradigan effekt (tugmalar, tablar,
/// chiplar, pastki menyu).
///
/// Bosishni o'zi ushlamaydi ([Listener]): ichidagi `InkWell` /
/// `GestureDetector` odatdagidek ishlaydi. Barmoq siljisa (scroll) effekt
/// bekor qilinadi. Tez bosishda ham ko'rinishi uchun kamida [_minPress]
/// davomida kichrayib turadi.
class Pressable extends StatefulWidget {
  final Widget child;

  /// `false` — effekt yo'q (o'chirilgan tugma, yuklanish).
  final bool enabled;

  /// Bosilgandagi o'lcham (1 — o'zgarmaydi).
  final double scale;

  const Pressable({
    super.key,
    required this.child,
    this.enabled = true,
    this.scale = 0.97,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  static const Duration _minPress = Duration(milliseconds: 90);

  bool _down = false;
  Offset? _start;
  DateTime? _downAt;
  int _seq = 0;

  void _press(PointerDownEvent event) {
    _start = event.position;
    _downAt = DateTime.now();
    _seq++;
    if (!_down) setState(() => _down = true);
  }

  Future<void> _release() async {
    if (!_down) return;
    final seq = _seq;
    final held = DateTime.now().difference(_downAt ?? DateTime.now());
    if (held < _minPress) await Future<void>.delayed(_minPress - held);
    // Shu orada yana bosilgan bo'lsa — o'sha bosish boshqaradi.
    if (!mounted || seq != _seq) return;
    setState(() => _down = false);
  }

  void _move(PointerMoveEvent event) {
    final start = _start;
    if (start != null && (event.position - start).distance > kTouchSlop) {
      _start = null;
      _release();
    }
  }

  @override
  void didUpdateWidget(covariant Pressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _down) _down = false;
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return Listener(
      onPointerDown: _press,
      onPointerMove: _move,
      onPointerUp: (_) => _release(),
      onPointerCancel: (_) => _release(),
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: _down ? const Duration(milliseconds: 90) : const Duration(milliseconds: 180),
        curve: _down ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}
