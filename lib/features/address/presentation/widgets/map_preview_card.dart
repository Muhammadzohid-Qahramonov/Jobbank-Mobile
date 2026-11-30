import 'package:yandex_mapkit/yandex_mapkit.dart' as ym;

import '../../../../src.dart';

/// Manzil formasidagi kichik xarita (dizayn 7.3): tanlangan nuqta Yandex
/// xaritasida ko'rsatiladi. Xarita bu yerda qimirlamaydi — bosilganda
/// [onTap] (xaritadan tanlash sahifasi) ochiladi.
class MapPreviewCard extends StatefulWidget {
  /// Tanlangan joy (yo'q bo'lsa — Toshkent markazi).
  final GeoPoint? point;
  final VoidCallback? onTap;
  final double height;

  const MapPreviewCard({super.key, this.point, this.onTap, this.height = 140});

  @override
  State<MapPreviewCard> createState() => _MapPreviewCardState();
}

class _MapPreviewCardState extends State<MapPreviewCard> {
  ym.YandexMapController? _controller;

  GeoPoint get _target => widget.point ?? GeoPoint.tashkent;

  Future<void> _move({bool animate = false}) async {
    final controller = _controller;
    if (controller == null) return;
    if (!animate) {
      // Birinchi ochilish: xarita tayyor bo'lguncha qayta uriniladi
      // (aks holda butun dunyo ko'rinib qoladi).
      await moveMapCameraReliably(controller, _target, widget.point == null ? 12 : 16);
      return;
    }
    await controller.moveCamera(
      ym.CameraUpdate.newCameraPosition(
        ym.CameraPosition(
          target: ym.Point(latitude: _target.latitude, longitude: _target.longitude),
          zoom: widget.point == null ? 12 : 16,
        ),
      ),
      animation: animate
          ? const ym.MapAnimation(type: ym.MapAnimationType.smooth, duration: 0.4)
          : null,
    );
  }

  @override
  void didUpdateWidget(covariant MapPreviewCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.point != widget.point) _move(animate: true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    return SizedBox(
      height: widget.height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Positioned.fill(
              child: !MapSupport.canRenderMap
                  ? const MapUnavailableView(compact: true)
                  : ym.YandexMap(
                nightModeEnabled: context.isDarkMode,
                mode2DEnabled: true,
                logoAlignment: const ym.MapAlignment(
                  horizontal: ym.HorizontalAlignment.left,
                  vertical: ym.VerticalAlignment.bottom,
                ),
                scrollGesturesEnabled: false,
                zoomGesturesEnabled: false,
                rotateGesturesEnabled: false,
                tiltGesturesEnabled: false,
                onMapCreated: (controller) {
                  _controller = controller;
                  _move();
                },
              ),
            ),
            // Pin (markazda)
            if (widget.point != null)
              Center(
                child: Transform.translate(
                  offset: const Offset(0, -14),
                  child: Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: colors.primary.withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: AppSvgIcon(context.appSvgs.location, size: 18, color: Colors.white),
                  ),
                ),
              ),
            // Butun karta bosiladigan (xarita o'zi teginishni olmaydi).
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(onTap: widget.onTap),
              ),
            ),
            // "Xaritada o'zgartirish"
            Positioned(
              right: 10,
              bottom: 10,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppSvgIcon(context.appSvgs.map, size: 14, color: colors.primary),
                      const SizedBox(width: 6),
                      Text(
                        context.s.changeOnMap,
                        style: TextStyle(
                          fontSize: 11,
                          height: 14 / 11,
                          fontWeight: FontWeight.w500,
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Xarita ustidagi "+" / "−" tugmalari (kattalashtirish / kichraytirish).
class MapZoomButtons extends StatelessWidget {
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  const MapZoomButtons({super.key, required this.onZoomIn, required this.onZoomOut});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    Widget button(Widget icon, VoidCallback onTap, String tooltip) => Tooltip(
          message: tooltip,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(width: 48, height: 48, child: Center(child: icon)),
          ),
        );
    return Container(
      width: 48,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.c0F1733.withValues(alpha: 0.14),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            button(
              AppSvgIcon(context.appSvgs.plus, size: 22, color: c.textPrimary),
              onZoomIn,
              context.s.zoomIn,
            ),
            Container(width: 28, height: 1, color: c.border),
            button(
              Container(
                width: 14,
                height: 2,
                decoration: BoxDecoration(
                  color: c.textPrimary,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
              onZoomOut,
              context.s.zoomOut,
            ),
          ],
        ),
      ),
    );
  }
}
