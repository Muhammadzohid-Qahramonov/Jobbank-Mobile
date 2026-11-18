import '../../../../src.dart';

/// Gorizontal ro'yxatlar uchun kichik karta (o'xshash xizmatlar).
class ServiceMiniCard extends StatelessWidget {
  final ServiceEntity service;

  const ServiceMiniCard({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    return SizedBox(
      width: 190,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(AppRoutes.serviceDetail, extra: service),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 100,
                width: double.infinity,
                child: ServiceImage(service: service),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (service.category != null)
                      Text(
                        service.category!.titleOf(lang),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: context.color.primary,
                        ),
                      ),
                    const SizedBox(height: 2),
                    Text(
                      service.titleOf(lang),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 6),
                    PriceLabel(service: service, fontSize: 14),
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
