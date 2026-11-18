import '../../../../src.dart';

/// Sozlamalar (Figma v12, 6.14): Sevimlilar, Manzillar, Til, Mavzu va
/// bildirishnomalarni yoqish/o'chirish.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  static const String _pushKey = 'push_notifications_enabled';

  SharedPreferencesService get _prefs => sl<SharedPreferencesService>();

  late bool _push = _prefs.getBool(key: _pushKey) ?? true;

  void _setPush(bool value) {
    setState(() => _push = value);
    // API: push-bildirishnomalar sozlamasi serverga ham yuboriladi.
    _prefs.setBool(key: _pushKey, value: value);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final svgs = context.appSvgs;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: JobbankAppBar(title: s.settings),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
        children: [
          ProfileMenuCard(
            children: [
              BlocBuilder<FavoritesBloc, FavoritesState>(
                buildWhen: (a, b) => a.count != b.count,
                builder: (context, fav) => ProfileMenuTile(
                  icon: svgs.lucideHeart,
                  iconColor: c.danger,
                  title: s.favorites,
                  trailingText: s.countPieces(fav.count),
                  onTap: () => context.push(AppRoutes.favorites),
                ),
              ),
              BlocBuilder<AddressesBloc, AddressesState>(
                buildWhen: (a, b) => a.items.length != b.items.length,
                builder: (context, addresses) => ProfileMenuTile(
                  icon: svgs.lucideMap,
                  title: s.addressesShort,
                  trailingText: s.countPieces(addresses.items.length),
                  onTap: () => context.push(AppRoutes.addresses),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ProfileMenuCard(
            children: [
              ProfileMenuTile(
                icon: svgs.lucideLanguages,
                title: s.language,
                trailingText: LanguageSheet.labelOf(context.lang),
                onTap: () => LanguageSheet.show(context),
              ),
              BlocBuilder<ThemeBloc, ThemeState>(
                builder: (context, theme) => ProfileMenuTile(
                  icon: svgs.contrast,
                  title: s.themeTitle,
                  trailingText: ThemeSheet.labelOf(context, theme.mode),
                  onTap: () => ThemeSheet.show(context),
                ),
              ),
              ProfileMenuTile(
                icon: svgs.notification,
                iconColor: c.warning,
                title: s.notifications,
                onTap: () => _setPush(!_push),
                trailing: Switch(value: _push, onChanged: _setPush),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            s.pushOffHint,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 12,
              height: 17 / 12,
              color: c.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
