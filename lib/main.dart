import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'src.dart';
 
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  // Saqlangan akkauntlar ("Akkauntni almashtirish") — Hive.
  await Hive.initFlutter();
  // Push (FCM) — config bo'lmasa ham ilova ishlayveradi.
  await PushService.initializeFirebase();
  // FCM token konsolga — ilova ochilishini kutdirmaydi.
  unawaited(PushService.fetchToken());
  await configureDependencies();
  // Emulyator / kuchsiz Android — liquid glass o'rniga yengil shisha.
  await DevicePerf.init();
  // Liquid Glass tab bar shaderlari — bar birinchi kadrdayoq tayyor.
  await JobbankBottomNav.precache();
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
          // Bildirishnomalar sessiya aniqlangach yuklanadi (pastdagi listener).
          create: (_) => sl<NotificationsBloc>(),
        ),
        BlocProvider(
          create: (_) => sl<MyOrdersBloc>(),
        ),
        BlocProvider(
          // Suhbatlar sessiya aniqlangach yuklanadi (pastdagi listener).
          create: (_) => sl<ChatsBloc>(),
        ),
      ],
      // Maxsus toastlar (AppToast) uchun.
      child: ToastificationWrapper(
        child: BlocBuilder<ThemeBloc, ThemeState>(
          builder: (context, themeState) {
            // Til o'zgarsa (yoki saqlangan til yuklansa) — easy_localization'ga;
            // matnlar tarjimalar yuklangandan keyin yangilanadi (_LocaleSync).
            return _LocaleSync(
              builder: (context, lang) {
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
                        listener: (context, state) {
                          // Push tokeni serverga (ruxsat so'raladi).
                          if (state.isAuthenticated) sl<PushService>().syncToken();
                          context.read<MyOrdersBloc>().add(const MyOrdersRefreshed());
                          context.read<FavoritesBloc>().add(const FavoritesStarted());
                          context.read<AddressesBloc>().add(const AddressesStarted());
                          context.read<NotificationsBloc>().add(const NotificationsStarted(session: true));
                          context.read<ChatsBloc>().add(const ChatsStarted(session: true));
                        },
                      ),
                      // Til o'zgardi — push matnlari shu tilda kelishi uchun
                      // token yangi `lang` bilan serverga qayta yuboriladi.
                      BlocListener<LanguageBloc, LanguageState>(
                        listenWhen: (previous, current) =>
                            previous.languageCode != current.languageCode,
                        listener: (_, _) => sl<PushService>().languageChanged(),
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
                    child: PushListener(
                      child: AppLocaleScope(
                        lang: lang,
                        // Matn maydonidan tashqariga bosilsa — klaviatura yopiladi.
                        child: KeyboardDismisser(child: child ?? const SizedBox.shrink()),
                      ),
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

/// Tilni easy_localization'ga uzatadi va [AppLocaleScope] tilini faqat
/// tarjimalar yuklangandan keyin yangilaydi. Aks holda sahifalar yangi til
/// kodi bilan, lekin hali eski tarjimalar bilan qayta chiziladi va matnlar
/// eski tilda qolib ketadi.
class _LocaleSync extends StatelessWidget {
  final Widget Function(BuildContext context, String lang) builder;

  const _LocaleSync({required this.builder});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AppliedLocaleCubit(),
      child: _LocaleSyncView(builder: builder),
    );
  }
}

class _LocaleSyncView extends StatefulWidget {
  final Widget Function(BuildContext context, String lang) builder;

  const _LocaleSyncView({required this.builder});

  @override
  State<_LocaleSyncView> createState() => _LocaleSyncViewState();
}

class _LocaleSyncViewState extends State<_LocaleSyncView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _apply(context.read<LanguageBloc>().state.languageCode);
    });
  }

  Future<void> _apply(String code) async {
    final applied = context.read<AppliedLocaleCubit>()..request(code);
    await context.setLocale(AppLocale.toLocale(code));
    if (!mounted) return;
    // Shu orada boshqa til tanlangan bo'lsa — o'sha qo'llanadi.
    applied.loaded(code);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LanguageBloc, LanguageState>(
      listenWhen: (previous, current) => previous.languageCode != current.languageCode,
      listener: (_, state) => _apply(state.languageCode),
      child: BlocBuilder<AppliedLocaleCubit, String>(
        builder: (context, lang) => widget.builder(context, lang),
      ),
    );
  }
}
