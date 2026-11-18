import '../../../../src.dart';

/// Skeleton (shimmer) uchun namunaviy ma'lumotlar — haqiqiy kartalar shu
/// ma'lumot bilan chizilib, ustidan shimmer qo'yiladi.
abstract final class SkeletonData {
  static const ProviderEntity provider = ProviderEntity(
    id: -1,
    fullName: 'Ism Familiya',
    isVerified: true,
    ordersCount: 100,
  );

  static const ServiceEntity service = ServiceEntity(
    id: -1,
    categoryId: 0,
    titleUz: 'Xizmat nomi namunasi uchun',
    titleRu: 'Название услуги пример',
    titleEn: 'Sample service title',
    slug: '',
    price: 150000,
    rating: 4.8,
    provider: provider,
  );
}

/// Xizmatlar to'ri (2 ustun) — xizmatlar, qidiruv, sevimlilar, bosh sahifa.
class ServiceGridSkeleton extends StatelessWidget {
  final int count;
  final bool scrollable;
  final EdgeInsetsGeometry padding;

  const ServiceGridSkeleton({
    super.key,
    this.count = 6,
    this.scrollable = false,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 16),
  });

  @override
  Widget build(BuildContext context) {
    return AppSkeleton(
      child: LayoutBuilder(
        builder: (context, constraints) => GridView.builder(
          shrinkWrap: !scrollable,
          physics: const NeverScrollableScrollPhysics(),
          padding: padding,
          gridDelegate: ServiceGridCard.delegate(constraints.maxWidth),
          itemCount: count,
          itemBuilder: (_, __) => ServiceGridCard(service: SkeletonData.service),
        ),
      ),
    );
  }
}

/// Kategoriyalar qatori (qidiruv sahifasi).
class CategoryRowSkeleton extends StatelessWidget {
  final int count;

  const CategoryRowSkeleton({super.key, this.count = 4});

  @override
  Widget build(BuildContext context) {
    return AppSkeleton.zone(
      child: Row(
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            const Expanded(child: SkeletonBox(height: 96, radius: 16)),
          ],
        ],
      ),
    );
  }
}

