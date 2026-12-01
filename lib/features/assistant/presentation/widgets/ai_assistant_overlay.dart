import 'dart:math' as math;

import 'package:flutter/services.dart';

import '../../../../src.dart';

/// Butun ekran ustida suzib turadigan AI yordamchi tugmasi (🤖).
///
/// * Bosilsa — AI chat ochiladi.
/// * Barmoq bilan darhol suriladi (WhatsApp'dagi video oynachasi kabi) —
///   qo'yib yuborilganda eng yaqin chetga (chap yoki o'ng) silliq yopishadi;
///   tez "otilsa" — otilgan tomonga boradi.
/// * Surish paytida ekranning eng pastida ✕ paydo bo'ladi, qo'yib
///   yuborilganda yana yo'qoladi. Tugma ✕ ustiga olib borilib qo'yib
///   yuborilsa — yordamchi o'chiriladi (Profil → "AI yordamchi" o'chirilgandek;
///   o'sha yerdan qayta yoqiladi).
class AiAssistantOverlay extends StatefulWidget {
  /// Figma v10: tugma faqat Bosh sahifa, Xizmatlar va Profil sahifalarida
  /// ko'rinadi — boshqa sahifalarda `false` beriladi (joyi esda qoladi).
  final bool enabled;

  const AiAssistantOverlay({super.key, this.enabled = true});

  @override
  State<AiAssistantOverlay> createState() => _AiAssistantOverlayState();
}

class _AiAssistantOverlayState extends State<AiAssistantOverlay> {
  /// Figma v10 (`3D/robot_full`, 64×87): doira fonisiz, boshdan-oyoq robot.
  static const double _w = 64;
  static const double _h = 87;
  static const double _margin = 10;
  static const double _targetSize = 62;
  static const double _targetBottomGap = 18;
  static const double _hitRadius = 58;

  /// Sudrash holati va tugma joyi.
  final _drag = AssistantDragCubit();

  /// Tugma joyi ekran o'lchamiga nisbatan (0..1) saqlanadi — burilish
  /// (orientation) yoki klaviatura ochilganda ham joyida qoladi.
  /// `null` — standart joy (o'ng tomonda, pastki menyudan yuqoriroq).
  Offset? get _relative => _drag.state.relative;

  bool get _dragging => _drag.state.dragging;
  bool get _overTarget => _drag.state.overTarget;
  Offset get _grabOffset => _drag.state.grabOffset;

  /// Sudrash paytidagi aniq joy (piksel).
  Offset get _dragPosition => _drag.state.dragPosition;

  @override
  void dispose() {
    _drag.close();
    super.dispose();
  }

  EdgeInsets _safe(BuildContext context) => MediaQuery.paddingOf(context);

  /// Tugma joylashishi mumkin bo'lgan maydon (status bar va pastki chiziqdan tashqari).
  Rect _bounds(Size area, EdgeInsets safe) => Rect.fromLTRB(
        _margin,
        safe.top + _margin,
        math.max(_margin, area.width - _w - _margin),
        math.max(safe.top + _margin, area.height - safe.bottom - _h - _margin),
      );

  Offset _clamp(Offset p, Rect b) => Offset(
        p.dx.clamp(b.left, b.right),
        p.dy.clamp(b.top, b.bottom),
      );

  Offset _positionOf(Size area, EdgeInsets safe) {
    final b = _bounds(area, safe);
    final rel = _relative;
    if (rel == null) {
      // Standart: o'ng tomonda, pastki menyudan ~170px yuqorida.
      return _clamp(Offset(b.right, area.height - safe.bottom - 170), b);
    }
    return _clamp(Offset(rel.dx * area.width, rel.dy * area.height), b);
  }

  Offset _targetCenter(Size area, EdgeInsets safe) => Offset(
        area.width / 2,
        area.height - safe.bottom - _targetBottomGap - _targetSize / 2,
      );

  RenderBox? get _box {
    final box = context.findRenderObject();
    return box is RenderBox ? box : null;
  }

  void _onPanStart(DragStartDetails d, Size area, EdgeInsets safe) {
    HapticFeedback.mediumImpact();
    _drag.start(grabOffset: d.localPosition, position: _positionOf(area, safe));
  }

  void _onPanUpdate(DragUpdateDetails d, Size area, EdgeInsets safe) {
    final box = _box;
    if (box == null || !_dragging) return;
    final local = box.globalToLocal(d.globalPosition);
    final next = _clamp(local - _grabOffset, _bounds(area, safe));
    final center = next + const Offset(_w / 2, _h / 2);
    final over = (center - _targetCenter(area, safe)).distance < _hitRadius;
    if (over && !_overTarget) HapticFeedback.selectionClick();
    _drag.move(position: next, overTarget: over);
  }

  void _onPanEnd(DragEndDetails d, Size area, EdgeInsets safe) {
    if (!_dragging) return;
    if (_overTarget) {
      // ✕ ustida qo'yib yuborildi — yordamchi o'chiriladi (Profil'dagi
      // "AI yordamchi" o'chirilgandek).
      HapticFeedback.heavyImpact();
      context
          .read<AssistantVisibilityBloc>()
          .add(const AssistantVisibilityChanged(false));
      AppToast.info(context, context.s.aiHidden);
      _drag.hidden(); // qayta yoqilganda standart joyda chiqadi
      return;
    }
    // WhatsApp kabi: eng yaqin chetga yopishadi; tez otilsa — o'sha tomonga.
    final b = _bounds(area, safe);
    final vx = d.velocity.pixelsPerSecond.dx;
    final vy = d.velocity.pixelsPerSecond.dy;
    final centerX = _dragPosition.dx + _w / 2;
    final toRight = vx.abs() > 700 ? vx > 0 : centerX > area.width / 2;
    // Vertikal otishni biroz davom ettiramiz (0.12 s inersiya).
    final y = (_dragPosition.dy + vy * 0.12).clamp(b.top, b.bottom);
    final snapped = Offset(toRight ? b.right : b.left, y);
    _drag.drop(Offset(snapped.dx / area.width, snapped.dy / area.height));
  }

  void _onPanCancel() {
    if (!_dragging) return;
    _drag.cancel();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<AssistantDragCubit, AssistantDragState>(
        bloc: _drag,
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    return BlocBuilder<AssistantVisibilityBloc, AssistantVisibilityState>(
      builder: (context, visibility) {
        if (!widget.enabled || !visibility.loaded || !visibility.visible) {
          return const SizedBox.shrink();
        }
        return LayoutBuilder(
          builder: (context, constraints) {
            final area = Size(constraints.maxWidth, constraints.maxHeight);
            final safe = _safe(context);
            final position = _dragging ? _dragPosition : _positionOf(area, safe);
            final target = _targetCenter(area, safe);

            return Stack(
              children: [
                // Sudrash paytida ekran pastini biroz qoraytiramiz — ✕ ko'rinadi.
                if (_dragging)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.6, 1],
                            colors: [
                              context.color.shadow.withValues(alpha: 0),
                              context.color.shadow.withValues(alpha: 0.35),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                // ✕ — faqat bosib turgan paytda.
                if (_dragging)
                  Positioned(
                    left: target.dx - _targetSize / 2,
                    top: target.dy - _targetSize / 2,
                    child: IgnorePointer(
                      child: _CloseTarget(size: _targetSize, active: _overTarget),
                    ),
                  ),
                AnimatedPositioned(
                  duration: _dragging
                      ? Duration.zero
                      : const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  left: position.dx,
                  top: position.dy,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => AssistantChatSheet.show(context),
                    // Bosib darhol suriladi (uzoq bosish shart emas).
                    onPanStart: (d) => _onPanStart(d, area, safe),
                    onPanUpdate: (d) => _onPanUpdate(d, area, safe),
                    onPanEnd: (d) => _onPanEnd(d, area, safe),
                    onPanCancel: _onPanCancel,
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 150),
                      scale: _dragging ? (_overTarget ? 0.75 : 1.12) : 1,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 150),
                        opacity: _overTarget ? 0.6 : 1,
                        child: const _FloatingRobot(width: _w, height: _h),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

/// Suzuvchi AI tugmasi (Figma v10): qo'l silkitayotgan to'liq robot va
/// oyog'i ostidagi yumshoq soya.
class _FloatingRobot extends StatelessWidget {
  final double width;
  final double height;

  const _FloatingRobot({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    // Alohida qatlam: ostidagi sahifa scroll qilinganda robot qayta chizilmaydi.
    return RepaintBoundary(
      child: SizedBox(
      width: width,
      height: height + 6,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            left: 12,
            right: 12,
            bottom: 0,
            height: 8,
            // Yumshoq soya — blur o'rniga radial gradient (blur har kadrda
            // qayta hisoblanib, sahifa scroll'ini qotirardi).
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.elliptical(40, 6)),
                gradient: RadialGradient(
                  radius: 0.5,
                  colors: [
                    AppColors.c111827.withValues(alpha: 0.24),
                    AppColors.c111827.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Image.asset(
            context.appPngs.robotFull,
            width: width,
            height: height,
            fit: BoxFit.contain,
          ),
        ],
      ),
      ),
    );
  }
}

/// AI yordamchi avatari (🤖 3D boshi) — chat sarlavhasi va xabarlarda.
class AssistantAvatar extends StatelessWidget {
  final double size;
  final bool showOnline;

  const AssistantAvatar({super.key, this.size = 60, this.showOnline = true});

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            padding: EdgeInsets.all(size * 0.14),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.surface,
              border: Border.all(color: colors.primary, width: 2),
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Image.asset(context.appPngs.robot, fit: BoxFit.contain),
          ),
          if (showOnline)
            Positioned(
              right: size * 0.02,
              bottom: size * 0.04,
              child: Container(
                width: size * 0.22,
                height: size * 0.22,
                decoration: BoxDecoration(
                  color: colors.success,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.surface, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CloseTarget extends StatelessWidget {
  final double size;
  final bool active;

  const _CloseTarget({required this.size, required this.active});

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutBack,
      builder: (context, appear, child) => Transform.scale(
        scale: appear * (active ? 1.2 : 1),
        child: child,
      ),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active ? colors.danger : colors.shadow.withValues(alpha: 0.6),
          border: Border.all(color: colors.onPrimary, width: 2),
        ),
        child: AppSvgIcon(context.appSvgs.close, color: colors.onPrimary, size: 26),
      ),
    );
  }
}
