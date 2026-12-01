import '../../../../src.dart';

/// Xizmat ko'rsatuvchi (usta) profili: ma'lumotlari, statistikasi,
/// xizmatlari va mijozlar baholari. Faqat ko'rish uchun — ma'lumotlar backend'dan.
class ProviderProfilePage extends StatelessWidget {
  final int providerId;

  /// Yuklanguncha sarlavhada ko'rsatish uchun (xizmat sahifasidan keladi).
  final ProviderEntity? initial;

  const ProviderProfilePage({super.key, required this.providerId, this.initial});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProviderProfileBloc>()..add(ProviderProfileRequested(providerId)),
      child: _ProfileView(providerId: providerId, initial: initial),
    );
  }
}

class _ProfileView extends StatelessWidget {
  final int providerId;
  final ProviderEntity? initial;

  const _ProfileView({required this.providerId, this.initial});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return BlocBuilder<ProviderProfileBloc, ProviderProfileState>(
      builder: (context, state) {
        final profile = state.profile;

        Future<void> refresh() => refreshAndWait(
              (done) => context
                  .read<ProviderProfileBloc>()
                  .add(ProviderProfileRequested(providerId, done: done)),
            );

        Widget body;
        if (profile == null && state.status == RequestStatus.failure) {
          body = AppRefresh.fill(
            onRefresh: refresh,
            child: ErrorView(
              message: state.error ?? s.errorGeneric,
              onRetry: () => context
                  .read<ProviderProfileBloc>()
                  .add(ProviderProfileRequested(providerId)),
            ),
          );
        } else if (profile == null) {
          body = const ProviderProfileLoadingSkeleton();
        } else {
          // Sarlavha va tablar (xizmatlar, sharhlar) — butun sahifa tortiladi.
          body = AppRefresh(
            onRefresh: refresh,
            notificationPredicate: AppRefresh.anyVertical,
            child: _ProfileContent(profile: profile),
          );
        }

        return Scaffold(
          appBar: JobbankAppBar(title: s.providerProfile),
          body: body,
        );
      },
    );
  }
}

class _ProfileContent extends StatelessWidget {
  final ProviderProfileEntity profile;

  const _ProfileContent({required this.profile});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return DefaultTabController(
      length: 2,
      child: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverToBoxAdapter(child: _ProfileHeader(profile: profile)),
          SliverOverlapAbsorber(
            handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
            sliver: SliverPersistentHeader(
              pinned: true,
              delegate: _TabBarDelegate(
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: AppTabBar(
                    labels: [
                      '${s.services} (${profile.services.length})',
                      '${s.reviews} (${profile.reviewsCount})',
                    ],
                  ),
                ),
                background: context.color.background,
              ),
            ),
          ),
        ],
        body: TabBarView(
          children: [
            _ServicesTab(services: profile.services),
            _ReviewsTab(profile: profile),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final ProviderProfileEntity profile;

  const _ProfileHeader({required this.profile});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final colors = context.color;
    final provider = profile.provider;
    final lang = context.lang;
    final district = provider.district?.nameOf(lang);

    // Asosiy yo'nalish (ko'k chip) va mutaxassisliklar (kulrang teglar).
    CategoryEntity? main = profile.specialties.isEmpty ? null : profile.specialties.first;
    for (final service in profile.services) {
      main ??= service.category;
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        children: [
          // Avatar + tasdiq belgisi.
          SizedBox(
            width: 88,
            height: 88,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                ProviderAvatar(provider: provider, size: 88),
                if (provider.isVerified)
                  Positioned(
                    left: 62,
                    top: 62,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(color: colors.surface, shape: BoxShape.circle),
                      child: AppSvgIcon(context.appSvgs.verified,
                        size: 22,
                        tint: false,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  provider.fullName,
                  textAlign: TextAlign.center,
                  style: context.appTextTheme.headlineSmall.copyWith(height: 23 / 18),
                ),
              ),
              if (provider.isVerified) ...[
                const SizedBox(width: 6),
                AppSvgIcon(context.appSvgs.verified, size: 20, tint: false),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppSvgIcon(context.appSvgs.location, size: 15, color: colors.textSecondary),
              const SizedBox(width: 4),
              Text(
                district == null ? s.cityTashkent : '${s.cityTashkent}, $district',
                style: context.appTextTheme.caption.copyWith(height: 16 / 12),
              ),
              if (profile.isBusy) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: colors.warning.withValues(alpha: 0.12),
                    borderRadius: context.radius.chip,
                  ),
                  child: Text(
                    s.providerBusy,
                    style: context.appTextTheme.caption.copyWith(
                      color: colors.warning,
                      fontWeight: FontWeight.w600,
                      height: 16 / 12,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (main != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: colors.primaryLight,
                borderRadius: context.radius.chip,
              ),
              child: Text(
                main.shortTitleOf(lang),
                style: context.appTextTheme.labelMedium.copyWith(
                  color: colors.primary,
                  height: 16 / 12,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              _Stat(
                icon: context.appSvgs.starBold,
                iconColor: colors.warning,
                value: profile.rating.toStringAsFixed(1),
                label: s.reviewsCount(profile.reviewsCount),
              ),
              const SizedBox(width: 10),
              _Stat(
                icon: context.appSvgs.bag,
                iconColor: colors.success,
                value: '${provider.ordersCount}',
                label: s.completedOrders,
              ),
              const SizedBox(width: 10),
              _Stat(
                icon: context.appSvgs.timeCircle,
                iconColor: colors.primary,
                value: '${profile.yearsOnPlatform}',
                label: s.yearsOnPlatform,
              ),
            ],
          ),
          if ((provider.description ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            _BioCard(text: provider.description!.trim()),
          ],
          if (profile.portfolioImages.isNotEmpty) ...[
            const SizedBox(height: 8),
            _PortfolioCard(profile: profile),
          ],
          if (provider.registeredYear != null) ...[
            const SizedBox(height: 8),
            Text(
              s.memberSince(provider.registeredYear!),
              style: context.appTextTheme.caption.copyWith(height: 16 / 12),
            ),
          ],
        ],
      ),
    );
  }
}

/// Portfolio — oxirgi ishlar (rasm + sarlavha); "Barchasi" — to'liq ro'yxat.
class _PortfolioCard extends StatelessWidget {
  final ProviderProfileEntity profile;

  const _PortfolioCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final items = profile.portfolio.where((e) => e.images.isNotEmpty).toList();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: context.radius.card,
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppSvgIcon(context.appSvgs.camera, size: 16, color: c.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  s.portfolio,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.textPrimary),
                ),
              ),
              TextButton(
                onPressed: () => ProviderPortfolioPage.open(context, profile.provider),
                child: Text(s.seeAll, style: TextStyle(fontSize: 12, color: c.primary)),
              ),
            ],
          ),
          SizedBox(
            height: 128,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: 8),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) => PortfolioThumb(
                item: items[i],
                providerName: profile.provider.fullName,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Mutaxassis haqida" kartasi (dizayn 2.4 / 2.5): 4 qator, "Batafsil".
class _BioCard extends StatelessWidget {
  final String text;

  const _BioCard({required this.text});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: context.radius.card,
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppSvgIcon(context.appSvgs.profile, size: 16, color: c.primary),
              const SizedBox(width: 6),
              Text(
                s.aboutProvider,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ReadMoreText(
            text,
            trimLines: 4,
            trimMode: TrimMode.Line,
            trimCollapsedText: '\n${s.details}',
            trimExpandedText: '',
            delimiter: '…',
            style: TextStyle(fontSize: 13, height: 19 / 13, color: c.textSecondary),
            moreStyle: TextStyle(fontSize: 12, height: 1.6, fontWeight: FontWeight.w600, color: c.primary),
            lessStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.primary),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String icon;
  final Color iconColor;
  final String value;
  final String label;

  const _Stat({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: context.radius.card,
          border: Border.all(color: colors.border),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppSvgIcon(icon, size: 18, color: iconColor),
                const SizedBox(width: 4),
                Text(value, style: context.appTextTheme.headlineSmall.copyWith(height: 23 / 18)),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.appTextTheme.caption.copyWith(height: 16 / 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServicesTab extends StatelessWidget {
  final List<ServiceEntity> services;

  const _ServicesTab({required this.services});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ServiceFilterCubit(),
      child: BlocBuilder<ServiceFilterCubit, ServiceFilter>(
        builder: (context, filter) => _ServicesTabView(all: services, filter: filter),
      ),
    );
  }
}

class _ServicesTabView extends StatelessWidget {
  final List<ServiceEntity> all;
  final ServiceFilter filter;

  const _ServicesTabView({required this.all, required this.filter});

  Future<void> _openFilter(BuildContext context) async {
    final cubit = context.read<ServiceFilterCubit>();
    final result = await ServicesFilterSheet.show(
      context,
      categories: const [],
      initial: filter,
      title: context.s.filterServicesTitle,
      showSearch: true,
      localCount: (f) => all.where(f.matches).length,
    );
    if (result != null && !cubit.isClosed) cubit.set(result);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final services = all.where(filter.matches).toList();
    return Builder(
      builder: (context) => LayoutBuilder(
        builder: (context, constraints) => CustomScrollView(
          key: const PageStorageKey('provider-services'),
          slivers: [
            SliverOverlapInjector(
              handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Text(
                      context.s.servicesCountLabel(services.length),
                      style: context.textTheme.titleSmall?.copyWith(height: 19 / 14),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => _openFilter(context),
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        children: [
                          Text(
                            context.s.sortPopular,
                            style: context.textTheme.titleSmall?.copyWith(color: c.primary),
                          ),
                          const SizedBox(width: 8),
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              AppSvgIcon(context.appSvgs.filter, size: 16, color: c.primary),
                              if (filter.isNotEmpty)
                                Positioned(
                                  right: -3,
                                  top: -3,
                                  child: Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: c.danger,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (services.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyView(
                  icon: context.appSvgs.categoryBulk,
                  title: context.s.servicesNotFound,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid.builder(
                  gridDelegate: ServiceGridCard.delegate(constraints.maxWidth, spacing: 16),
                  itemCount: services.length,
                  itemBuilder: (context, index) => ServiceGridCard(service: services[index]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ReviewsTab extends StatelessWidget {
  final ProviderProfileEntity profile;

  const _ReviewsTab({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) => CustomScrollView(
        key: const PageStorageKey('provider-reviews'),
        slivers: [
          SliverOverlapInjector(
            handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            sliver: SliverList.list(
              children: [
                RatingSummary(profile: profile),
                const SizedBox(height: 12),
                if (profile.reviews.isEmpty)
                  EmptyView(
                    icon: context.appSvgs.messageBulk,
                    title: context.s.noReviews,
                  )
                else
                  for (final review in profile.reviews) ...[
                    ReviewTile(review: review),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget tabBar;
  final Color background;

  _TabBarDelegate(this.tabBar, {required this.background});

  @override
  double get minExtent => 60;

  @override
  double get maxExtent => 60;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return ColoredBox(color: background, child: tabBar);
  }

  @override
  bool shouldRebuild(covariant _TabBarDelegate oldDelegate) =>
      oldDelegate.tabBar != tabBar || oldDelegate.background != background;
}
