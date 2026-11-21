import '../../../../src.dart';

/// Pastki navigatsiyali asosiy oyna. Har bir tab o'z navigatsiya stekini
/// saqlaydi (go_router StatefulShellRoute).
class MainShellPage extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainShellPage({super.key, required this.navigationShell});

  static const _aiRoutes = {AppRoutes.home, AppRoutes.services, AppRoutes.profile};

  /// Pastki menyu: 0 Bosh · 1 Xizmatlar · 2 ⚡ Tezkor · 3 Buyurtmalar · 4 Profil.
  /// ⚡ shell tabi emas — alohida sahifa sifatida ochiladi, shuning uchun
  /// menyu indekslari shell branch indekslariga moslanadi.
  static int _branchOf(int navIndex) => navIndex < 2 ? navIndex : navIndex - 1;

  static int _navOf(int branchIndex) => branchIndex < 2 ? branchIndex : branchIndex + 1;

  void _onTap(BuildContext context, int index) {
    if (index == 2) {
      context.push(AppRoutes.quickOrder);
      return;
    }
    final branch = _branchOf(index);
    navigationShell.goBranch(
      branch,
      // Joriy tabni qayta bossa — tabning boshiga qaytadi.
      initialLocation: branch == navigationShell.currentIndex,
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
              currentIndex: _navOf(navigationShell.currentIndex),
              onTap: (index) => _onTap(context, index),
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
