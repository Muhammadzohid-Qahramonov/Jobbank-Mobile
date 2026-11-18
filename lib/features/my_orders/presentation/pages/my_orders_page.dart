import '../../../../src.dart';

/// Pastki menyudagi "Buyurtmalar" tabi — "Buyurtmalarim" (dizayn 5.1, 5.2, 5.4).
class MyOrdersPage extends StatefulWidget {
  const MyOrdersPage({super.key});

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: JobbankAppBar(title: s.myOrders, actions: const [ChatsButton()]),
      body: BlocBuilder<MyOrdersBloc, MyOrdersState>(
        builder: (context, state) {
          if (state.status == RequestStatus.loading && state.orders.isEmpty) {
            return const MyOrdersLoadingSkeleton();
          }
          if (state.status == RequestStatus.failure && state.orders.isEmpty) {
            return ErrorView(
              message: state.error ?? s.errorGeneric,
              onRetry: () => context.read<MyOrdersBloc>().add(const MyOrdersRefreshed()),
            );
          }
          if (state.orders.isEmpty) {
            return Padding(
              padding: EdgeInsets.only(bottom: bottomInset),
              child: EmptyView(
                icon: context.appSvgs.document,
                title: s.ordersEmpty,
                subtitle: s.ordersEmptyHint,
                actionLabel: s.chooseService,
                onAction: () => context.go(AppRoutes.services),
              ),
            );
          }

          final lists = [state.active, state.completed, state.cancelled];
          final orders = lists[_tab];

          return RefreshIndicator(
            onRefresh: () async {
              final bloc = context.read<MyOrdersBloc>()..add(const MyOrdersRefreshed());
              await bloc.stream.firstWhere((s) => s.status != RequestStatus.loading);
            },
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
              children: [
                AppTabBar.manual(
                  labels: [
                    s.activeOrdersTab(state.active.length),
                    s.completedOrdersTab,
                    s.cancelledOrdersTab,
                  ],
                  selected: _tab,
                  onChanged: (i) => setState(() => _tab = i),
                ),
                const SizedBox(height: 12),
                if (orders.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: EmptyView(
                      icon: context.appSvgs.document,
                      title: s.ordersEmpty,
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
