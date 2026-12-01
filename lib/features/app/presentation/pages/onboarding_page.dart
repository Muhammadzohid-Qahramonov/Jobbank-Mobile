import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import '../../../../src.dart';

/// Tanishtiruv (Figma v13: 0.5–0.7) — 3 sahifa:
/// 1. "Uy xizmatlari bir joyda" — santexnik surati va xizmat chiplari;
/// 2. "Tekshirilgan va ishonchli mutaxassislar" — elektrik surati;
/// 3. "Tez, qulay va xavfsiz" — xarita, sekundomer va "Mutaxassis topildi!".
///
/// Tepada logo va "O'tkazib yuborish", rasm ostida ko'k "swoosh",
/// pastda nuqtalar va "Keyingi →" / "Boshlash →".
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const int _count = 3;
  final _pages = PageController();
  /// Ko'rinib turgan sahifa.
  final _indexCubit = IndexCubit();
  int get _index => _indexCubit.state;

  @override
  void dispose() {
    _indexCubit.close();
    _pages.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await sl<AppLaunchStore>().markOnboardingSeen();
    if (!mounted) return;
    context.go(AppRoutes.home);
  }

  void _next() {
    if (_index == _count - 1) {
      _finish();
    } else {
      _pages.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<IndexCubit, int>(
        bloc: _indexCubit,
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final dark = context.isDarkMode;
    final pageBg = dark ? c.background : c.surface;
    final last = _index == _count - 1;
    final texts = [
      (s.onbTitle1, s.onbText1),
      (s.onbTitle2, s.onbText2),
      (s.onbTitle3, s.onbText3),
    ];

    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final heroHeight = (width * 410 / 390)
                .clamp(240.0, math.max(240.0, constraints.maxHeight - 380));
            return Column(
              children: [
                // ---------- Logo va "O'tkazib yuborish" ----------
                SizedBox(
                  height: 60,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        SvgPicture.asset(context.appPngs.logoMark, width: 30, height: 30),
                        const SizedBox(width: 6),
                        Text(
                          AppConstants.appName,
                          style: TextStyle(
                            fontFamily: AppTextStyles.fontFamily,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _finish,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Text(
                              s.skip,
                              style: TextStyle(
                                fontFamily: AppTextStyles.fontFamily,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: _count,
                    onPageChanged: _indexCubit.set,
                    itemBuilder: (context, i) => Column(
                      children: [
                        SizedBox(
                          width: width,
                          height: heroHeight.toDouble(),
                          child: _Hero(index: i, background: pageBg),
                        ),
                        const SizedBox(height: 22),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            texts[i].$1,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: 28,
                              height: 34 / 28,
                              fontWeight: FontWeight.w700,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 30),
                          child: Text(
                            texts[i].$2,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: 15,
                              height: 22 / 15,
                              fontWeight: FontWeight.w400,
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _Dots(count: _count, index: _index),
                const SizedBox(height: 29),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _NextButton(label: last ? s.start : s.next, onTap: _next),
                ),
                SizedBox(height: math.max(20, MediaQuery.paddingOf(context).bottom)),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// "Keyingi →" — 56 px, r16, ko'k soya (Figma `Button/Keyingi`).
class _NextButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _NextButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    const radius = BorderRadius.all(Radius.circular(16));
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: AppColors.c2563EB.withValues(alpha: 0.30),
            blurRadius: 20,
            spreadRadius: -6,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: c.primary,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: SizedBox(
            height: 56,
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.cFFFFFF,
                  ),
                ),
                const SizedBox(width: 10),
                AppSvgIcon(context.appSvgs.arrowRight, size: 22, color: AppColors.cFFFFFF),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Nuqtalar: faol — 24×7 ko'k, qolganlari — 7×7 (Figma `Dots`).
class _Dots extends StatelessWidget {
  final int count;
  final int index;

  const _Dots({required this.count, required this.index});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: i == index ? 24 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: i == index ? c.primary : c.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ],
    );
  }
}

// ============================================================================
// Hero: 390×410 maket ekran kengligiga moslab chiziladi + to'lqin.
// ============================================================================

class _Hero extends StatelessWidget {
  final int index;
  final Color background;

  const _Hero({required this.index, required this.background});

  @override
  Widget build(BuildContext context) {
    final Widget content = switch (index) {
      0 => const _PhotoHero(
          photo: AppPngs.onbPlumber,
          chips: [
            _ChipData('💧', _ChipText.leak),
            _ChipData('🔧', _ChipText.pipe),
            _ChipData('🚿', _ChipText.plumbing),
          ],
        ),
      1 => const _PhotoHero(
          photo: AppPngs.onbElectrician,
          chips: [
            _ChipData('⚡', _ChipText.electric),
            _ChipData('💡', _ChipText.lighting),
            _ChipData('🔌', _ChipText.sockets),
          ],
        ),
      _ => const _FastHero(),
    };
    return Stack(
      fit: StackFit.expand,
      children: [
        // Maket 390×410 — kenglikka moslab kattalashtiriladi, ortig'i kesiladi.
        ClipRect(
          child: FittedBox(
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            child: SizedBox(width: 390, height: 410, child: content),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _WavePainter(background: background, dark: context.isDarkMode),
            ),
          ),
        ),
      ],
    );
  }
}

/// Rasm ostidagi "swoosh" (Figma v13 `Waves`):
/// * `WaveBlue` — chapdan pastga tushuvchi ko'k o'roq (gradient
///   #1D5EF0 → #3B82F6 → #7CB6FB → #A5CDFD), ustida oq `WaveHighlight`;
/// * `WaveWhite` — sahifa rangidagi kosa, o'ng chetda yuqoriga ko'tariladi.
///
/// Egri chiziqlar Figma eksportidan o'lchangan (xato < 0.6 pt), koordinatalar
/// hero (390×410) ga nisbatan.
class _WavePainter extends CustomPainter {
  final Color background;
  final bool dark;

  const _WavePainter({required this.background, required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 390;
    Offset p(double x, double y) => Offset(x * k, size.height - (410 - y) * k);

    // WaveBlue ning yuqori qirrasi (highlight shu bo'ylab).
    final top0 = p(0, 282);
    final top1 = p(90.7, 314.9);
    final top2 = p(171.8, 375.7);
    final top3 = p(270, 385.5);
    // WaveWhite ning yuqori qirrasi: chap bo'lak va o'ngdagi ko'tarilish.
    final w0 = p(0, 344.5);
    final w1 = p(89.1, 370.9);
    final w2 = p(177, 384.8);
    final w3 = p(270, 386.5);
    final r1 = p(317.9, 381.9);
    final r2 = p(382.7, 370.6);
    final r3 = p(390, 311);

    final blue = Path()
      ..moveTo(top0.dx, top0.dy)
      ..cubicTo(top1.dx, top1.dy, top2.dx, top2.dy, top3.dx, top3.dy)
      ..lineTo(w3.dx, w3.dy)
      ..cubicTo(w2.dx, w2.dy, w1.dx, w1.dy, w0.dx, w0.dy)
      ..close();
    canvas.drawPath(
      blue,
      Paint()
        ..shader = const LinearGradient(
          colors: [AppColors.c1D5EF0, AppColors.c3B82F6, AppColors.c7CB6FB, AppColors.cA5CDFD],
          stops: [0, 0.45, 0.80, 1],
        ).createShader(Rect.fromLTRB(0, top0.dy, top3.dx, w3.dy)),
    );

    final highlight = Path()
      ..moveTo(top0.dx, top0.dy)
      ..cubicTo(top1.dx, top1.dy, top2.dx, top2.dy, top3.dx, top3.dy);
    canvas.drawPath(
      highlight,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 * k
        ..strokeCap = StrokeCap.round
        ..color = AppColors.cFFFFFF.withValues(alpha: dark ? 0.50 : 0.95),
    );

    final bottom = size.height + 10 * k;
    final white = Path()
      ..moveTo(w0.dx, w0.dy)
      ..cubicTo(w1.dx, w1.dy, w2.dx, w2.dy, w3.dx, w3.dy)
      ..cubicTo(r1.dx, r1.dy, r2.dx, r2.dy, r3.dx, r3.dy)
      ..lineTo(size.width, bottom)
      ..lineTo(0, bottom)
      ..close();
    canvas.drawPath(white, Paint()..color = background);
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.background != background || old.dark != dark;
}

enum _ChipText { leak, pipe, plumbing, electric, lighting, sockets }

class _ChipData {
  final String emoji;
  final _ChipText text;

  const _ChipData(this.emoji, this.text);
}

/// 1–2-sahifa: to'liq fotosurat va o'ng tomonda 3 ta xizmat chipi.
class _PhotoHero extends StatelessWidget {
  final String photo;
  final List<_ChipData> chips;

  const _PhotoHero({required this.photo, required this.chips});

  String _label(BuildContext context, _ChipText t) {
    final s = context.s;
    return switch (t) {
      _ChipText.leak => s.onbChipLeak,
      _ChipText.pipe => s.onbChipPipe,
      _ChipText.plumbing => s.onbChipPlumbing,
      _ChipText.electric => s.onbChipElectric,
      _ChipText.lighting => s.onbChipLighting,
      _ChipText.sockets => s.onbChipSockets,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(photo, fit: BoxFit.cover),
        for (var i = 0; i < chips.length; i++)
          Positioned(
            right: 16,
            top: 40 + i * 62.0,
            child: _ServiceChip(emoji: chips[i].emoji, label: _label(context, chips[i].text)),
          ),
      ],
    );
  }
}

/// Oq (tunda to'q) chip: emoji + 13/600 matn (Figma `Chip`).
class _ServiceChip extends StatelessWidget {
  final String emoji;
  final String label;

  const _ServiceChip({required this.emoji, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final dark = context.isDarkMode;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
      decoration: BoxDecoration(
        color: (dark ? AppColors.c1E293B : AppColors.cFFFFFF).withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.c0F1A40.withValues(alpha: 0.14),
            blurRadius: 16,
            spreadRadius: -4,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 22,
            child: Text(emoji, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17)),
          ),
          const SizedBox(width: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 92),
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 13,
                height: 16 / 13,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 3-sahifa (Figma v13, 0.7): xaritali telefon, "5 daqiqada" sekundomer
/// (`Timer`) va "Mutaxassis topildi!" kartasi (kartalar ikkala mavzuda ham
/// yorug').
class _FastHero extends StatelessWidget {
  const _FastHero();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.cEAF2FF,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            left: -40,
            top: -20,
            width: 390,
            height: 488,
            child: Image.asset(AppPngs.onbPhone, fit: BoxFit.cover),
          ),
          const Positioned(left: 227, top: 8, width: 150, height: 158, child: _StopwatchTimer()),
          Positioned(
            left: 150,
            top: 223,
            width: 200,
            child: Transform.rotate(
              angle: -0.0698,
              child: const _FoundCard(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma `Timer` (150×158 maydon): xira ko'k nur, toj va yon tugmalar,
/// gradientli halqa, oq yuz, 12 ta belgi, "5" va "daqiqada".
class _StopwatchTimer extends StatelessWidget {
  const _StopwatchTimer();

  @override
  Widget build(BuildContext context) {
    const ink = AppColors.c0F2A6B;
    const buttonGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [AppColors.c60A5FA, AppColors.c1D4ED8],
    );

    Widget sideButton(double angle) => Transform.rotate(
          angle: angle,
          child: Container(
            width: 18,
            height: 10,
            decoration: BoxDecoration(
              gradient: buttonGradient,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Glow: 150 px doira, #3B82F6 35%, layer blur 24.
        Positioned(
          left: 0,
          top: 8,
          width: 150,
          height: 150,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.c3B82F6.withValues(alpha: 0.35),
              ),
            ),
          ),
        ),
        Positioned(
          left: 69,
          top: 10,
          width: 12,
          height: 14,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.c60A5FA, AppColors.c2563EB],
              ),
            ),
          ),
        ),
        Positioned(
          left: 58,
          top: 0,
          width: 34,
          height: 14,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              gradient: buttonGradient,
            ),
          ),
        ),
        Positioned(left: 22, top: 23, child: sideButton(-0.6981)),
        Positioned(left: 108, top: 23, child: sideButton(0.6981)),
        const Positioned(
          left: 11,
          top: 18,
          width: 128,
          height: 128,
          child: CustomPaint(painter: _StopwatchPainter()),
        ),
        const Positioned(
          left: 0,
          right: 0,
          top: 52,
          child: Text(
            '5',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 40,
              height: 49 / 40,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 98,
          child: Text(
            context.s.onbMinutes,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 12,
              height: 15 / 12,
              fontWeight: FontWeight.w600,
              color: ink,
            ),
          ),
        ),
      ],
    );
  }
}

/// Halqa (128) + yuz (100) + 12 ta belgi. Figma'dagi drop / inner
/// soyalar ham chiziladi.
class _StopwatchPainter extends CustomPainter {
  const _StopwatchPainter();

  /// Doira ichiga tushadigan ichki soya (Figma `INNER_SHADOW`).
  void _innerShadow(Canvas canvas, Rect circle, Color color, Offset offset, double blur) {
    final clip = Path()..addOval(circle);
    final outer = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(circle.inflate(blur * 3))
      ..addOval(circle.shift(offset));
    canvas
      ..save()
      ..clipPath(clip)
      ..drawPath(
        outer,
        Paint()
          ..color = color
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur / 2),
      )
      ..restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final ring = Rect.fromCircle(center: center, radius: 64);
    final face = Rect.fromCircle(center: center, radius: 50);

    // Ring: drop shadow #1C4DD9 35% (0, 10) b22.
    canvas.drawOval(
      ring.shift(const Offset(0, 10)),
      Paint()
        ..color = AppColors.c1C4DD9.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11),
    );
    canvas.drawOval(
      ring,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-0.72, -0.72),
          end: Alignment(0.72, 0.72),
          colors: [AppColors.c60A5FA, AppColors.c2563EB, AppColors.c1E40AF],
          stops: [0, 0.5, 1],
        ).createShader(ring),
    );
    _innerShadow(canvas, ring, AppColors.cFFFFFF.withValues(alpha: 0.35), const Offset(-3, -4), 6);

    // Face: oq → #EEF4FF, ichki hoshiya #BFDBFE 2, ichki soya.
    canvas.drawOval(
      face,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.cFFFFFF, AppColors.cEEF4FF],
        ).createShader(face),
    );
    _innerShadow(canvas, face, AppColors.c1A4099.withValues(alpha: 0.18), const Offset(0, 3), 6);
    canvas.drawOval(
      face.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.cBFDBFE,
    );

    // 12 ta belgi (radius 42): har 90° da 2×7 ko'k, qolganlari 4×4 och ko'k.
    for (var i = 0; i < 12; i++) {
      final major = i % 3 == 0;
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..rotate(i * math.pi / 6)
        ..translate(0, -42);
      final rect = major
          ? Rect.fromCenter(center: Offset.zero, width: 2, height: 7)
          : Rect.fromCenter(center: Offset.zero, width: 4, height: 4);
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(1)),
          Paint()..color = major ? AppColors.c2563EB : AppColors.c93C5FD,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_StopwatchPainter oldDelegate) => false;
}

/// "Mutaxassis topildi!" kartasi (200 px, r18) va o'ng yuqori burchakdagi
/// yashil `CheckBadge` (32, oq 3 px hoshiya).
class _FoundCard extends StatelessWidget {
  const _FoundCard();

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    const dark = AppColors.c111827;
    const grey = AppColors.c6B7280;
    TextStyle style(double size, FontWeight w, Color color) => TextStyle(
          fontFamily: AppTextStyles.fontFamily,
          fontSize: size,
          fontWeight: w,
          color: color,
        );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 200,
          padding: const EdgeInsets.fromLTRB(16, 14, 20, 14),
          decoration: BoxDecoration(
            color: AppColors.cFFFFFF,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColors.c172454.withValues(alpha: 0.18),
                blurRadius: 24,
                spreadRadius: -4,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                s.onbFound,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style(16, FontWeight.w700, dark),
              ),
              const SizedBox(height: 8),
              Text(s.onbFoundIn, style: style(13, FontWeight.w500, grey)),
              const SizedBox(height: 8),
              Row(
                children: [
                  ClipOval(
                    child: Image.asset(
                      AppPngs.onbPlumber,
                      width: 38,
                      height: 38,
                      fit: BoxFit.cover,
                      alignment: const Alignment(-0.3, -0.75),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('4.9', style: style(14, FontWeight.w700, dark)),
                  const SizedBox(width: 8),
                  const Text('⭐', style: TextStyle(fontSize: 14)),
                  const SizedBox(width: 8),
                  Text('(236)', style: style(13, FontWeight.w400, grey)),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          right: -10,
          top: -17,
          child: Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.cFFFFFF, width: 3),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.c4ADE80, AppColors.c16A34A],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.c17A34A.withValues(alpha: 0.35),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: AppSvgIcon(context.appSvgs.check, size: 17, color: AppColors.cFFFFFF),
          ),
        ),
      ],
    );
  }
}
