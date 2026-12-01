import '../../../../src.dart';

/// Xizmat rasmi galereyasi (dizayn 2.3 / 2.8): surish, "🖼 1 / 5" belgisi va
/// nuqtalar. Bosilsa — to'liq ekran (2.9).
class ServiceGallery extends StatefulWidget {
  final ServiceEntity service;

  const ServiceGallery({super.key, required this.service});

  @override
  State<ServiceGallery> createState() => _ServiceGalleryState();
}

class _ServiceGalleryState extends State<ServiceGallery> {
  /// Ko'rinib turgan rasm.
  final _indexCubit = IndexCubit();
  int get _index => _indexCubit.state;

  @override
  void dispose() {
    _indexCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<IndexCubit, int>(
        bloc: _indexCubit,
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    const white = AppColors.cFFFFFF;
    final service = widget.service;
    final photos = service.gallery;
    final radius = context.radius.card;
    if (photos.length < 2) {
      return GestureDetector(
        onTap: photos.isEmpty ? null : () => _open(context, photos),
        child: ServiceImage(service: service, borderRadius: radius),
      );
    }
    return ClipRRect(
      borderRadius: radius,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            itemCount: photos.length,
            onPageChanged: _indexCubit.set,
            itemBuilder: (_, i) => GestureDetector(
              onTap: () => _open(context, photos),
              child: AppPhoto(photos[i]),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 14,
            child: IgnorePointer(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < photos.length; i++) ...[
                    if (i > 0) const SizedBox(width: 5),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: i == _index ? 16 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == _index ? white : white.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Positioned(
            right: 10,
            bottom: 10,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.c000000.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppSvgIcon(context.appSvgs.image, size: 12, color: white),
                    const SizedBox(width: 4),
                    Text(
                      '${_index + 1} / ${photos.length}',
                      style: const TextStyle(
                        fontSize: 11,
                        height: 13 / 11,
                        fontWeight: FontWeight.w700,
                        color: white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context, List<String> photos) {
    final s = context.s;
    final service = widget.service;
    final master = service.provider?.fullName;
    PhotoViewerPage.open(
      context,
      photos: photos,
      initialIndex: _index,
      title: service.titleOf(context.lang),
      subtitle: master == null ? s.servicePhotos : '$master · ${s.servicePhotos}',
    );
  }
}
