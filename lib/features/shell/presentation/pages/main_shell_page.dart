import '../../../../src.dart';

/// Pastki navigatsiyali asosiy oyna. Har bir tab o'z navigatsiya stekini
/// saqlaydi (go_router StatefulShellRoute).
class MainShellPage extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainShellPage({super.key, required this.navigationShell});

  static const _aiRoutes = {AppRoutes.home, AppRoutes.services, AppRoutes.profile};

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      // Joriy tabni qayta bossa — tabning boshiga qaytadi.
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    // AI yordamchi tugmasi butun ekran (pastki menyu ham) ustida suzib turadi —
    // ✕ ekranning eng pastida chiqishi uchun Scaffold'dan tashqarida.
    return Stack(
      children: [
        Positioned.fill(
          child: Scaffold(
            // Kontent suzuvchi pastki menyu ortidan ham ko'rinadi.
            extendBody: true,
            body: navigationShell,
            bottomNavigationBar: JobbankBottomNav(
              currentIndex: navigationShell.currentIndex,
              onTap: _onTap,
            ),
          ),
        ),
        // Figma v10: AI tugmasi faqat Bosh sahifa, Xizmatlar va Profil
        // sahifalarida (ichki sahifalarda emas) ko'rinadi.
        Positioned.fill(
          child: ListenableBuilder(
            listenable: GoRouter.of(context).routerDelegate,
            builder: (context, _) {
              final path = GoRouter.of(context)
                  .routerDelegate
                  .currentConfiguration
                  .uri
                  .path;
              return AiAssistantOverlay(enabled: _aiRoutes.contains(path));
            },
          ),
        ),
      ],
    );
  }
}
