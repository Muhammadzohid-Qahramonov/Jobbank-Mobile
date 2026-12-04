import '../../../../src.dart';

/// Yuklanish holati uchun shimmer (skeletonizer). Ikki xil ishlatiladi:
///
/// 1. Haqiqiy widget + namunaviy ma'lumot — shakli aynan sahifadagidek:
///    ```dart
///    AppSkeleton(child: ServiceGridCard(service: SkeletonData.service))
///    ```
/// 2. [SkeletonBox] / [SkeletonLine] bilan qo'lda chizilgan joylashuv
///    ([AppSkeleton.zone]).
class AppSkeleton extends StatelessWidget {
  final Widget child;
  final bool _zone;

  const AppSkeleton({super.key, required this.child}) : _zone = false;

  /// Faqat `Bone` (SkeletonBox, SkeletonLine) lar shimmer bo'ladi.
  const AppSkeleton.zone({super.key, required this.child}) : _zone = true;

  static PaintingEffect effectOf(BuildContext context) {
    final dark = context.isDarkMode;
    return ShimmerEffect(
      baseColor: dark ? AppColors.c253149 : AppColors.cF3F4F6,
      highlightColor: dark ? AppColors.c334360 : AppColors.cFFFFFF,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  Widget build(BuildContext context) {
    final effect = effectOf(context);
    if (_zone) return Skeletonizer.zone(effect: effect, child: child);
    return Skeletonizer(
      effect: effect,
      ignoreContainers: false,
      containersColor: context.color.surface,
      child: child,
    );
  }
}

/// To'rtburchak/yumaloq bo'sh joy (shimmer).
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const SkeletonBox({super.key, this.width, required this.height, this.radius = 12});

  @override
  Widget build(BuildContext context) {
    return Bone(
      width: width,
      height: height,
      borderRadius: BorderRadius.circular(radius),
    );
  }
}

/// Doira (avatar).
class SkeletonCircle extends StatelessWidget {
  final double size;

  const SkeletonCircle({super.key, required this.size});

  @override
  Widget build(BuildContext context) => Bone.circle(size: size);
}

/// Matn qatori.
class SkeletonLine extends StatelessWidget {
  final double? width;
  final double height;

  const SkeletonLine({super.key, this.width, this.height = 12});

  @override
  Widget build(BuildContext context) => SkeletonBox(width: width, height: height, radius: 6);
}

/// Oq karta ichida skeleton (chegara bilan) — ro'yxat elementlari uchun.
class SkeletonCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const SkeletonCard({super.key, required this.child, this.padding = const EdgeInsets.all(14)});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: context.radius.card,
        border: Border.all(color: c.border),
      ),
      child: child,
    );
  }
}

/// Avatar + ikki qator (chatlar, bildirishnomalar, sharhlar) — umumiy satr.
class SkeletonListTile extends StatelessWidget {
  final double avatar;
  final bool card;

  const SkeletonListTile({super.key, this.avatar = 44, this.card = true});

  @override
  Widget build(BuildContext context) {
    final row = Row(
      children: [
        SkeletonCircle(size: avatar),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonLine(width: 140, height: 14),
              SizedBox(height: 8),
              SkeletonLine(height: 12),
              SizedBox(height: 6),
              SkeletonLine(width: 180, height: 12),
            ],
          ),
        ),
      ],
    );
    return card ? SkeletonCard(child: row) : row;
  }
}

/// Ro'yxat ko'rinishidagi skeleton: [count] ta [item].
class SkeletonList extends StatelessWidget {
  final int count;
  final Widget item;
  final EdgeInsetsGeometry padding;
  final double gap;

  const SkeletonList({
    super.key,
    required this.item,
    this.count = 4,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 16),
    this.gap = 12,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: padding,
      itemCount: count,
      separatorBuilder: (_, __) => SizedBox(height: gap),
      itemBuilder: (_, __) => item,
    );
  }
}

/// Figma "10 · Yuklanish holatlari" uslubidagi shimmer: skeleton ustidan
/// diagonal oq yorug'lik chizig'i sirpanib o'tadi (yorug' — 45%, tungi — 8%).
///
/// Har doim mavjud kenglikni to'liq egallaydi (Scaffold body bo'sh
/// cheklov bersa ham). Balandlik cheklangan bo'lsa — butun joyni egallaydi,
/// sig'magan qismi kesiladi; ro'yxat ichida — o'z balandligida.
class FigmaShimmer extends StatefulWidget {
  final Widget child;

  const FigmaShimmer({super.key, required this.child});

  @override
  State<FigmaShimmer> createState() => _FigmaShimmerState();
}

class _FigmaShimmerState extends State<FigmaShimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alpha = context.isDarkMode ? 0.08 : 0.45;
    return LayoutBuilder(
      builder: (context, constraints) {
        final bounded = constraints.hasBoundedHeight;
        return SizedBox(
          width: constraints.maxWidth,
          height: bounded ? constraints.maxHeight : null,
          child: ClipRect(
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                if (bounded)
                  SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: widget.child,
                  )
                else
                  widget.child,
                // Faqat yaltirash qatlami har kadrda chiziladi, ostidagi
                // skelet shakllari qayta chizilmaydi.
                Positioned.fill(
                  child: IgnorePointer(
                    child: RepaintBoundary(
                      child: AnimatedBuilder(
                      animation: _ctrl,
                      builder: (context, _) => DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            // Figma: (-0.06, 0.26) → (1.09, 0.83) yo'nalishi.
                            begin: const Alignment(-1.11, -0.49),
                            end: const Alignment(1.17, 0.66),
                            stops: const [0.35, 0.5, 0.65],
                            colors: [
                              AppColors.cFFFFFF.withValues(alpha: 0),
                              AppColors.cFFFFFF.withValues(alpha: alpha),
                              AppColors.cFFFFFF.withValues(alpha: 0),
                            ],
                            transform: _SlideGradient(_ctrl.value),
                          ),
                        ),
                      ),
                    ),
                  ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Gradientni chapdan o'ngga siljitadi (0 → 1).
class _SlideGradient extends GradientTransform {
  final double t;

  const _SlideGradient(this.t);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * (t * 2.4 - 1.2), 0, 0);
}
