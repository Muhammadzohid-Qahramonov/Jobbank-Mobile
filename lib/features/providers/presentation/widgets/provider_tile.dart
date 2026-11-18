import '../../../../src.dart';

/// Qidiruv natijalaridagi usta qatori. Bosilganda profili ochiladi.
class ProviderTile extends StatelessWidget {
  final ProviderPreviewEntity item;

  const ProviderTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final colors = context.color;
    final provider = item.provider;
    final district = provider.district?.nameOf(context.lang);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.providerPath(provider.id), extra: provider),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ProviderAvatar(provider: provider, size: 54, showVerified: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      provider.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.appTextTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (item.specialty != null) item.specialty!.shortTitleOf(context.lang),
                        district ?? s.tashkent,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.appTextTheme.caption,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        AppSvgIcon(context.appSvgs.starBold, size: 14, color: colors.warning),
                        const SizedBox(width: 4),
                        Text(
                          item.rating.toStringAsFixed(1),
                          style: context.appTextTheme.labelMedium,
                        ),
                        Text(
                          ' (${item.reviewsCount})',
                          style: context.appTextTheme.caption,
                        ),
                        const SizedBox(width: 10),
                        AppSvgIcon(context.appSvgs.work, size: 14, color: colors.textSecondary),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            s.servicesCountLabel(item.servicesCount),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.appTextTheme.caption,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              AppSvgIcon(context.appSvgs.arrowRight, size: 20, color: colors.hint),
            ],
          ),
        ),
      ),
    );
  }
}
