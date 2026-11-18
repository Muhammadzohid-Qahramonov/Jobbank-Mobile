import '../../../../src.dart';

class ReviewTile extends StatelessWidget {
  final ReviewEntity review;

  /// Xizmat nomi belgisi (xizmat sahifasida — 2.8 — kerak emas).
  final bool showService;

  const ReviewTile({super.key, required this.review, this.showService = true});

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: context.radius.card,
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: colors.surfaceSecondary,
                child: Text(
                  review.authorName.isEmpty ? '?' : review.authorName[0],
                  style: context.appTextTheme.labelLarge.copyWith(color: colors.textSecondary),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.authorName, style: context.appTextTheme.titleSmall),
                    const SizedBox(height: 2),
                    RatingStars(rating: review.rating.toDouble(), size: 13),
                  ],
                ),
              ),
              Text(
                context.s.timeAgo(review.createdAt),
                style: context.appTextTheme.labelSmall.copyWith(color: colors.hint),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(review.text, style: context.appTextTheme.bodyMedium),
          if (review.photos.isNotEmpty) ...[
            const SizedBox(height: 10),
            ReviewPhotosRow(
              photos: review.photos,
              onTap: (i) => PhotoViewerPage.open(
                context,
                photos: review.photos,
                initialIndex: i,
                review: PhotoViewerReview(
                  authorName: review.authorName,
                  rating: review.rating,
                  timeAgo: context.s.timeAgo(review.createdAt),
                  text: review.text,
                  serviceTitle: review.serviceTitle,
                ),
              ),
            ),
          ],
          if (showService && review.serviceTitle != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: colors.primaryLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                review.serviceTitle!,
                style: context.appTextTheme.labelSmall.copyWith(color: colors.primary),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Umumiy baho: katta raqam + yulduzlar + har bir yulduz bo'yicha chiziqlar.
class RatingSummary extends StatelessWidget {
  final ProviderProfileEntity profile;

  const RatingSummary({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    final total = profile.reviewsCount == 0 ? 1 : profile.reviewsCount;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: context.radius.card,
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                profile.rating.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 28,
                  height: 34 / 28,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              RatingStars(rating: profile.rating, size: 15),
              const SizedBox(height: 4),
              Text(
                context.s.reviewsCount(profile.reviewsCount),
                style: context.appTextTheme.caption,
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              children: [
                for (var star = 5; star >= 1; star--)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 12,
                          child: Text('$star', style: context.appTextTheme.labelSmall),
                        ),
                        const SizedBox(width: 6),
                        AppSvgIcon(context.appSvgs.starBold, size: 11, color: colors.warning),
                        const SizedBox(width: 6),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: context.radius.small,
                            child: LinearProgressIndicator(
                              value: (profile.ratingBreakdown[star] ?? 0) / total,
                              minHeight: 6,
                              color: colors.warning,
                              backgroundColor: colors.surfaceSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        SizedBox(
                          width: 18,
                          child: Text(
                            '${profile.ratingBreakdown[star] ?? 0}',
                            textAlign: TextAlign.end,
                            style: context.appTextTheme.labelSmall,
                          ),
                        ),
                      ],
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
