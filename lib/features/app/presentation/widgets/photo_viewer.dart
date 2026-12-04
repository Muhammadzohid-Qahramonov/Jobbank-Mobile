import 'package:flutter/services.dart';

import '../../../../src.dart';

/// Rasm: `assets/...` (statik), `http...`, qurilmadagi fayl yoki server yo'li
/// (`uploads/...` → [ApiConst.imageUrl]).
class AppPhoto extends StatelessWidget {
  final String path;
  final BoxFit fit;

  /// Qurilmadagi fayl uchun xotirani tejash (kichik muqovalar).
  final int? cacheWidth;

  const AppPhoto(this.path, {super.key, this.fit = BoxFit.cover, this.cacheWidth});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    Widget fallback() => ColoredBox(
          color: c.surfaceSecondary,
          child: Center(child: AppSvgIcon(context.appSvgs.image, size: 22, color: c.hint)),
        );
    if (path.startsWith('assets/')) {
      return Image.asset(path, fit: fit, errorBuilder: (_, __, ___) => fallback());
    }
    if (path.startsWith('/') || path.startsWith('file:')) {
      return Image.file(
        File(path.replaceFirst('file://', '')),
        fit: fit,
        cacheWidth: cacheWidth,
        errorBuilder: (_, __, ___) => fallback(),
      );
    }
    final url = path.startsWith('http') ? path : ApiConst.imageUrl(path);
    if (url.isEmpty) return fallback();
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      // Kichik ko'rinishlar (portfoliyo, baholash, pastki qator) — so'ralgan
      // kenglikda dekodlanadi; aks holda 4000 px rasm xotiraga to'liq tushardi.
      memCacheWidth: cacheWidth,
      placeholder: (_, __) => ColoredBox(color: c.surfaceSecondary),
      errorWidget: (_, __, ___) => fallback(),
    );
  }
}

/// To'liq ekranli rasm ko'rish oynasidagi sharh ma'lumoti (dizayn 2.10).
class PhotoViewerReview {
  final String authorName;
  final int rating;
  final String timeAgo;
  final String text;
  final String? serviceTitle;

  const PhotoViewerReview({
    required this.authorName,
    required this.rating,
    required this.timeAgo,
    required this.text,
    this.serviceTitle,
  });
}

/// Rasmlarni to'liq ekranda ko'rish (dizayn 2.9 — xizmat rasmlari,
/// 2.10 — sharh rasmlari): "2 / 5", surish, ‹ › tugmalar, kichik rasmlar.
class PhotoViewerPage extends StatefulWidget {
  final List<String> photos;
  final int initialIndex;

  /// Pastdagi sarlavha (2.9): "Ariston suv isitgichini o'rnatish".
  final String? title;

  /// "Akmal Karimov · xizmat rasmlari".
  final String? subtitle;

  /// Sharh kartasi (2.10) — [title] o'rniga.
  final PhotoViewerReview? review;

  const PhotoViewerPage({
    super.key,
    required this.photos,
    this.initialIndex = 0,
    this.title,
    this.subtitle,
    this.review,
  });

  static Future<void> open(
    BuildContext context, {
    required List<String> photos,
    int initialIndex = 0,
    String? title,
    String? subtitle,
    PhotoViewerReview? review,
  }) {
    if (photos.isEmpty) return Future.value();
    return Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        opaque: true,
        transitionDuration: const Duration(milliseconds: 220),
        reverseTransitionDuration: const Duration(milliseconds: 180),
        pageBuilder: (_, __, ___) => PhotoViewerPage(
          photos: photos,
          initialIndex: initialIndex.clamp(0, photos.length - 1),
          title: title,
          subtitle: subtitle,
          review: review,
        ),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  State<PhotoViewerPage> createState() => _PhotoViewerPageState();
}

class _PhotoViewerPageState extends State<PhotoViewerPage> {
  static const _thumb = 54.0;
  static const _thumbGap = 8.0;

  /// Ko'rinib turgan rasm.
  late final _indexCubit = IndexCubit(widget.initialIndex);
  int get _index => _indexCubit.state;
  late final PageController _pages = PageController(initialPage: widget.initialIndex);
  final _thumbs = ScrollController();

  @override
  void dispose() {
    _indexCubit.close();
    _pages.dispose();
    _thumbs.dispose();
    super.dispose();
  }

  void _go(int index) {
    if (index < 0 || index >= widget.photos.length) return;
    _pages.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  void _onPage(int index) {
    _indexCubit.set(index);
    if (!_thumbs.hasClients) return;
    final target = (index * (_thumb + _thumbGap)) -
        (_thumbs.position.viewportDimension - _thumb) / 2;
    _thumbs.animateTo(
      target.clamp(0, _thumbs.position.maxScrollExtent),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<IndexCubit, int>(
        bloc: _indexCubit,
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    const white = AppColors.cFFFFFF;
    final photos = widget.photos;
    final padding = MediaQuery.paddingOf(context);

    Widget circle({
      required String icon,
      required double size,
      required double iconSize,
      required Color color,
      VoidCallback? onTap,
    }) =>
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: AppSvgIcon(icon, size: iconSize, color: white),
          ),
        );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.c05080D,
        body: Column(
          children: [
            SizedBox(height: padding.top + 8),
            // ---------- Yuqori panel: ✕ · "2 / 5" ----------
            SizedBox(
              height: 48,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    circle(
                      icon: context.appSvgs.closeSmall,
                      size: 40,
                      iconSize: 22,
                      color: white.withValues(alpha: 0.14),
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Text(
                        '${_index + 1} / ${photos.length}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
              ),
            ),
            // ---------- Rasm ----------
            Expanded(
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _pages,
                    itemCount: photos.length,
                    onPageChanged: _onPage,
                    itemBuilder: (_, i) => Center(
                      child: SizedBox(
                        width: double.infinity,
                        height: 420,
                        child: InteractiveViewer(
                          minScale: 1,
                          maxScale: 4,
                          child: AppPhoto(photos[i]),
                        ),
                      ),
                    ),
                  ),
                  if (_index > 0)
                    Positioned(
                      left: 12,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: circle(
                          icon: context.appSvgs.arrowLeft,
                          size: 36,
                          iconSize: 18,
                          color: AppColors.c000000.withValues(alpha: 0.40),
                          onTap: () => _go(_index - 1),
                        ),
                      ),
                    ),
                  if (_index < photos.length - 1)
                    Positioned(
                      right: 12,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: circle(
                          icon: context.appSvgs.arrowRight,
                          size: 36,
                          iconSize: 18,
                          color: AppColors.c000000.withValues(alpha: 0.40),
                          onTap: () => _go(_index + 1),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // ---------- Kichik rasmlar ----------
            if (photos.length > 1)
              SizedBox(
                height: _thumb,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final total = photos.length * _thumb + (photos.length - 1) * _thumbGap;
                    final side = total < constraints.maxWidth - 26
                        ? (constraints.maxWidth - total) / 2
                        : 13.0;
                    return ListView.separated(
                      controller: _thumbs,
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: side),
                      itemCount: photos.length,
                      separatorBuilder: (_, __) => const SizedBox(width: _thumbGap),
                      itemBuilder: (_, i) {
                        final selected = i == _index;
                        return GestureDetector(
                          onTap: () => _go(i),
                          child: Opacity(
                            opacity: selected ? 1 : 0.55,
                            child: Container(
                              width: _thumb,
                              height: _thumb,
                              foregroundDecoration: selected
                                  ? BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: white, width: 2.5),
                                    )
                                  : null,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: AppPhoto(photos[i], cacheWidth: 160),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            // ---------- Sarlavha yoki sharh ----------
            Padding(
              padding: EdgeInsets.fromLTRB(16, 30, 16, padding.bottom + 24),
              child: widget.review != null
                  ? _ReviewCard(review: widget.review!)
                  : Column(
                      children: [
                        if (widget.title != null)
                          Text(
                            widget.title!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: white,
                            ),
                          ),
                        if (widget.subtitle != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            widget.subtitle!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: white.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final PhotoViewerReview review;

  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    const white = AppColors.cFFFFFF;
    final c = context.color;
    final name = review.authorName.trim();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: white.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  name.isEmpty ? '?' : name[0].toUpperCase(),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: white),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: white),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      for (var i = 0; i < 5; i++) ...[
                        if (i > 0) const SizedBox(width: 2),
                        AppSvgIcon(
                          context.appSvgs.starBold,
                          size: 12,
                          color: i < review.rating
                              ? c.warning
                              : white.withValues(alpha: 0.25),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  '· ${review.timeAgo}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: white.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ],
          ),
          if (review.text.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              review.text,
              style: TextStyle(fontSize: 13, color: white.withValues(alpha: 0.85)),
            ),
          ],
          if ((review.serviceTitle ?? '').isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              review.serviceTitle!,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: white.withValues(alpha: 0.55),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Sharhdagi rasmlar qatori (dizayn 2.5 / 2.8): 72×72, ko'pi bilan 4 ta,
/// oxirgisida "+2". Bosilsa — to'liq ekran (2.10).
class ReviewPhotosRow extends StatelessWidget {
  final List<String> photos;
  final ValueChanged<int> onTap;

  const ReviewPhotosRow({super.key, required this.photos, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const max = 4;
    final shown = photos.take(max).toList();
    final more = photos.length - max;
    return Row(
      children: [
        for (var i = 0; i < shown.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          GestureDetector(
            onTap: () => onTap(i),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 72,
                height: 72,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppPhoto(shown[i], cacheWidth: 216),
                    if (i == max - 1 && more > 0) ...[
                      ColoredBox(color: AppColors.c000000.withValues(alpha: 0.5)),
                      Center(
                        child: Text(
                          '+$more',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.cFFFFFF,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
