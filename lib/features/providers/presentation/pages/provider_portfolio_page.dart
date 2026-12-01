import '../../../../src.dart';

/// Ustaning to'liq portfoliosi: `GET /public/providers/{id}/portfolio`
/// (sahifalab, 12 tadan).
class ProviderPortfolioPage extends StatefulWidget {
  final ProviderEntity provider;

  const ProviderPortfolioPage({super.key, required this.provider});

  static Future<void> open(BuildContext context, ProviderEntity provider) =>
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(builder: (_) => ProviderPortfolioPage(provider: provider)),
      );

  @override
  State<ProviderPortfolioPage> createState() => _ProviderPortfolioPageState();
}

class _ProviderPortfolioPageState extends State<ProviderPortfolioPage> {
  final _scroll = ScrollController();
  late final _portfolio = PortfolioCubit(sl<GetProviderPortfolioUseCase>(), widget.provider.id);

  List<PortfolioItemEntity> get _items => _portfolio.state.items;
  bool get _hasMore => _portfolio.state.hasMore;
  bool get _loading => _portfolio.state.loading;
  String? get _error => _portfolio.state.error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < _scroll.position.viewportDimension * 1.5) _load();
    });
    _load();
  }

  @override
  void dispose() {
    _portfolio.close();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load({bool retry = false}) => _portfolio.loadMore(retry: retry);

  Future<void> _refresh() => _portfolio.refresh();

  @override
  Widget build(BuildContext context) => BlocConsumer<PortfolioCubit, PortfolioState>(
        bloc: _portfolio,
        listenWhen: (a, b) => a.toastSeq != b.toastSeq,
        listener: (context, state) {
          final message = state.toast;
          if (message != null) AppToast.error(context, message);
        },
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    final s = context.s;
    final Widget body;
    if (_items.isEmpty && _error != null) {
      body = AppRefresh.fill(
        onRefresh: _refresh,
        child: ErrorView(message: _error!, onRetry: () => _load(retry: true)),
      );
    } else if (_items.isEmpty && _loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_items.isEmpty) {
      body = AppRefresh.fill(
        onRefresh: _refresh,
        child: EmptyView(icon: context.appSvgs.camera, title: s.portfolio),
      );
    } else {
      body = AppRefresh(
        onRefresh: _refresh,
        child: ListView.separated(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16, 16 + JobbankAppBar.topInset(context), 16, 16),
          itemCount: _items.length + (_hasMore ? 1 : 0),
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            if (i >= _items.length) {
              return const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return _PortfolioTile(item: _items[i], providerName: widget.provider.fullName);
          },
        ),
      );
    }
    return Scaffold(
      // Liquid Glass: kontent shisha panel ortidan o'tadi.
      extendBodyBehindAppBar: true,
      appBar: JobbankAppBar(title: '${s.portfolio} · ${widget.provider.fullName}'),
      body: body,
    );
  }
}

class _PortfolioTile extends StatelessWidget {
  final PortfolioItemEntity item;
  final String providerName;

  const _PortfolioTile({required this.item, required this.providerName});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final date = item.createdAt;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: context.radius.card,
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.images.isNotEmpty)
            ReviewPhotosRow(
              photos: item.images,
              onTap: (i) => PhotoViewerPage.open(
                context,
                photos: item.images,
                initialIndex: i,
                title: item.title.isEmpty ? null : item.title,
                subtitle: providerName,
              ),
            ),
          if (item.title.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              item.title,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.textPrimary),
            ),
          ],
          if (item.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(item.description, style: TextStyle(fontSize: 13, height: 1.4, color: c.textSecondary)),
          ],
          if (date != null) ...[
            const SizedBox(height: 6),
            Text(
              '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}',
              style: TextStyle(fontSize: 11, color: c.hint),
            ),
          ],
        ],
      ),
    );
  }
}

/// Profil kartasidagi bitta ish: muqova + sarlavha; bosilsa rasmlar.
class PortfolioThumb extends StatelessWidget {
  final PortfolioItemEntity item;
  final String providerName;

  const PortfolioThumb({super.key, required this.item, required this.providerName});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return GestureDetector(
      onTap: () => PhotoViewerPage.open(
        context,
        photos: item.images,
        title: item.title.isEmpty ? null : item.title,
        subtitle: item.description.isEmpty ? providerName : item.description,
      ),
      child: SizedBox(
        width: 132,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 132,
                height: 96,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppPhoto(item.images.first, cacheWidth: 400),
                    if (item.images.length > 1)
                      Positioned(
                        right: 6,
                        bottom: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.c000000.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '+${item.images.length - 1}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.cFFFFFF,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (item.title.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.textPrimary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
