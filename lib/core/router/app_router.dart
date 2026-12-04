import '../../src.dart';

/// Ilovaning root navigatori. Pastki navigatsiyadan tashqaridagi barcha
/// sahifalar, bottom sheet va dialoglar shu navigator ustida ochiladi —
/// ya'ni bottom navigation bar ustidan (uni yopib) ko'rinadi.
final GlobalKey<NavigatorState> rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

@lazySingleton
class AppRouter {
  final GoRouter _router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    routes: [
      // Pastki navigatsiyali 4 ta tab (o'rtadagi ⚡ — alohida sahifa, pastda).
      StatefulShellRoute(
        builder: (context, state, navigationShell) =>
            MainShellPage(navigationShell: navigationShell),
        // Tablar xotirada saqlanadi (IndexedStack), lekin ko'rinmayotgan
        // tablarning animatsiyalari (skelet yaltirashi va h.k.) to'xtatiladi —
        // fonda kadr chizilib, protsessor/GPU ishlamasligi uchun.
        navigatorContainerBuilder: (context, navigationShell, children) => IndexedStack(
          index: navigationShell.currentIndex,
          children: [
            for (var i = 0; i < children.length; i++)
              TickerMode(enabled: i == navigationShell.currentIndex, child: children[i]),
          ],
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.services,
                builder: (context, state) => const ServicesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.myOrders,
                builder: (context, state) => const MyOrdersPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),

      // To'liq ekran sahifalar — root navigator, ya'ni pastki menyu ustidan.
      // ⚡ Tezkor ariza — pastki menyusiz alohida sahifa; ← kelgan sahifaga qaytaradi.
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.quickOrder,
        builder: (context, state) => const QuickOrderPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.category,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          final extra = state.extra;
          final category = extra is CategoryEntity ? extra : null;
          return ServicesPage(
            initialCategoryId: id,
            title: category?.titleOf(context.lang),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.search,
        builder: (context, state) =>
            SearchPage(initialQuery: state.uri.queryParameters['keywords']),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.serviceDetail,
        builder: (context, state) {
          final extra = state.extra;
          return extra is ServiceEntity
              ? ServiceDetailPage(service: extra)
              : const NotFoundPage();
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.chats,
        builder: (context, state) => const ChatsPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.chat,
        builder: (context, state) =>
            ChatPage(orderNumber: state.pathParameters['number'] ?? ''),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.serviceOrder,
        builder: (context, state) {
          final extra = state.extra;
          return extra is ServiceEntity
              ? ServiceDetailPage(service: extra, reviewsMode: true)
              : const NotFoundPage();
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.order,
        builder: (context, state) {
          final extra = state.extra;
          return extra is ServiceEntity
              ? OrderPage(service: extra)
              : const NotFoundPage();
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.favorites,
        builder: (context, state) => const FavoritesPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.myOrderDetail,
        builder: (context, state) =>
            MyOrderDetailPage(number: state.pathParameters['number'] ?? ''),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.about,
        builder: (context, state) => const AboutPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.contact,
        builder: (context, state) => const ContactPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.provider,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null) return const NotFoundPage();
          final extra = state.extra;
          return ProviderProfilePage(
            providerId: id,
            initial: extra is ProviderEntity ? extra : null,
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.editProfile,
        builder: (context, state) => const EditProfilePage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.rateOrder,
        builder: (context, state) {
          final extra = state.extra;
          return RateOrderPage(
            number: state.pathParameters['number'] ?? '',
            initialStars: extra is int ? extra : null,
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.addresses,
        builder: (context, state) => const AddressesPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.addressForm,
        builder: (context, state) {
          final extra = state.extra;
          return AddressFormPage(address: extra is AddressEntity ? extra : null);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.mapPicker,
        builder: (context, state) {
          final extra = state.extra;
          if (extra is MapPickerArgs) {
            return MapPickerPage(initial: extra.initial, confirmLabel: extra.confirmLabel);
          }
          return MapPickerPage(initial: extra is GeoPoint ? extra : null);
        },
      ),
    ],
    errorBuilder: (context, state) => const NotFoundPage(),
  );

  GoRouter get router => _router;
}
