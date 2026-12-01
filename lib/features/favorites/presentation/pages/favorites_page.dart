import '../../../../src.dart';

/// Sevimlilar (dizayn 6.7 / 6.8) — Profil bo'limidan ochiladi.
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  /// "Tozalash" — avval iOS uslubidagi oynada tasdiqlanadi.
  Future<void> _confirmClear(BuildContext context) async {
    final s = context.s;
    final ok = await AppConfirmSheet.show(
      context,
      title: s.clearFavoritesTitle,
      message: s.clearFavoritesConfirm,
      confirmLabel: s.reset,
    );
    if (ok && context.mounted) {
      context.read<FavoritesBloc>().add(const FavoritesCleared());
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Scaffold(
      // Liquid Glass: kontent shisha panel ortidan o'tadi.
      extendBodyBehindAppBar: true,
      appBar: JobbankAppBar(title: s.favorites),
      body: BlocBuilder<FavoritesBloc, FavoritesState>(
        builder: (context, state) {
          if (!state.loaded) {
            return const BelowAppBar(child: FavoritesLoadingSkeleton());
          }
          Future<void> refresh() => refreshAndWait(
                (done) => context.read<FavoritesBloc>().add(FavoritesStarted(done: done)),
              );
          if (state.items.isEmpty) {
            return AppRefresh.fill(
              onRefresh: refresh,
              child: EmptyView(
                icon: context.appSvgs.heart,
                color: c.favorite,
                title: s.favoritesEmpty,
                subtitle: s.favoritesEmptyHint,
                actionLabel: s.viewServices,
                onAction: () => context.go(AppRoutes.services),
              ),
            );
          }
          return LayoutBuilder(
            builder: (context, constraints) => AppRefresh(
              onRefresh: refresh,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(16, 12 + JobbankAppBar.topInset(context), 16, 14),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              s.savedServicesCount(state.items.length),
                              style: context.appTextTheme.labelLarge.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _confirmClear(context),
                            child: Text(
                              s.reset,
                              style: context.appTextTheme.labelLarge.copyWith(color: c.danger),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    sliver: SliverGrid.builder(
                      gridDelegate: ServiceGridCard.delegate(constraints.maxWidth),
                      itemCount: state.items.length,
                      itemBuilder: (context, index) =>
                          ServiceGridCard(service: state.items[index]),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
