import '../../../../src.dart';

/// Ikonli sarlavha + matn bloki (Biz haqimizda, kontaktlar).
class InfoCard extends StatelessWidget {
  final String icon;
  final String title;
  final String text;
  final VoidCallback? onTap;

  const InfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: context.color.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: AppSvgIcon(icon, color: context.color.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(
                      text,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: context.color.textSecondary,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
