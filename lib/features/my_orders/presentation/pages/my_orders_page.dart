import '../../../../src.dart';

/// Pastki menyudagi "Buyurtmalar" tabi — "Buyurtmalarim" (dizayn 5.1, 5.2, 5.4).
class MyOrdersPage extends StatelessWidget {
  const MyOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Tanlangan tab: Faol · Bajarilgan · Bekor qilingan.
    return BlocProvider(
      create: (_) => IndexCubit(),
      child: const _MyOrdersView(),
    );
  }
}

class _MyOrdersView extends StatelessWidget {
  const _MyOrdersView();

  @override
  Widget build(BuildContext context) {
    final tab = context.watch<IndexCubit>().state;
    final s = context.s;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      // Liquid Glass: kontent shisha panel ortidan o'tadi.
      extendBodyBehindAppBar: true,
      appBar: JobbankAppBar(title: s.myOrders, actions: const [ChatsButton()]),
      body: BlocBuilder<MyOrdersBloc, MyOrdersState>(
        builder: (context, state) {
          if (state.status == RequestStatus.loading && state.orders.isEmpty) {
            return const BelowAppBar(child: MyOrdersLoadingSkeleton());
          }
          // Buyurtmalar o'zgarmasa ham spinner so'rov tugashi bilan to'xtaydi.
          Future<void> refresh() => refreshAndWait(
                (done) => context.read<MyOrdersBloc>().add(MyOrdersRefreshed(done: done)),
              );
          if (state.status == RequestStatus.failure && state.orders.isEmpty) {
            return AppRefresh.fill(
              onRefresh: refresh,
              child: ErrorView(
                message: state.error ?? s.errorGeneric,
                onRetry: () => context.read<MyOrdersBloc>().add(const MyOrdersRefreshed()),
              ),
            );
          }
          if (state.orders.isEmpty) {
            return AppRefresh.fill(
              onRefresh: refresh,
              child: Padding(
                padding: EdgeInsets.only(bottom: bottomInset),
                child: EmptyView(
                  icon: context.appSvgs.document,
                  title: s.ordersEmpty,
                  subtitle: s.ordersEmptyHint,
                  actionLabel: s.chooseService,
                  onAction: () => context.go(AppRoutes.services),
                ),
              ),
            );
          }

          final lists = [state.active, state.completed, state.cancelled];
          final orders = lists[tab];

          return AppRefresh(
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16, 12 + JobbankAppBar.topInset(context), 16, 16 + bottomInset),
              children: [
                AppTabBar.manual(
                  labels: [
                    s.activeOrdersTab(state.active.length),
                    s.completedOrdersTab,
                    s.cancelledOrdersTab,
                  ],
                  selected: tab,
                  onChanged: context.read<IndexCubit>().set,
                ),
                const SizedBox(height: 12),
                if (orders.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: EmptyView(
                      icon: context.appSvgs.document,
                      title: s.ordersEmpty,
                      // Faol buyurtma yo'q — yangi buyurtma uchun xizmatlarga.
                      actionLabel: tab == 0 ? s.chooseService : null,
                      onAction: tab == 0 ? () => context.go(AppRoutes.services) : null,
                    ),
                  )
                else
                  for (final order in orders) ...[
                    MyOrderCard(order: order),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }
}
