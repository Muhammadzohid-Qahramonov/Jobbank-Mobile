import 'dart:async';

import '../../../../src.dart';

/// Alohida qidiruv sahifasi (bosh sahifadagi 🔍 tugmasidan ochiladi).
///
/// Yozish to'xtagach (debounce) qidiradi va natijalarni 3 ta tabda ko'rsatadi:
/// **Barchasi** (xodimlar + xizmatlar), **Xizmatlar**, **Xodimlar**.
class SearchPage extends StatelessWidget {
  final String? initialQuery;

  const SearchPage({super.key, this.initialQuery});

  @override
  Widget build(BuildContext context) {
    final query = initialQuery?.trim() ?? '';
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final bloc = sl<ServicesBloc>();
            if (query.isNotEmpty) bloc.add(ServicesStarted(keywords: query));
            return bloc;
          },
        ),
        BlocProvider(
          create: (_) {
            final bloc = sl<ProviderSearchBloc>();
            if (query.isNotEmpty) bloc.add(ProviderSearchRequested(query));
            return bloc;
          },
        ),
      ],
      child: _SearchView(initialQuery: query),
    );
  }
}

class _SearchView extends StatefulWidget {
  final String initialQuery;

  const _SearchView({required this.initialQuery});

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView>
    with SingleTickerProviderStateMixin {
  static const _debounce = Duration(milliseconds: 450);

  late final TextEditingController _controller =
      TextEditingController(text: widget.initialQuery);
  late final TabController _tabs = TabController(length: 2, vsync: this);
  Timer? _timer;
  late String _query = widget.initialQuery;
  final RecentSearchesStore _recentStore = sl<RecentSearchesStore>();
  late List<String> _recent = _recentStore.read();
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _tabs.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _timer?.cancel();
    _timer = Timer(_debounce, () => _submit(value));
  }

  void _submit(String value) {
    _timer?.cancel();
    final q = value.trim();
    if (q == _query) return;
    setState(() => _query = q);
    if (q.isEmpty) return;
    _recentStore.add(q).then((items) {
      if (mounted) setState(() => _recent = items);
    });
    context.read<ServicesBloc>().add(ServicesStarted(keywords: q));
    context.read<ProviderSearchBloc>().add(ProviderSearchRequested(q));
  }

  void _useSuggestion(String text) {
    _controller
      ..text = text
      ..selection = TextSelection.collapsed(offset: text.length);
    _submit(text);
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final hasQuery = _query.isNotEmpty;
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(64 + (hasQuery ? 60 : 0)),
        child: Material(
          color: c.appBar,
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Dizayn: SearchHeader — orqaga tugmasi + 48px qidiruv maydoni.
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).maybePop(),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: hasQuery ? Colors.transparent : c.surface,
                            borderRadius: context.radius.iconButton,
                          ),
                          child: AppSvgIcon(context.appSvgs.arrowLeft, size: 22, color: c.textPrimary),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ListenableBuilder(
                          listenable: _focus,
                          builder: (context, _) => Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: c.surface,
                              borderRadius: context.radius.textField,
                              border: Border.all(
                                color: _focus.hasFocus ? c.primary : c.border,
                                width: _focus.hasFocus ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                AppSvgIcon(
                                  context.appSvgs.search,
                                  size: 20,
                                  color: _focus.hasFocus ? c.primary : c.hint,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: _controller,
                                    focusNode: _focus,
                                    autofocus: widget.initialQuery.isEmpty,
                                    textInputAction: TextInputAction.search,
                                    onChanged: _onChanged,
                                    onSubmitted: _submit,
                                    style: context.textTheme.bodyLarge,
                                    decoration: InputDecoration(
                                      hintText: s.homeSearchHint.replaceAll('...', ''),
                                      isCollapsed: true,
                                      filled: false,
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                    ),
                                  ),
                                ),
                                ValueListenableBuilder<TextEditingValue>(
                                  valueListenable: _controller,
                                  builder: (_, value, __) => value.text.isEmpty
                                      ? const SizedBox.shrink()
                                      : GestureDetector(
                                          onTap: () {
                                            _controller.clear();
                                            _submit('');
                                          },
                                          child: AppSvgIcon(
                                            context.appSvgs.closeSmall,
                                            size: 18,
                                            color: c.hint,
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasQuery)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: AppTabBar(
                      controller: _tabs,
                      labels: [s.services, s.providersTab],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      body: hasQuery
          ? TabBarView(
              controller: _tabs,
              children: [
                const _ServicesResultsTab(),
                const _ProvidersResultsTab(),
              ],
            )
          : _Suggestions(
              recent: _recent,
              onSelected: _useSuggestion,
              onRemoveRecent: (q) async {
                final items = await _recentStore.remove(q);
                if (mounted) setState(() => _recent = items);
              },
              onClearRecent: () async {
                await _recentStore.clear();
                if (mounted) setState(() => _recent = const []);
              },
            ),
    );
  }
}

// ============================================================================
// Qidiruv bo'sh (dizayn 1.3): so'nggi qidiruvlar, ommabop so'rovlar,
// kategoriyalar va AI yordamchi taklifi.
// ============================================================================

class _Suggestions extends StatelessWidget {
  final List<String> recent;
  final ValueChanged<String> onSelected;
  final ValueChanged<String> onRemoveRecent;
  final VoidCallback onClearRecent;

  const _Suggestions({
    required this.recent,
    required this.onSelected,
    required this.onRemoveRecent,
    required this.onClearRecent,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final sectionTitle = context.appTextTheme.sectionTitle.copyWith(height: 23 / 18);
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      children: [
        if (recent.isNotEmpty) ...[
          Row(
            children: [
              Expanded(child: Text(s.recentSearches, style: sectionTitle)),
              GestureDetector(
                onTap: onClearRecent,
                child: Text(
                  s.reset,
                  style: context.appTextTheme.labelLarge.copyWith(color: c.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (final q in recent)
            InkWell(
              onTap: () => onSelected(q),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    AppSvgIcon(context.appSvgs.timeCircle, size: 20, color: c.hint),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(q, style: context.textTheme.bodyLarge),
                    ),
                    GestureDetector(
                      onTap: () => onRemoveRecent(q),
                      child: AppSvgIcon(context.appSvgs.closeSmall, size: 18, color: c.hint),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
        ],
        Row(
          children: [
            AppSvgIcon(context.appSvgs.graph, size: 20, color: c.primary),
            const SizedBox(width: 8),
            Text(s.popularQueries, style: sectionTitle),
          ],
        ),
        const SizedBox(height: 12),
        // `GET /public/search/popular` (sessiyada bir marta); xatoda — ilovadagi ro'yxat.
        FutureBuilder<List<String>>(
          future: _popularQueries(),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox(height: 32);
            }
            final items = snapshot.data;
            final list = (items == null || items.isEmpty) ? s.popularQueryList : items;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final q in list) AppChip(label: q, onTap: () => onSelected(q)),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        Text(s.byCategories, style: sectionTitle),
        const SizedBox(height: 12),
        // Figma 1.3: bosh sahifadagi kabi 3×2 fotosuratli kategoriyalar.
        // Kategoriya kartasi bosilgandagina (keshdan) aniqlanadi — so'rov yo'q.
        const MainServicesGrid(spacing: 8, runSpacing: 10),
        const SizedBox(height: 24),
        Material(
          color: c.primary.withValues(alpha: 0.08),
          borderRadius: context.radius.card,
          child: InkWell(
            borderRadius: context.radius.card,
            onTap: () => AssistantChatSheet.show(context),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Image.asset(context.appPngs.robot, width: 48, height: 48),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.aiHintTitle, style: context.textTheme.titleSmall),
                        const SizedBox(height: 4),
                        Text(s.aiHintText, style: context.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  AppSvgIcon(context.appSvgs.arrowRight, size: 20, color: c.primary),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// "Xizmatlar": barcha natijalar, 2 ustunli grid, sahifalab yuklash.
// ============================================================================

class _ServicesResultsTab extends StatelessWidget {
  const _ServicesResultsTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ServicesBloc, ServicesState>(
      builder: (context, state) {
        final s = context.s;
        if (state.status == ServicesStatus.initial ||
            (state.status == ServicesStatus.loading && state.services.isEmpty)) {
          return const SearchResultsLoadingSkeleton();
        }
        Future<void> refresh() => refreshAndWait(
              (done) => context.read<ServicesBloc>().add(ServicesRefreshed(done: done)),
            );
        if (state.status == ServicesStatus.failure && state.services.isEmpty) {
          return AppRefresh.fill(
            onRefresh: refresh,
            child: ErrorView(
              message: state.error ?? s.errorGeneric,
              onRetry: () => context
                  .read<ServicesBloc>()
                  .add(ServicesStarted(keywords: state.keywords)),
            ),
          );
        }
        if (state.services.isEmpty) {
          return AppRefresh.fill(
            onRefresh: refresh,
            child: EmptyView(icon: context.appSvgs.searchBulk, title: s.servicesNotFound),
          );
        }
        // Keyingi sahifa oxirgi kartaga yetmasdan (~1.5 ekran qolganda) so'raladi.
        void nextPage() {
          final bloc = context.read<ServicesBloc>();
          final st = bloc.state;
          if (!st.hasMore || st.loadingMore || st.loadMoreFailed) return;
          bloc.add(const ServicesNextPageRequested());
        }

        return NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.extentAfter < n.metrics.viewportDimension * 1.5) nextPage();
            return false;
          },
          child: LayoutBuilder(
            builder: (context, constraints) => AppRefresh(
              onRefresh: refresh,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverToBoxAdapter(
                    child: _ResultsHeader(s.servicesFound(state.totalCount)),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    sliver: SliverGrid.builder(
                      gridDelegate: ServiceGridCard.delegate(constraints.maxWidth),
                      itemCount: state.services.length,
                      itemBuilder: (context, index) {
                        if (index >= state.services.length - 6) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (context.mounted) nextPage();
                          });
                        }
                        return ServiceGridCard(service: state.services[index]);
                      },
                    ),
                  ),
                  if (state.hasMore && state.loadMoreFailed)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        child: Center(
                          child: TextButton(
                            onPressed: () => context
                                .read<ServicesBloc>()
                                .add(const ServicesNextPageRequested(retry: true)),
                            child: Text(s.retry),
                          ),
                        ),
                      ),
                    )
                  else if (state.hasMore)
                    const SliverToBoxAdapter(
                      child: ServiceGridSkeleton(
                        count: 2,
                        padding: EdgeInsets.fromLTRB(16, 0, 16, 24),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ============================================================================
// "Xodimlar": ustalar ro'yxati — bosilganda profil ochiladi.
// ============================================================================

class _ProvidersResultsTab extends StatelessWidget {
  const _ProvidersResultsTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProviderSearchBloc, ProviderSearchState>(
      builder: (context, state) {
        final s = context.s;
        if (state.status == RequestStatus.initial ||
            state.status == RequestStatus.loading) {
          return const AppSkeleton.zone(
            child: SkeletonList(count: 5, item: SkeletonListTile(avatar: 48)),
          );
        }
        Future<void> refresh() => refreshAndWait(
              (done) => context
                  .read<ProviderSearchBloc>()
                  .add(ProviderSearchRequested(state.keywords, done: done)),
            );
        if (state.status == RequestStatus.failure && state.items.isEmpty) {
          return AppRefresh.fill(
            onRefresh: refresh,
            child: ErrorView(
              message: state.error ?? s.errorGeneric,
              onRetry: () => context
                  .read<ProviderSearchBloc>()
                  .add(ProviderSearchRequested(state.keywords)),
            ),
          );
        }
        if (state.items.isEmpty) {
          return AppRefresh.fill(
            onRefresh: refresh,
            child: EmptyView(icon: context.appSvgs.searchBulk, title: s.providersNotFound),
          );
        }
        return AppRefresh(
          onRefresh: refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: _ResultsHeader(s.providersFound(state.items.length)),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList.separated(
                  itemCount: state.items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => ProviderTile(item: state.items[index]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// "24 ta xizmat topildi" / "4 ta xodim topildi" sarlavhasi (dizayn 1.4 / 1.4b).
class _ResultsHeader extends StatelessWidget {
  final String text;

  const _ResultsHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(text, style: context.appTextTheme.sectionTitle),
        ),
      ),
    );
  }
}

/// Ommabop qidiruvlar bir marta olinadi (data source ham keshlaydi).
Future<List<String>>? _popularFuture;

Future<List<String>> _popularQueries() => _popularFuture ??=
    sl<GetPopularSearchesUseCase>()(const NoParams()).then(
      (result) => result.fold((_) {
        _popularFuture = null; // keyingi ochilishda qayta urinadi
        return const <String>[];
      }, (items) => items),
    );
