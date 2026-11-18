import '../../../../src.dart';

/// Til tanlash oynasi (pastdan ochiladi). Profil sahifasidan chaqiriladi.
abstract class LanguageSheet {
  static const Map<String, String> _labels = {
    AppLocale.uz: "O'zbekcha (lotin)",
    AppLocale.uzCyrl: 'Ўзбекча (кирилл)',
    AppLocale.ru: 'Русский',
    AppLocale.en: 'English',
  };

  static const Map<String, String> _flags = {
    AppLocale.uz: '🇺🇿',
    AppLocale.uzCyrl: '🇺🇿',
    AppLocale.ru: '🇷🇺',
    AppLocale.en: '🇬🇧',
  };

  static String labelOf(String code) => _labels[code] ?? code;

  static String flagOf(String code) => _flags[code] ?? '🌐';

  static const Map<String, String> _subtitles = {
    AppLocale.uz: 'Lotin yozuvi',
    AppLocale.uzCyrl: 'Кирилл ёзуви',
    AppLocale.ru: 'Русский язык',
    AppLocale.en: 'English language',
  };

  static Future<void> show(BuildContext context) {
    final bloc = context.read<LanguageBloc>();
    final current = bloc.state.languageCode;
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
              SheetHeader(title: sheetContext.s.language, showClose: true),
              const SizedBox(height: 16),
              for (final code in LanguageBloc.supported)
                SelectableTile(
                  leading: TileIconBox(emoji: flagOf(code)),
                  title: labelOf(code),
                  subtitle: _subtitles[code],
                  selected: code == current,
                  onTap: () {
                    bloc.add(LanguageChanged(code));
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
