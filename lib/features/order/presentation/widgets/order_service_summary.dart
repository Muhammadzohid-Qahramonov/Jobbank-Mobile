import '../../../../src.dart';

/// Buyurtma sahifasining tepasidagi tanlangan xizmat kartasi
/// (dizayn: `ServiceSummary` — 64px 3D rasm, nom va narx).
class OrderServiceSummary extends StatelessWidget {
  final ServiceEntity service;

  const OrderServiceSummary({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final lang = context.lang;
    final unit = PriceLabel.unitOf(context, service.priceType);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: context.radius.card,
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: ServiceImage(service: service, borderRadius: context.radius.button),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.titleOf(lang),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall?.copyWith(height: 19 / 14),
                ),
                const SizedBox(height: 4),
                Text(
                  [formatApproxSum(service.price, currency: s.sum), if (unit.isNotEmpty) unit].join(' / '),
                  style: context.appTextTheme.price.copyWith(height: 21 / 16),
                ),
                const SizedBox(height: 4),
                Text(
                  s.approxPriceHint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: context.color.hint,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
