import 'dart:async';

import 'package:flutter/gestures.dart';

import '../../../../src.dart';

/// Bosilganda bolasini biroz kichraytiradigan effekt (tugmalar, tablar,
/// chiplar, pastki menyu).
///
/// Bosishni o'zi ushlamaydi ([Listener]): ichidagi `InkWell` /
/// `GestureDetector` odatdagidek ishlaydi.
///
/// Scroll'ga xalaqit bermasligi uchun (iOS'dagidek) effekt barmoq tekkan
/// zahoti emas, [_pressDelay] dan keyin ko'rinadi; shu orada barmoq siljisa
/// (scroll) — effekt umuman bo'lmaydi. Tez bosishda (tap) ham qisqa
/// ko'rinadi.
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
  static const Duration _pressDelay = Duration(milliseconds: 60);
  static const Duration _minPress = Duration(milliseconds: 90);

  /// Bosilish effekti ko'rinib turibdi.
  final _pressed = PressCubit();
  bool get _down => _pressed.state;
  Offset? _start;
  DateTime? _downAt;
  Timer? _delay;
  int _seq = 0;

  void _show() {
    _downAt = DateTime.now();
    if (mounted) _pressed.set(true);
  }

  void _press(PointerDownEvent event) {
    _start = event.position;
    _seq++;
    _delay?.cancel();
    _delay = Timer(_pressDelay, _show);
  }

  Future<void> _release() async {
    if (!_down) return;
    final seq = _seq;
    final held = DateTime.now().difference(_downAt ?? DateTime.now());
    if (held < _minPress) await Future<void>.delayed(_minPress - held);
    // Shu orada yana bosilgan bo'lsa — o'sha bosish boshqaradi.
    if (!mounted || seq != _seq) return;
    _pressed.set(false);
  }

  void _up(PointerUpEvent event) {
    // Tez bosish (kechikish tugamagan): effekt qisqa ko'rsatiladi.
    if (_delay?.isActive ?? false) {
      _delay!.cancel();
      if (_start != null) _show();
    }
    _start = null;
    _release();
  }

  void _cancel() {
    _delay?.cancel();
    _start = null;
    _release();
  }

  void _move(PointerMoveEvent event) {
    final start = _start;
    if (start != null && (event.position - start).distance > kTouchSlop) _cancel();
  }

  @override
  void didUpdateWidget(covariant Pressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) {
      _delay?.cancel();
      _pressed.set(false);
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _pressed.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return BlocBuilder<PressCubit, bool>(
      bloc: _pressed,
      builder: (context, down) => _build(down),
    );
  }

  Widget _build(bool down) {
    return Listener(
      onPointerDown: _press,
      onPointerMove: _move,
      onPointerUp: _up,
      onPointerCancel: (_) => _cancel(),
      child: AnimatedScale(
        scale: down ? widget.scale : 1,
        duration: down ? const Duration(milliseconds: 90) : const Duration(milliseconds: 180),
        curve: down ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}
