import '../../../../src.dart';

/// Xizmat tafsiloti (2.3) yoki "Buyurtma berish" (2.8, [reviewsMode]):
/// ikkinchisida usta kartasi o'rniga mijozlar sharhlari ko'rsatiladi.
class ServiceDetailPage extends StatelessWidget {
  final ServiceEntity service;
  final bool reviewsMode;

  const ServiceDetailPage({super.key, required this.service, this.reviewsMode = false});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ServiceDetailBloc>()..add(ServiceDetailStarted(service)),
      // To'liq xizmat (galereya, mavjudlik, usta statistikasi) kelgach
      // sahifa shu bilan qayta chiziladi.
      child: BlocSelector<ServiceDetailBloc, ServiceDetailState, ServiceEntity?>(
        selector: (state) => state.detail,
        builder: (context, detail) =>
            _ServiceDetailView(service: detail ?? service, reviewsMode: reviewsMode),
      ),
    );
  }
}

class _ServiceDetailView extends StatelessWidget {
  final ServiceEntity service;
  final bool reviewsMode;

  const _ServiceDetailView({required this.service, required this.reviewsMode});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final lang = context.lang;
    final provider = service.provider;
    final district = service.district?.nameOf(lang) ?? provider?.district?.nameOf(lang);
    final description = service.descriptionOf(lang);
    // Figma v9: necha marta buyurtma qilingani. API bermasa — usta bajargan
    // buyurtmalar soni ko'rsatiladi.
    final ordered = service.ordersCount > 0 ? service.ordersCount : (provider?.ordersCount ?? 0);

    return Scaffold(
      appBar: JobbankAppBar(title: reviewsMode ? s.orderNow : s.services),
      body: AppRefresh(
        onRefresh: () => refreshAndWait(
          (done) => context.read<ServiceDetailBloc>().add(ServiceDetailStarted(service, done: done)),
        ),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          children: [
            // ---------- Rasm ----------
            SizedBox(
              height: 224,
              child: ServiceGallery(service: service),
            ),
            const SizedBox(height: 14),
            if (service.category != null) ...[
              Text(
                service.category!.titleOf(lang),
                style: context.appTextTheme.labelMedium.copyWith(color: c.primary),
              ),
              const SizedBox(height: 14),
            ],
            Text(
              service.titleOf(lang),
              style: context.appTextTheme.headlineMedium.copyWith(height: 26 / 20),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _InfoChip(
                  icon: context.appSvgs.location,
                  text: district == null ? s.cityTashkent : '${s.cityTashkent}, $district',
                ),
                _InfoChip(icon: context.appSvgs.graph, text: s.viewsCount(service.views)),
                if (ordered > 0) _InfoChip(icon: context.appSvgs.bag, text: s.orderedTimes(ordered)),
              ],
            ),
            const SizedBox(height: 14),
            // ---------- Narx ----------
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.primaryLight.withValues(alpha: 0.6),
                borderRadius: context.radius.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.approxPrice,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatApproxSum(service.price, currency: s.sum),
                    style: context.appTextTheme.headlineLarge.copyWith(color: c.primary),
                  ),
                  const SizedBox(height: 4),
                  // Dizayn: `PriceNote`.
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: c.warning.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppSvgIcon(context.appSvgs.infoBold, size: 16, color: c.warning),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.finalPriceNote,
                            style: TextStyle(
                              fontSize: 12,
                              height: 17 / 12,
                              fontWeight: FontWeight.w500,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (description.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                description,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: c.textSecondary,
                  height: 20 / 14,
                ),
              ),
            ],
            if (provider != null && !reviewsMode) ...[
              const SizedBox(height: 14),
              _ProviderCard(service: service, provider: provider),
            ],
            if (reviewsMode)
              _ReviewsSection(service: service)
            else
            // ---------- Ustaning boshqa xizmatlari / O'xshash xizmatlar ----------
            BlocBuilder<ServiceDetailBloc, ServiceDetailState>(
              builder: (context, state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (state.providerServices.isNotEmpty && provider != null) ...[
                      const SizedBox(height: 14),
                      _ServicesStrip(
                        title: s.providerOtherServices,
                        services: state.providerServices,
                        onSeeAll: () => context.push(AppRoutes.providerPath(provider.id)),
                      ),
                    ],
                    if (state.similar.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _ServicesStrip(
                        title: s.similarServices,
                        services: state.similar,
                        onSeeAll: () => context.push(
                          AppRoutes.categoryPath(service.categoryId),
                          extra: service.category,
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: service.isAvailable
            ? PrimaryButton(
                label: s.orderNow,
                icon: context.appSvgs.calendar,
                onPressed: () => context.push(AppRoutes.order, extra: service),
              )
            : AppButton(
                label: s.notifyMe,
                icon: context.appSvgs.notification,
                variant: AppButtonVariant.neutral,
                expand: true,
                onPressed: () => _notifyMe(context, service),
              ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String icon;
  final String text;

  const _InfoChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSvgIcon(icon, size: 16, color: c.textSecondary),
          const SizedBox(width: 4),
          Text(text, style: context.textTheme.bodySmall?.copyWith(height: 16 / 12)),
        ],
      ),
    );
  }
}

class _ProviderCard extends StatelessWidget {
  final ServiceEntity service;
  final ProviderEntity provider;

  const _ProviderCard({required this.service, required this.provider});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final lang = context.lang;
    final district = provider.district?.nameOf(lang);
    final years = provider.experience;
    final subtitle = [
      if (service.category != null) service.category!.shortTitleOf(lang),
      s.yearsExperience(years),
    ].join(' · ');
    void openProfile() => context.push(AppRoutes.providerPath(provider.id), extra: provider);

    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: context.radius.card,
        side: BorderSide(color: c.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: openProfile,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ProviderAvatar(provider: provider, size: 52),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (subtitle.isNotEmpty)
                          Text(subtitle, style: context.textTheme.bodySmall?.copyWith(height: 16 / 12)),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                provider.fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.titleMedium?.copyWith(height: 22 / 16),
                              ),
                            ),
                            if (provider.isVerified) ...[
                              const SizedBox(width: 4),
                              AppSvgIcon(context.appSvgs.verified, size: 18, tint: false),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Divider(height: 1, thickness: 1, color: c.border),
              if (provider.registeredYear != null)
                _row(context, s.registeredYear, '${provider.registeredYear}'),
              _row(context, s.address, district ?? s.tashkent),
              _row(context, s.ordersCount, '${provider.ordersCount}'),
              const SizedBox(height: 10),
              AppButton.outline(
                label: s.viewProfile,
                icon: context.appSvgs.profile,
                height: 44,
                expand: true,
                onPressed: openProfile,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Expanded(child: Text(label, style: context.textTheme.bodySmall)),
          Text(value, style: context.textTheme.titleSmall),
        ],
      ),
    );
  }
}

/// Sarlavha + "Hammasi" va gorizontal xizmat kartalari (dizayn 2.3,
/// `OtherServices` / `SimilarServices`): karta 156×302, oraliq 10.
class _ServicesStrip extends StatelessWidget {
  final String title;
  final List<ServiceEntity> services;
  final VoidCallback onSeeAll;

  const _ServicesStrip({
    required this.title,
    required this.services,
    required this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 44,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.appTextTheme.sectionTitle,
                ),
              ),
              InkWell(
                onTap: onSeeAll,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Text(
                    context.s.seeAll,
                    style: TextStyle(
                      fontSize: 14,
                      height: 18 / 14,
                      fontWeight: FontWeight.w600,
                      color: c.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 302,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: services.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) => SizedBox(
              width: 156,
              child: ServiceGridCard(service: services[index]),
            ),
          ),
        ),
      ],
    );
  }
}

/// "Mijozlar sharhlari" (dizayn 2.8): xulosa, 4 ta sharh va "Barcha sharhlar".
class _ReviewsSection extends StatelessWidget {
  final ServiceEntity service;

  const _ReviewsSection({required this.service});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return BlocBuilder<ServiceDetailBloc, ServiceDetailState>(
      builder: (context, state) {
        final profile = state.profile;
        if (profile == null) {
          if (state.status == ServiceDetailStatus.loading ||
              state.status == ServiceDetailStatus.initial) {
            return const ServiceReviewsLoadingSkeleton();
          }
          return const SizedBox.shrink();
        }
        final reviews = state.reviewsOf(service.id);
        void openAll() => context.push(AppRoutes.providerPath(profile.provider.id));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 14),
            SizedBox(
              height: 44,
              child: Row(
                children: [
                  Expanded(
                    child: Text(s.customerReviews, style: context.appTextTheme.sectionTitle),
                  ),
                  InkWell(
                    onTap: openAll,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      child: Text(
                        s.countPieces(profile.reviewsCount),
                        style: TextStyle(
                          fontSize: 14,
                          height: 18 / 14,
                          fontWeight: FontWeight.w600,
                          color: c.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            RatingSummary(profile: profile),
            for (final r in reviews) ...[
              const SizedBox(height: 10),
              ReviewTile(review: r, showService: false),
            ],
            const SizedBox(height: 10),
            Material(
              color: c.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: c.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: openAll,
                child: SizedBox(
                  height: 46,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        s.allReviewsCount(profile.reviewsCount),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: c.primary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      AppSvgIcon(context.appSvgs.arrowRight, size: 18, color: c.primary),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// "Xabar bering": usta bo'shaganda push (`POST /user/services/{id}/notify`).
/// Mehmonga — avval hisobga kirish taklifi.
Future<void> _notifyMe(BuildContext context, ServiceEntity service) async {
  final s = context.s;
  if (!context.read<AuthBloc>().state.isAuthenticated) {
    final login = await AppConfirmSheet.show(
      context,
      title: s.guestLoginTitle,
      message: s.guestLoginHint,
      confirmLabel: s.login,
      destructive: false,
    );
    if (login && context.mounted) context.push(AppRoutes.login);
    return;
  }
  final result = await sl<NotifyWhenAvailableUseCase>()(service.id);
  if (!context.mounted) return;
  result.fold(
    (failure) => AppToast.error(context, failure.message),
    (_) => AppToast.success(context, s.notifyMeDone),
  );
}
