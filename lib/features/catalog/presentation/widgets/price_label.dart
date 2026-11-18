import '../../../../src.dart';

/// "325 000 so'm / dona" ko'rinishidagi narx.
class PriceLabel extends StatelessWidget {
  final ServiceEntity service;
  final double fontSize;
  final int maxLines;

  const PriceLabel({
    super.key,
    required this.service,
    this.fontSize = 16,
    this.maxLines = 1,
  });

  static String unitOf(BuildContext context, PriceType type) {
    final s = context.s;
    switch (type) {
      case PriceType.piece:
        return s.pricePiece;
      case PriceType.squareMeter:
        return s.priceSquareMeter;
      case PriceType.fixed:
        return s.priceFixed;
      case PriceType.other:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final unit = unitOf(context, service.priceType);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: formatApproxSum(service.price, currency: context.s.sum),
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              color: context.color.primary,
            ),
          ),
          if (unit.isNotEmpty)
            TextSpan(
              text: ' / $unit',
              style: TextStyle(
                fontSize: fontSize - 3,
                fontWeight: FontWeight.w500,
                color: context.color.textSecondary,
              ),
            ),
        ],
      ),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
  }
}
