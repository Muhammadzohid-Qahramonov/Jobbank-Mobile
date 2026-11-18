import '../../../../src.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late final NotificationsBloc _bloc = context.read<NotificationsBloc>();

  @override
  void initState() {
    super.initState();
    _bloc.add(const NotificationsStarted());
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
      appBar: JobbankAppBar(
        title: s.notifications,
        actions: [
          BlocBuilder<NotificationsBloc, NotificationsState>(
            buildWhen: (a, b) => a.unreadCount != b.unreadCount,
            builder: (context, state) => state.unreadCount == 0
                ? const SizedBox.shrink()
                : TextButton(
                    onPressed: () => context
                        .read<NotificationsBloc>()
                        .add(const NotificationsAllRead()),
                    child: Text(s.markAllRead),
                  ),
          ),
        ],
      ),
      body: BlocBuilder<NotificationsBloc, NotificationsState>(
        builder: (context, state) {
          if (state.status == RequestStatus.loading && state.items.isEmpty) {
            return const NotificationsLoadingSkeleton();
          }
          if (state.status == RequestStatus.failure && state.items.isEmpty) {
            return ErrorView(
              message: state.error ?? s.errorGeneric,
              onRetry: () => context
                  .read<NotificationsBloc>()
                  .add(const NotificationsStarted()),
            );
          }
          if (state.items.isEmpty) {
            return EmptyView(
              icon: context.appSvgs.notification,
              title: s.notificationsEmpty,
              subtitle: s.notificationsEmptyHint,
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

          return RefreshIndicator(
            onRefresh: () async => context
                .read<NotificationsBloc>()
                .add(const NotificationsStarted()),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16, 4, 16, 16 + MediaQuery.paddingOf(context).bottom),
              children: children,
            ),
          );
        },
      ),
    );
  }
}
