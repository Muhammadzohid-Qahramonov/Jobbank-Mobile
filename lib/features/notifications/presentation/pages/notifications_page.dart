import '../../../../src.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  /// `initState` da olinadi: `late` bo'lsa birinchi murojaat `dispose` da
  /// bo'lib, o'chirilgan context'dan qidirilardi (xato).
  late final NotificationsBloc _bloc;

  @override
  void initState() {
    super.initState();
    // Sahifa ochilganda yangi bildirishnomalar (`GET /user/notifications`).
    _bloc = context.read<NotificationsBloc>()..add(const NotificationsStarted());
  }

  Future<void> _refresh() async {
    _bloc.add(const NotificationsStarted());
    await _bloc.stream
        .firstWhere((s) => s.status != RequestStatus.loading)
        .timeout(const Duration(seconds: 20), onTimeout: () => _bloc.state);
  }

  @override
  void dispose() {
    // Sahifadan chiqilganda ko'rilganlar o'qilgan bo'ladi.
    _bloc.add(const NotificationsAllRead());
    super.dispose();
  }

  /// Bugun / Kecha / Shu hafta / Avvalroq.
  String _groupOf(BuildContext context, DateTime t) {
    final s = context.s;
    final now = DateTime.now();
    final diff = DateTime(now.year, now.month, now.day)
        .difference(DateTime(t.year, t.month, t.day))
        .inDays;
    if (diff <= 0) return s.today;
    if (diff == 1) return s.yesterday;
    if (diff < 7) return s.thisWeek;
    return s.earlier;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Scaffold(
      // Liquid Glass: kontent shisha panel ortidan o'tadi.
      extendBodyBehindAppBar: true,
      // "Barchasini o'qish" faqat o'qilmagan bo'lsa (aks holda bo'sh shisha
      // kapsula chiqib qolmasin — panel holatga qarab quriladi).
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: BlocBuilder<NotificationsBloc, NotificationsState>(
          buildWhen: (a, b) => a.unreadCount != b.unreadCount,
          builder: (context, state) => JobbankAppBar(
            title: s.notifications,
            actions: state.unreadCount == 0
                ? null
                : [
                    TextButton(
                      onPressed: () => context
                          .read<NotificationsBloc>()
                          .add(const NotificationsAllRead()),
                      child: Text(s.markAllRead),
                    ),
                  ],
          ),
        ),
      ),
      body: BlocBuilder<NotificationsBloc, NotificationsState>(
        builder: (context, state) {
          if ((state.status == RequestStatus.loading ||
                  state.status == RequestStatus.initial) &&
              state.items.isEmpty) {
            return const BelowAppBar(child: NotificationsLoadingSkeleton());
          }
          if (state.status == RequestStatus.failure && state.items.isEmpty) {
            return AppRefresh.fill(
              onRefresh: _refresh,
              child: ErrorView(
                message: state.error ?? s.errorGeneric,
                onRetry: _refresh,
              ),
            );
          }
          if (state.items.isEmpty) {
            return AppRefresh.fill(
              onRefresh: _refresh,
              child: EmptyView(
                icon: context.appSvgs.notification,
                title: s.notificationsEmpty,
                subtitle: s.notificationsEmptyHint,
              ),
            );
          }

          final items = state.items;
          final children = <Widget>[];
          String? group;
          for (final item in items) {
            final g = _groupOf(context, item.createdAt);
            if (g != group) {
              group = g;
              children.add(Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  g,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: context.color.textSecondary,
                  ),
                ),
              ));
            }
            children.add(Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: NotificationTile(item: item),
            ));
          }

          return AppRefresh(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16, 4 + JobbankAppBar.topInset(context), 16, 16 + MediaQuery.paddingOf(context).bottom),
              children: children,
            ),
          );
        },
      ),
    );
  }
}
