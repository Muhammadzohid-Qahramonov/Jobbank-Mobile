import '../../../../src.dart';

/// Biz haqimizda (dizayn 6.5): gradient hero (statistika bilan), missiya va
/// 2×2 qadriyatlar kartalari.
class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  final _cubit = AboutCubit(sl<Dio>())..loadStats();

  /// Server matni (`/public/pages/about`) — kiritilmagan bo'lsa ilovadagi matn.
  AppPage? get _about => _cubit.state.about;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cubit.loadAbout(context.lang);
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  /// Pastga tortib yangilash — statistika serverdan qayta olinadi.
  Future<void> _refresh() => _cubit.loadStats(force: true);

  @override
  Widget build(BuildContext context) => BlocBuilder<AboutCubit, AboutState>(
        bloc: _cubit,
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    const white = AppColors.cFFFFFF;
    final values = [
      (context.appSvgs.show, c.primary, s.transparencyTitle, s.transparencyShort),
      (context.appSvgs.lightning, c.warning, s.innovationTitle, s.innovationShort),
      (context.appSvgs.heartBold, c.favorite, s.customerTitle, s.customerShort),
      (context.appSvgs.graph, c.success, s.growthTitle, s.growthShort),
    ];

    return Scaffold(
      // Liquid Glass: kontent shisha panel ortidan o'tadi.
      extendBodyBehindAppBar: true,
      appBar: JobbankAppBar(title: s.about),
      body: AppRefresh(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16, 12 + JobbankAppBar.topInset(context), 16, 24),
          children: [
            // ---------- Hero ----------
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: context.radius.card,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    context.isDarkMode ? AppColors.c1D4ED8 : AppColors.c2563EB,
                    AppColors.c113399,
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: white.withValues(alpha: 0.2),
                          borderRadius: context.radius.small,
                        ),
                        child: AppSvgIcon(context.appSvgs.location, size: 18, color: white),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Jobbank.uz',
                        style: context.textTheme.titleLarge?.copyWith(color: white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    s.aboutSubtitle,
                    style: context.textTheme.bodyMedium?.copyWith(color: white),
                  ),
                  const SizedBox(height: 14),
                  // Statistika — `GET /public/stats` (kelguncha "—").
                  Builder(
                    builder: (context) {
                      final stats = _cubit.state.stats;
                      return Row(
                    children: [
                      for (final (i, (value, label)) in [
                        (stats == null ? '—' : PublicStats.rounded(stats.providersCount), s.statMasters),
                        (stats == null ? '—' : PublicStats.rounded(stats.ordersCount), s.statOrders),
                        (stats == null ? '—' : stats.averageRating.toStringAsFixed(1), s.statRating),
                      ].indexed) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  value,
                                  style: context.textTheme.titleMedium?.copyWith(color: white),
                                ),
                                Text(
                                  label,
                                  style: context.appTextTheme.labelSmall.copyWith(color: white),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // ---------- Missiya ----------
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: context.radius.card,
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_about == null) ...[
                    Text(s.missionTitle, style: context.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(s.missionText, style: context.textTheme.bodySmall),
                  ] else
                    for (final (i, section) in _about!.sections.indexed) ...[
                      if (i > 0) const SizedBox(height: 12),
                      if (section.title.isNotEmpty) ...[
                        Text(section.title, style: context.textTheme.titleMedium),
                        const SizedBox(height: 8),
                      ],
                      if (section.body.isNotEmpty)
                        Text(section.body, style: context.textTheme.bodySmall),
                    ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            // ---------- Qadriyatlar (2×2) ----------
            LayoutBuilder(
              builder: (context, constraints) {
                final width = (constraints.maxWidth - 10) / 2;
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final (icon, color, title, text) in values)
                      Container(
                        width: width,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: context.radius.card,
                          border: Border.all(color: c.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: AppSvgIcon(icon, size: 18, color: color),
                            ),
                            const SizedBox(height: 8),
                            Text(title, style: context.textTheme.titleSmall),
                            const SizedBox(height: 8),
                            Text(text, style: context.textTheme.bodySmall),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 14),
            InfoCard(
              icon: context.appSvgs.shieldDone,
              title: s.whyUsTitle,
              text: s.whyUsText,
            ),
          ],
        ),
      ),
    );
  }
}
