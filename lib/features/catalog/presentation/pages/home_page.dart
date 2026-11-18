import 'package:flutter/services.dart';
import '../../../../src.dart';

/// Bosh sahifa (dizayn 1.1 / 1.2): gradient fon, brend sarlavhasi, usta
/// rasmi, qidiruv, "Tezkor xizmat" banneri, asosiy xizmatlar (fotolar) va
/// ommabop xizmatlar.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HomeBloc>()..add(const HomeStarted()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final isDark = context.isDarkMode;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              // Dizayn 1.1: 0 / 207 / 427 px — ekran balandligiga (844) nisbatan.
              stops: const [0, 0.245, 0.506, 1],
              colors: isDark
                  ? const [
                      AppColors.c15305F,
                      AppColors.c0F1C36,
                      AppColors.c0A0F1C,
                      AppColors.c0A0F1C,
                    ]
                  : const [
                      AppColors.cC9DCFA,
                      AppColors.cE8F0FD,
                      AppColors.cF5F8FE,
                      AppColors.cF5F8FE,
                    ],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: BlocBuilder<HomeBloc, HomeState>(
              buildWhen: (a, b) => _loading(a) != _loading(b),
              builder: (context, state) => _loading(state)
                  // Figma 10.1: birinchi yuklanishda butun bosh sahifa shimmer.
                  ? const HomeLoadingSkeleton()
                  : RefreshIndicator(
              onRefresh: () async => context.read<HomeBloc>().add(const HomeRefreshed()),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.only(bottom: bottomInset + 16),
                children: [
                  const HomeHeader(),
                  const SizedBox(height: 17),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: HomeSearchBar(
                      onTap: () => context.push(AppRoutes.search),
                      onFilter: () => context.go(AppRoutes.services),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: QuickServiceBanner(onTap: () => context.go(AppRoutes.quickOrder)),
                  ),
                  const SizedBox(height: 18),
                  HomeSectionHeader(
                    title: s.mainServices,
                    action: s.all,
                    onAction: () => context.go(AppRoutes.services),
                  ),
                  const SizedBox(height: 10),
                  const _MainServicesGrid(),
                  const SizedBox(height: 16),
                  HomeSectionHeader(
                    title: s.popularServices,
                    action: s.seeAll,
                    onAction: () => context.go(AppRoutes.services),
                  ),
                  const SizedBox(height: 10),
                  const _PopularServicesGrid(),
                ],
              ),
            ),
            ),
          ),
        ),
      ),
    );
  }

  static bool _loading(HomeState state) =>
      state.topServices.isEmpty &&
      (state.topStatus == RequestStatus.initial || state.topStatus == RequestStatus.loading);
}

/// 3×2 fotosuratli asosiy xizmatlar (umumiy [MainServicesGrid]).
class _MainServicesGrid extends StatelessWidget {
  const _MainServicesGrid();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (a, b) => a.popular != b.popular,
      builder: (context, state) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: MainServicesGrid(categories: state.popular),
      ),
    );
  }
}

/// Ommabop xizmatlar — 2 ustunli `ServiceGridCard`.
class _PopularServicesGrid extends StatelessWidget {
  const _PopularServicesGrid();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (a, b) => a.topStatus != b.topStatus || a.topServices != b.topServices,
      builder: (context, state) {
        if (state.topServices.isEmpty) {
          if (state.topStatus == RequestStatus.failure) {
            return ErrorView(
              message: state.error ?? context.s.errorGeneric,
              onRetry: () => context.read<HomeBloc>().add(const HomeRefreshed()),
            );
          }
          return const ServiceGridSkeleton(padding: EdgeInsets.zero);
        }
        final items = state.topServices.take(6).toList();
        return LayoutBuilder(
          builder: (context, constraints) => GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            gridDelegate: ServiceGridCard.delegate(constraints.maxWidth, horizontalPadding: 12),
            itemCount: items.length,
            itemBuilder: (context, index) => ServiceGridCard(service: items[index]),
          ),
        );
      },
    );
  }
}
