import '../../../../src.dart';

/// "Xabarlar" — ustalar bilan suhbatlar ro'yxati (dizayn 5.8).
class ChatsPage extends StatefulWidget {
  const ChatsPage({super.key});

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ChatsBloc>().add(const ChatsStarted());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    // Qidiruv matni (usta ismi bo'yicha).
    return BlocProvider(
      create: (_) => QueryCubit(),
      child: Scaffold(
        // Liquid Glass: kontent shisha panel ortidan o'tadi.
        extendBodyBehindAppBar: true,
        appBar: JobbankAppBar(title: s.messages),
        body: BlocBuilder<ChatsBloc, ChatsState>(
          builder: (context, state) {
            final q = context.watch<QueryCubit>().state.trim().toLowerCase();
            final threads = q.isEmpty
                ? state.threads
                : state.threads
                    .where((t) => t.masterName.toLowerCase().contains(q))
                    .toList();

            return AppRefresh(
              onRefresh: () => refreshAndWait(
                (done) => context.read<ChatsBloc>().add(ChatsStarted(done: done)),
              ),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.only(top: 8 + JobbankAppBar.topInset(context), bottom: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: SizedBox(
                      height: 46,
                      child: TextField(
                        controller: _search,
                        onChanged: context.read<QueryCubit>().set,
                        style: TextStyle(fontSize: 13, color: c.textPrimary),
                        decoration: InputDecoration(
                          hintText: s.chatsSearchHint,
                          hintStyle: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: c.hint,
                          ),
                          contentPadding: EdgeInsets.zero,
                          prefixIcon: Padding(
                            padding: const EdgeInsets.only(left: 14, right: 10),
                            child: AppSvgIcon(context.appSvgs.search, size: 18, color: c.hint),
                          ),
                          prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: c.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          AppSvgIcon(context.appSvgs.infoBold, size: 16, color: c.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              s.chatOpensAfterAssign,
                              style: TextStyle(
                                fontSize: 12,
                                height: 15 / 12,
                                fontWeight: FontWeight.w500,
                                color: c.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (state.status == RequestStatus.loading && state.threads.isEmpty)
                    const ChatsLoadingSkeleton()
                  else if (threads.isEmpty)
                    EmptyView(icon: context.appSvgs.chat, title: s.noChats)
                  else
                    for (var i = 0; i < threads.length; i++) ...[
                      if (i > 0)
                        Padding(
                          padding: const EdgeInsets.only(left: 84, right: 16),
                          child: Divider(height: 1, thickness: 1, color: c.border),
                        ),
                      _ChatTile(thread: threads[i]),
                    ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  final ChatThreadEntity thread;

  const _ChatTile({required this.thread});

  String _time(AppStrings s, DateTime t) {
    final now = DateTime.now();
    final day = DateTime(t.year, t.month, t.day);
    final diff = DateTime(now.year, now.month, now.day).difference(day).inDays;
    if (diff <= 0) {
      return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    }
    if (diff == 1) return s.yesterday;
    return s.dayMonthShort(t);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final unread = thread.unread > 0;
    final media = thread.lastHasMedia;
    final body = media ? s.mediaSummary(thread.lastPhotos, thread.lastVideos) : thread.lastMessage;
    return InkWell(
      onTap: () async {
        // Suhbat yopilganda ro'yxat o'zi yangilanadi (`ChatsThreadFocused`).
        await context.push(AppRoutes.chatPath(thread.orderNumber));
      },
      child: SizedBox(
        height: 76,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              ChatAvatar(initials: thread.initials, imageUrl: thread.masterAvatar),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            thread.masterName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              height: 18 / 15,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                        if (thread.verified) ...[
                          const SizedBox(width: 4),
                          AppSvgIcon(context.appSvgs.verified, size: 14, tint: false),
                        ],
                        const Spacer(),
                        const SizedBox(width: 6),
                        Text(
                          _time(s, thread.lastAt),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: unread ? FontWeight.w600 : FontWeight.w500,
                            color: unread ? c.primary : c.hint,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (media) ...[
                          AppSvgIcon(context.appSvgs.image, size: 14, color: c.textSecondary),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(
                            thread.lastFromMe ? '${s.youPrefix}: $body' : body,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              height: 16 / 13,
                              fontWeight: unread ? FontWeight.w600 : FontWeight.w400,
                              color: unread ? c.textPrimary : c.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (unread)
                          Container(
                            width: 20,
                            height: 20,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
                            child: Text(
                              '${thread.unread}',
                              style: const TextStyle(
                                fontSize: 11,
                                height: 1,
                                fontWeight: FontWeight.w700,
                                color: AppColors.cFFFFFF,
                              ),
                            ),
                          )
                        else if (thread.lastFromMe)
                          // Suhbatdagidek: ✓ yuborildi · ✓✓ usta o'qidi.
                          Icon(
                            thread.lastRead ? Icons.done_all : Icons.done,
                            size: 16,
                            color: c.primary,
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
    );
  }
}
