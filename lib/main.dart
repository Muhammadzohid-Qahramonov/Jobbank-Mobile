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
          // Sevimlilar, manzillar va buyurtmalar sessiya aniqlangach (pastdagi
          // listener) yuklanadi — ilova ochilishida takroriy so'rov ketmasligi uchun.
          create: (_) => sl<FavoritesBloc>(),
        ),
        BlocProvider(
          // Sessiya splash sahifasida tekshiriladi (AuthCheckRequested).
          create: (_) => sl<AuthBloc>(),
        ),
        BlocProvider(
          create: (_) => sl<AddressesBloc>(),
        ),
        BlocProvider(
          create: (_) =>
              sl<AssistantVisibilityBloc>()..add(const AssistantVisibilityStarted()),
        ),
        BlocProvider(
          // Bildirishnomalar buyurtmalardan tuziladi (pastdagi listener).
          create: (_) => sl<NotificationsBloc>(),
        ),
        BlocProvider(
          create: (_) => sl<MyOrdersBloc>(),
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
                  builder: (context, child) => MultiBlocListener(
                    listeners: [
                      // Chiqish (yoki hisob o'chirilishi) — splash sahifasiga.
                      BlocListener<AuthBloc, AuthState>(
                        listenWhen: (previous, current) =>
                            previous.isAuthenticated &&
                            current.status == AuthStatus.unauthenticated,
                        listener: (_, _) => sl<AppRouter>().router.go(AppRoutes.splash),
                      ),
                      // Sessiya aniqlandi yoki o'zgardi — foydalanuvchi
                      // ma'lumotlari (buyurtmalar, sevimlilar) serverdan qayta.
                      BlocListener<AuthBloc, AuthState>(
                        listenWhen: (previous, current) =>
                            current.status != AuthStatus.unknown &&
                            (previous.status == AuthStatus.unknown ||
                                previous.user?.id != current.user?.id),
                        listener: (context, _) {
                          context.read<MyOrdersBloc>().add(const MyOrdersRefreshed());
                          context.read<FavoritesBloc>().add(const FavoritesStarted());
                          context.read<AddressesBloc>().add(const AddressesStarted());
                        },
                      ),
                      // Buyurtmalar yangilandi — bildirishnomalar ham (alohida so'rovsiz).
                      BlocListener<MyOrdersBloc, MyOrdersState>(
                        listenWhen: (previous, current) =>
                            previous.orders != current.orders ||
                            previous.status != current.status,
                        listener: (context, state) =>
                            context.read<NotificationsBloc>().add(
                                  NotificationsOrdersChanged(
                                    state.orders,
                                    status: state.status,
                                    error: state.error,
                                  ),
                                ),
                      ),
                      // ♡ so'rovi xato bo'ldi — holat qaytarilgan, xabar.
                      BlocListener<FavoritesBloc, FavoritesState>(
                        listenWhen: (previous, current) => previous.errorSeq != current.errorSeq,
                        listener: (context, state) {
                          final error = state.error;
                          if (error != null && error.isNotEmpty) AppToast.error(context, error);
                        },
                      ),
                    ],
                    child: AppLocaleScope(
                      lang: languageState.languageCode,
                      child: child ?? const SizedBox.shrink(),
                    ),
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
