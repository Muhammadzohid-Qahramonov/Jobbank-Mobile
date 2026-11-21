import '../../../../src.dart';

/// iOS simulyatorida xarita o'rniga ([MapSupport]).
class MapUnavailableView extends StatelessWidget {
  final bool compact;

  const MapUnavailableView({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return ColoredBox(
      color: c.surfaceSecondary,
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppSvgIcon(context.appSvgs.map, size: compact ? 24 : 40, color: c.hint),
              SizedBox(height: compact ? 6 : 12),
              Text(
                context.s.mapUnavailableSimulator,
                textAlign: TextAlign.center,
                maxLines: compact ? 2 : 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: compact ? 11.5 : 14, color: c.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
