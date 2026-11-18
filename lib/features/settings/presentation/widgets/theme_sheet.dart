import '../../../../src.dart';

/// Ko'rinish rejimini tanlash oynasi.
abstract class ThemeSheet {
  static String iconOf(BuildContext context, AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.system:
        return context.appSvgs.refresh;
      case AppThemeMode.light:
        return context.appSvgs.sun;
      case AppThemeMode.dark:
        return context.appSvgs.moon;
    }
  }

  static String labelOf(BuildContext context, AppThemeMode mode) {
    final s = context.s;
    switch (mode) {
      case AppThemeMode.system:
        return s.themeSystem;
      case AppThemeMode.light:
        return s.themeLight;
      case AppThemeMode.dark:
        return s.themeDark;
    }
  }

  static String subtitleOf(BuildContext context, AppThemeMode mode) {
    final s = context.s;
    switch (mode) {
      case AppThemeMode.system:
        return s.themeSystemHint;
      case AppThemeMode.light:
        return s.themeLightHint;
      case AppThemeMode.dark:
        return s.themeDarkHint;
    }
  }

  static Future<void> show(BuildContext context) {
    final bloc = context.read<ThemeBloc>();
    final current = bloc.state.mode;
    const order = [AppThemeMode.light, AppThemeMode.dark, AppThemeMode.system];
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        minimum: const EdgeInsets.only(bottom: 26),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SheetHeader(title: sheetContext.s.appearance, showClose: true),
              const SizedBox(height: 16),
              for (final mode in order)
                SelectableTile(
                  leading: TileIconBox(
                    icon: iconOf(sheetContext, mode),
                    active: mode == current,
                  ),
                  title: labelOf(sheetContext, mode),
                  subtitle: subtitleOf(sheetContext, mode),
                  selected: mode == current,
                  onTap: () {
                    bloc.add(ThemeModeChanged(mode));
                    Navigator.of(sheetContext).pop();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
