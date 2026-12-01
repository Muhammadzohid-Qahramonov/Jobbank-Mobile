import 'dart:async';

import 'package:flutter/services.dart';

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
  /// Yuborilgan so'rov va oxirgi qidiruvlar.
  late final _search = SearchQueryCubit(sl<RecentSearchesStore>(), initialQuery: widget.initialQuery);
  String get _query => _search.state.query;
  List<String> get _recent => _search.state.recent;
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _search.close();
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
    if (!_search.submit(q) || q.isEmpty) return;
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
  Widget build(BuildContext context) => BlocBuilder<SearchQueryCubit, SearchQueryState>(
        bloc: _search,
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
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
              // Qator animatsiya bilan yig'ilgach chaqiriladi: ro'yxat darhol
              // yangilanadi, xotiraga yozish esa orqada.
              onRemoveRecent: _search.removeRecent,
              onClearRecent: _search.clearRecent,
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
        // So'nggi qidiruvlar: o'chirilgan qator animatsiya bilan yig'iladi,
        // bo'lim butunlay bo'shasa — sarlavha ham silliq yo'qoladi.
        AnimatedSize(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: recent.isEmpty
              ? const SizedBox(width: double.infinity)
              : _RecentSearches(
                  items: recent,
                  title: Text(s.recentSearches, style: sectionTitle),
                  onSelected: onSelected,
                  onRemove: onRemoveRecent,
                  onClear: onClearRecent,
                ),
        ),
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

/// So'nggi qidiruvlar ro'yxati. ✕ bosilganda qator chapga surilib, xira
/// tortib yig'iladi — ostidagi qatorlar joyini silliq egallaydi; animatsiya
/// tugagach [onRemove] chaqiriladi. "Tozalash" — hamma qator birga yig'iladi.
class _RecentSearches extends StatefulWidget {
  final List<String> items;
  final Widget title;
  final ValueChanged<String> onSelected;
  final ValueChanged<String> onRemove;
  final VoidCallback onClear;

  const _RecentSearches({
    required this.items,
    required this.title,
    required this.onSelected,
    required this.onRemove,
    required this.onClear,
  });

  @override
  State<_RecentSearches> createState() => _RecentSearchesState();
}

class _RecentSearchesState extends State<_RecentSearches> {
  /// Yig'ilayotgan qatorlar.
  final _removal = RecentRemovalCubit();
  Set<String> get _removing => _removal.state.removing;
  bool get _clearing => _removal.state.clearing;
  bool _cleared = false;

  @override
  void dispose() {
    _removal.close();
    super.dispose();
  }

  void _remove(String q) {
    if (_clearing || _removing.contains(q)) return;
    HapticFeedback.selectionClick();
    _removal.remove(q);
  }

  void _clear() {
    if (_clearing) return;
    HapticFeedback.selectionClick();
    _removal.clear();
  }

  void _collapsed(String q) {
    if (!mounted) return;
    if (_clearing) {
      // Hammasi bir vaqtda yig'iladi — birinchisi tugaganda ro'yxat tozalanadi.
      if (!_cleared) {
        _cleared = true;
        widget.onClear();
      }
      return;
    }
    _removal.collapsed(q);
    widget.onRemove(q);
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<RecentRemovalCubit, RecentRemovalState>(
        bloc: _removal,
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    final c = context.color;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: widget.title),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _clear,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  context.s.reset,
                  style: context.appTextTheme.labelLarge.copyWith(color: c.primary),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        for (final q in widget.items)
          _CollapsibleRow(
            key: ValueKey(q),
            collapsing: _clearing || _removing.contains(q),
            onCollapsed: () => _collapsed(q),
            child: InkWell(
              onTap: () => widget.onSelected(q),
              child: Row(
                children: [
                  AppSvgIcon(context.appSvgs.timeCircle, size: 20, color: c.hint),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(q, style: context.textTheme.bodyLarge),
                    ),
                  ),
                  // ✕ — kattaroq bosish maydoni (44×44), qator bosilib ketmasin.
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _remove(q),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: AppSvgIcon(context.appSvgs.closeSmall, size: 18, color: c.hint),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 24),
      ],
    );
  }
}

/// Qatorni animatsiya bilan yig'ish: chapga surilish + xiralashish, so'ng
/// balandlik nolga tushadi (pastdagilar yuqoriga silliq ko'tariladi).
class _CollapsibleRow extends StatefulWidget {
  final bool collapsing;
  final VoidCallback onCollapsed;
  final Widget child;

  const _CollapsibleRow({
    super.key,
    required this.collapsing,
    required this.onCollapsed,
    required this.child,
  });

  @override
  State<_CollapsibleRow> createState() => _CollapsibleRowState();
}

class _CollapsibleRowState extends State<_CollapsibleRow> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );

  @override
  void didUpdateWidget(covariant _CollapsibleRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.collapsing && !oldWidget.collapsing) {
      _controller.reverse().whenComplete(() {
        if (mounted) widget.onCollapsed();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 1 → 0: avval suriladi va xiralashadi, keyin balandlik yig'iladi.
    final fade = CurvedAnimation(parent: _controller, curve: const Interval(0.45, 1, curve: Curves.easeOut));
    final slide = Tween<Offset>(begin: const Offset(-0.25, 0), end: Offset.zero).animate(fade);
    final size = CurvedAnimation(parent: _controller, curve: const Interval(0, 0.6, curve: Curves.easeInOutCubic));
    return SizeTransition(
      sizeFactor: size,
      axisAlignment: -1,
      child: FadeTransition(
        opacity: fade,
        child: SlideTransition(position: slide, child: widget.child),
      ),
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
