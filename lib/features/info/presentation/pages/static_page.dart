import '../../../../src.dart';

/// Server matnidan olingan statik sahifa (masalan "Maxfiylik siyosati"):
/// `GET /public/pages/{slug}`. Matn hali kiritilmagan bo'lsa (404) yoki
/// yuklab bo'lmasa — sahifa yopiladi va [fallbackUrl] brauzerda ochiladi.
class StaticPage extends StatefulWidget {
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
  State<StaticPage> createState() => _StaticPageState();
}

class _StaticPageState extends State<StaticPage> {
  AppPage? _page;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_page == null) _load(context.lang);
  }

  Future<void> _load(String lang) async {
    final page = await AppPages.load(sl<Dio>(), widget.slug, lang);
    if (!mounted) return;
    if (page == null) {
      // Matn yo'q — saytdagi sahifa.
      Navigator.of(context).pop();
      sl<UrlLauncherService>().launchInBrowser(widget.fallbackUrl);
      return;
    }
    setState(() => _page = page);
  }

  @override
  Widget build(BuildContext context) {
    final page = _page;
    final c = context.color;
    return Scaffold(
      appBar: JobbankAppBar(title: page?.title.isNotEmpty == true ? page!.title : widget.title),
      body: page == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + MediaQuery.paddingOf(context).bottom),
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
