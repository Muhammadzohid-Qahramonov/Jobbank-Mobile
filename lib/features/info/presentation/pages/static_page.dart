import '../../../../src.dart';

/// Server matnidan olingan statik sahifa (masalan "Maxfiylik siyosati"):
/// `GET /public/pages/{slug}`. Matn hali kiritilmagan bo'lsa (404) yoki
/// yuklab bo'lmasa — sahifa yopiladi va [fallbackUrl] brauzerda ochiladi.
class StaticPage extends StatelessWidget {
  final String slug;
  final String title;
  final String fallbackUrl;

  const StaticPage({
    super.key,
    required this.slug,
    required this.title,
    required this.fallbackUrl,
  });

  static Future<void> open(
    BuildContext context, {
    required String slug,
    required String title,
    required String fallbackUrl,
  }) =>
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          builder: (_) => StaticPage(slug: slug, title: title, fallbackUrl: fallbackUrl),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    return BlocProvider(
      create: (_) => StaticPageCubit(sl<Dio>(), slug)..load(lang),
      child: BlocConsumer<StaticPageCubit, StaticPageState>(
        listenWhen: (a, b) => !a.missing && b.missing,
        listener: (context, _) {
          // Matn yo'q — saytdagi sahifa.
          Navigator.of(context).pop();
          sl<UrlLauncherService>().launchInBrowser(fallbackUrl);
        },
        builder: (context, state) => _view(context, state.page),
      ),
    );
  }

  Widget _view(BuildContext context, AppPage? page) {
    final c = context.color;
    return Scaffold(
      // Liquid Glass: kontent shisha panel ortidan o'tadi.
      extendBodyBehindAppBar: true,
      appBar: JobbankAppBar(title: page?.title.isNotEmpty == true ? page!.title : title),
      body: page == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.fromLTRB(16, 12 + JobbankAppBar.topInset(context), 16, 24 + MediaQuery.paddingOf(context).bottom),
              children: [
                if (page.updatedAt.isNotEmpty) ...[
                  Text(
                    page.updatedAt,
                    style: context.textTheme.bodySmall?.copyWith(color: c.hint),
                  ),
                  const SizedBox(height: 12),
                ],
                for (final section in page.sections) ...[
                  if (section.title.isNotEmpty) ...[
                    Text(section.title, style: context.textTheme.titleMedium),
                    const SizedBox(height: 6),
                  ],
                  if (section.body.isNotEmpty)
                    SelectableText(
                      section.body,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: c.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  const SizedBox(height: 16),
                ],
              ],
            ),
    );
  }
}
