import 'package:easy_localization/easy_localization.dart';
import 'src.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await configureDependencies();
  runApp(
    // Matnlar: assets/translations/{uz,ru,en}.json (kirill — uz.json'dan).
    // Tanlangan til LanguageBloc'da saqlanadi va pastda setLocale qilinadi.
    EasyLocalization(
      supportedLocales: AppLocale.locales,
      path: 'assets/translations',
      assetLoader: const AppTranslationsLoader(),
      fallbackLocale: const Locale('uz'),
      startLocale: const Locale('uz'),
      saveLocale: false,
      useOnlyLangCode: false,
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<LanguageBloc>()..add(const LanguageStarted()),
        ),
        BlocProvider(
          create: (_) => sl<ThemeBloc>()..add(const ThemeStarted()),
        ),
        BlocProvider(
          create: (_) => sl<FavoritesBloc>()..add(const FavoritesStarted()),
        ),
        BlocProvider(
          create: (_) => sl<AuthBloc>()..add(const AuthCheckRequested()),
        ),
        BlocProvider(
          create: (_) => sl<AddressesBloc>()..add(const AddressesStarted()),
        ),
        BlocProvider(
          create: (_) =>
              sl<AssistantVisibilityBloc>()..add(const AssistantVisibilityStarted()),
        ),
        BlocProvider(
          create: (_) => sl<NotificationsBloc>()..add(const NotificationsStarted()),
        ),
        BlocProvider(
          create: (_) => sl<MyOrdersBloc>()..add(const MyOrdersStarted()),
        ),
        BlocProvider(
          create: (_) => sl<ChatsBloc>()..add(const ChatsStarted()),
        ),
      ],
      // Maxsus toastlar (AppToast) uchun.
      child: ToastificationWrapper(
        child: BlocBuilder<ThemeBloc, ThemeState>(
          builder: (context, themeState) {
            return BlocConsumer<LanguageBloc, LanguageState>(
              // Til o'zgarsa (yoki saqlangan til yuklansa) — easy_localization'ga.
              listener: (context, languageState) =>
                  context.setLocale(AppLocale.toLocale(languageState.languageCode)),
              builder: (context, languageState) {
                return MaterialApp.router(
                  debugShowCheckedModeBanner: false,
                  localizationsDelegates: context.localizationDelegates,
                  supportedLocales: context.supportedLocales,
                  locale: context.locale,
                  title: AppConstants.appName,
                  theme: AppTheme.light,
                  darkTheme: AppTheme.dark,
                  themeMode: themeState.themeMode,
                  routerConfig: sl<AppRouter>().router,
                  builder: (context, child) => AppLocaleScope(
                    lang: languageState.languageCode,
                    child: child ?? const SizedBox.shrink(),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
