import '../../../../src.dart';

/// Xizmatlar ro'yxati. Pastki navigatsiyadagi "Xizmatlar" tabi sifatida ham,
/// kategoriya/qidiruv natijasi sifatida (push) ham ishlatiladi.
class ServicesPage extends StatelessWidget {
  final int? initialCategoryId;
  final String? initialKeywords;
  final String? title;

  const ServicesPage({
    super.key,
    this.initialCategoryId,
    this.initialKeywords,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<ServicesBloc>()
            ..add(ServicesStarted(
              categoryId: initialCategoryId,
              keywords: initialKeywords,
            )),
        ),
        BlocProvider(
          // lazy: false — kategoriyalar sahifa ochilganda (keshdan yoki bitta
          // so'rov bilan) yuklanadi. Aks holda blok faqat filtr tugmasi
          // bosilganda yaratilib, so'rov o'shanda ketardi va oyna ochilganda
          // kategoriyalar hali tayyor bo'lmasdi.
          lazy: false,
          create: (_) => sl<CategoriesBloc>()..add(const CategoriesRequested()),
        ),
      ],
      child: _ServicesView(
        title: title,
        categoryId: initialCategoryId,
        initialKeywords: initialKeywords,
      ),
    );
  }
}

enum _ServicesSort { popular, cheap, expensive }

class _ServicesView extends StatefulWidget {
  final String? title;
  final int? categoryId;
  final String? initialKeywords;

  const _ServicesView({this.title, this.categoryId, this.initialKeywords});

  @override
  State<_ServicesView> createState() => _ServicesViewState();
}

class _ServicesViewState extends State<_ServicesView> {
  final ScrollController _scroll = ScrollController();
  late final TextEditingController _search =
      TextEditingController(text: widget.initialKeywords ?? '');

  /// Kategoriya sahifasidagi subkategoriya chipi (`null` — Barchasi).
  int? _subId;
  /// Joriy tartib — [ServicesBloc] filtridan (`sort`).
  _ServicesSort get _sort => switch (context.read<ServicesBloc>().state.filter.sort) {
        'price_asc' => _ServicesSort.cheap,
        'price_desc' => _ServicesSort.expensive,
        _ => _ServicesSort.popular,
      };

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    _search.dispose();
    super.dispose();
  }

  /// Ro'yxat oxiriga shuncha karta qolganda keyingi sahifa so'raladi —
  /// foydalanuvchi oxirgi kartaga yetguncha yangilari kelib ulguradi.
  static const int _prefetchItems = 6;

  /// Oxirgi karta ko'rinishidan oldin keyingi sahifani so'rash (skroll bo'yicha):
  /// qolgan masofa ~1.5 ekrandan kam bo'lsa.
  void _onScroll() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.extentAfter < position.viewportDimension * 1.5) {
      _requestNextPage();
    }
  }

  /// Blok o'zi takroriy so'rovlarni to'xtatadi (`loadingMore` / `hasMore`).
  void _requestNextPage() {
    final bloc = context.read<ServicesBloc>();
    final state = bloc.state;
    if (!state.hasMore || state.loadingMore || state.loadMoreFailed) return;
    bloc.add(const ServicesNextPageRequested());
  }

  void _applyFilter({int? categoryId, required bool keepCategory}) {
    final bloc = context.read<ServicesBloc>();
    // ServicesState.copyWith null'ni "o'zgarmasin" deb tushunadi, shuning uchun
    // ServicesStarted orqali to'liq qayta boshlaymiz.
    bloc.add(
      ServicesStarted(
        categoryId: keepCategory ? bloc.state.categoryId : categoryId,
        keywords: _search.text.trim().isEmpty ? null : _search.text.trim(),
        filter: bloc.state.filter,
      ),
    );
  }

  /// Kategoriya sahifasi (push): `/category/:id`. Aks holda — pastki menyu tabi.
  bool get _isCategoryPage => widget.title != null || widget.categoryId != null;

  /// Sarlavha: berilgan yoki kategoriyalar ro'yxatidan id bo'yicha.
  String _shortTitleOf(BuildContext context) {
    final id = widget.categoryId;
    for (final c in context.watch<CategoriesBloc>().state.categories) {
      if (c.id == id) return c.shortTitleOf(context.lang);
    }
    return _titleOf(context);
  }

  String _titleOf(BuildContext context) {
    final given = widget.title;
    if (given != null) return given;
    final id = widget.categoryId;
    for (final c in context.watch<CategoriesBloc>().state.categories) {
      if (c.id == id) return c.titleOf(context.lang);
    }
    return context.s.services;
  }

  Future<void> _pickSort() async {
    final s = context.s;
    final result = await showGlassSheet<_ServicesSort>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        minimum: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SheetHeader(title: s.sort, showClose: true),
              const SizedBox(height: 12),
              for (final (value, label) in [
                (_ServicesSort.popular, s.sortPopular),
                (_ServicesSort.cheap, s.sortCheap),
                (_ServicesSort.expensive, s.sortExpensive),
              ])
                SelectableTile(
                  title: label,
                  selected: _sort == value,
                  onTap: () => Navigator.of(sheetContext).pop(value),
                ),
            ],
          ),
        ),
      ),
    );
    if (result == null || !mounted || result == _sort) return;
    // Tartib serverda (`sort`): butun ro'yxat qaytadan, birinchi sahifadan.
    final bloc = context.read<ServicesBloc>();
    bloc.add(ServicesStarted(
      categoryId: bloc.state.categoryId,
      keywords: bloc.state.keywords,
      filter: bloc.state.filter.withSort(switch (result) {
        _ServicesSort.popular => 'popular',
        _ServicesSort.cheap => 'price_asc',
        _ServicesSort.expensive => 'price_desc',
      }),
    ));
  }

  List<ServiceEntity> _visible(List<ServiceEntity> all) => _subId == null
      ? all
      : all.where((e) => e.subCategoryId == _subId).toList();

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final isCategory = _isCategoryPage;
    return Scaffold(
      appBar: JobbankAppBar(
        title: isCategory ? _titleOf(context) : s.services,
        actions: isCategory
            ? [
                IconButton(
                  tooltip: s.search,
                  icon: AppSvgIcon(context.appSvgs.search, size: 22),
                  onPressed: () => context.push(AppRoutes.search),
                ),
              ]
            : null,
      ),
      body: Column(
        children: [
          if (!isCategory)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: TextField(
                        controller: _search,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _applyFilter(keepCategory: true),
                        decoration: InputDecoration(
                          hintText: s.servicesSearchHint,
                          contentPadding: EdgeInsets.zero,
                          prefixIcon: AppSvgIcon(context.appSvgs.search, color: context.color.hint),
                          suffixIcon: ValueListenableBuilder<TextEditingValue>(
                            valueListenable: _search,
                            builder: (_, value, __) => value.text.isEmpty
                                ? const SizedBox.shrink()
                                : IconButton(
                                    icon: AppSvgIcon(context.appSvgs.closeSmall),
                                    onPressed: () {
                                      _search.clear();
                                      _applyFilter(keepCategory: true);
                                    },
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const _FilterButton(),
                ],
              ),
            ),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _buildList() {
    return BlocBuilder<ServicesBloc, ServicesState>(
      builder: (context, state) {
        final s = context.s;
        if (state.status == ServicesStatus.loading && state.services.isEmpty) {
          return const ServicesGridLoadingSkeleton();
        }
        Future<void> refresh() => refreshAndWait(
              (done) => context.read<ServicesBloc>().add(ServicesRefreshed(done: done)),
            );
        if (state.status == ServicesStatus.failure && state.services.isEmpty) {
          return AppRefresh.fill(
            onRefresh: refresh,
            child: ErrorView(
              message: state.error ?? s.errorGeneric,
              onRetry: () => context.read<ServicesBloc>().add(
                    ServicesStarted(
                      categoryId: state.categoryId,
                      keywords: state.keywords,
                    ),
                  ),
            ),
          );
        }
        if (state.services.isEmpty) {
          return AppRefresh.fill(
            onRefresh: refresh,
            child: EmptyView(
              icon: context.appSvgs.searchBulk,
              title: s.servicesNotFound,
            ),
          );
        }

        final services = _visible(state.services);
        final bottomInset = MediaQuery.paddingOf(context).bottom;
        final header = _isCategoryPage
            ? _categoryHeader(context, state, services.length)
            : _tabHeader(context, state);

        return AppRefresh(
          onRefresh: refresh,
          child: LayoutBuilder(
            builder: (context, constraints) => CustomScrollView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  sliver: SliverToBoxAdapter(child: header),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 24 + bottomInset),
                  sliver: SliverGrid.builder(
                    gridDelegate: ServiceGridCard.delegate(constraints.maxWidth),
                    itemCount: services.length,
                    itemBuilder: (context, index) {
                      // Oxirgi kartalar qurilayotganda (ekran to'lmagan bo'lsa
                      // ham) keyingi sahifa oldindan so'raladi.
                      if (index >= services.length - _prefetchItems) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) _requestNextPage();
                        });
                      }
                      return ServiceGridCard(service: services[index]);
                    },
                  ),
                ),
                if (state.hasMore && state.loadMoreFailed)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16, 0, 16, 24 + bottomInset),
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
        );
      },
    );
  }

  /// "10 ta xizmat ……… ● 2 tasida hozircha usta yo'q".
  Widget _tabHeader(BuildContext context, ServicesState state) {
    final s = context.s;
    final c = context.color;
    final total = state.totalCount > 0 ? state.totalCount : state.services.length;
    final unavailable = state.services.where((e) => !e.isAvailable).length;
    return Row(
      children: [
        Text(s.servicesTotal(total), style: context.textTheme.titleSmall),
        const Spacer(),
        if (unavailable > 0) ...[
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: c.warning, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            s.unavailableCount(unavailable),
            style: context.appTextTheme.labelMedium.copyWith(
              color: c.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }

  /// Kategoriya sahifasi: gradient hero, subkategoriya chiplari, soni va saralash.
  Widget _categoryHeader(BuildContext context, ServicesState state, int visibleCount) {
    final s = context.s;
    final c = context.color;
    CategoryEntity? category;
    for (final e in state.services) {
      if (e.category != null) {
        category = e.category;
        break;
      }
    }
    final masters = <int>{
      for (final e in state.services)
        if (e.provider != null && e.provider!.isVerified) e.provider!.id,
    };
    final total = state.totalCount > 0 ? state.totalCount : state.services.length;
    const white = AppColors.cFFFFFF;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: context.radius.card,
            // Figma 1.6: yorug' — #2563EB→#1D4ED8, tungi — #1D4ED8→#1E40AF.
            gradient: LinearGradient(
              colors: context.isDarkMode
                  ? const [AppColors.c1D4ED8, AppColors.c1E40AF]
                  : const [AppColors.c2563EB, AppColors.c1D4ED8],
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      // "Santexnika Xizmati xizmatlari" bo'lmasin — qisqa nom.
                      s.categoryServicesTitle(_shortTitleOf(context)),
                      style: context.appTextTheme.headlineLarge.copyWith(
                        color: white,
                        height: 29 / 22,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      // Tasdiqlangan usta topilmasa "0 ta" yozilmaydi.
                      masters.isEmpty
                          ? s.servicesCountLabel(total)
                          : s.categoryHeroStats(total, masters.length),
                      style: context.textTheme.bodySmall?.copyWith(color: white),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Image.asset(CategoryVisuals.pngOf(context, category), width: 64, height: 64),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Text(
              s.servicesFound(_subId == null ? total : visibleCount),
              style: context.textTheme.titleSmall?.copyWith(color: c.textSecondary),
            ),
            const Spacer(),
            GestureDetector(
              onTap: _pickSort,
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: [
                  AppSvgIcon(context.appSvgs.filter, size: 18, color: c.primary),
                  const SizedBox(width: 8),
                  Text(
                    s.sort,
                    style: context.appTextTheme.labelLarge.copyWith(color: c.primary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Qidiruv maydoni o'ng tomonidagi filtr tugmasi. Kategoriya tanlangan bo'lsa
/// nuqta (badge) bilan belgilanadi.
class _FilterButton extends StatelessWidget {
  const _FilterButton();

  Future<void> _open(BuildContext context) async {
    final categoriesBloc = context.read<CategoriesBloc>();
    final servicesBloc = context.read<ServicesBloc>();
    // Kategoriyalar hali kelmagan bo'lsa (yoki xato bo'lgan bo'lsa) — qayta so'raymiz.
    if (categoriesBloc.state.categories.isEmpty &&
        categoriesBloc.state.status != CategoriesStatus.loading) {
      categoriesBloc.add(const CategoriesRequested());
    }
    final current = servicesBloc.state;
    final result = await ServicesFilterSheet.show(
      context,
      categoriesBloc: categoriesBloc,
      initial: current.filter,
      keywords: current.keywords,
      // Joriy filtr natijalari soni allaqachon ma'lum — oyna ochilganda
      // so'rov ketmaydi.
      initialCount: current.status == ServicesStatus.success ? current.totalCount : null,
    );
    if (result == null) return;
    servicesBloc.add(ServicesStarted(
      categoryId: servicesBloc.state.categoryId,
      keywords: servicesBloc.state.keywords,
      // Filtr oynasi tartibni bilmaydi — joriy tartib saqlanadi.
      filter: result.withSort(current.filter.sort),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    return BlocBuilder<ServicesBloc, ServicesState>(
      buildWhen: (a, b) => a.filter != b.filter,
      builder: (context, state) {
        final active = state.filter.isNotEmpty;
        return GestureDetector(
          onTap: () => _open(context),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: colors.primaryLight,
              borderRadius: context.radius.button,
              border: Border.all(color: colors.primary),
            ),
            child: Stack(
              children: [
                Center(
                  child: AppSvgIcon(context.appSvgs.filter, size: 22, color: colors.primary),
                ),
                if (active)
                  Positioned(
                    right: 2,
                    top: 2,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.surface, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
