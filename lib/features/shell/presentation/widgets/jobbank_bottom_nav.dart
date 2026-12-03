import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/services.dart';
import 'package:liquidum/liquidum.dart'
    show GlassDecoration, GlassFill, GlassTabBar, GlassTabItem;

import '../../../../src.dart';

/// Pastki menyu — iOS 26 Liquid Glass tab bar (`liquidum` paketi, Impeller
/// shader'i bilan): Bosh sahifa · Xizmatlar · ⚡ Tezkor · Buyurtmalar · Profil —
/// beshalasi bitta shisha kapsulada, bir xil o'lcham va shaklda, ⚡ o'rtada.
///
/// Bar bosib turilganda tanlov kapsulasi kattaroq shisha linzaga aylanadi,
/// barmoq bilan bar bo'ylab surilsa linza ortidan oqib boradi (ostidagi
/// ikonkalar kattalashib, sinib ko'rinadi), qo'yib yuborilganda tabga o'rnashadi.
///
/// ⚡ Tezkor — bar o'rtasidagi katta shisha doira (62 pt, bar balandligida),
/// bardan biroz yuqoriga chiqib turadi. Uning ostidagi bar o'rni bo'sh tab:
/// linzani surib o'rtada qo'yib yuborilsa ham tezkor ariza ochiladi.
///
/// Indekslar: 0 Bosh · 1 Xizmatlar · 2 ⚡ Tezkor · 3 Buyurtmalar · 4 Profil.
/// ⚡ shell tabi emas — bosilganda alohida sahifa ochiladi, bar'da tanlov
/// joriy tabda qoladi. `Scaffold(extendBody: true)` bilan ishlatiladi.
class JobbankBottomNav extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const JobbankBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  /// ⚡ Tezkor indeksi.
  static const int _quick = 2;

  /// ⚡ doirasi bardan shuncha yuqoriga chiqib turadi.
  static const double _orbRise = 10;

  /// Shaderlarni oldindan yuklash — bar birinchi kadrdayoq chiqadi.
  static Future<void> precache() async {
    try {
      await GlassTabBar.precache();
    } catch (_) {
      // Impeller bo'lmagan rendererda — oddiy shisha bar (paket o'zi).
    }
  }

  @override
  State<JobbankBottomNav> createState() => _JobbankBottomNavState();
}

class _JobbankBottomNavState extends State<JobbankBottomNav> {
  /// Bar tablarni bir marta rasm qilib oladi va shisha orqali o'shani
  /// chizadi; orqa fonni esa ekran koordinatalarida o'qiydi. Sahifa o'tishi
  /// paytida (ustiga sahifa ochilayotgan / yopilayotgan, orqaga surish) sahifa
  /// siljiydi va bar tortilib buziladi. Shuning uchun o'tish davomida oddiy
  /// shisha bar ko'rsatiladi, tugagach liquid glass bar yangidan quriladi.
  final _settle = RouteSettleCubit();

  /// Barmoq bar bo'ylab surilmoqda (linza harakatda). Shu payt ⚡ doirasi
  /// yashirinadi — linza o'rtadagi ⚡ tab ustidan o'tadi.
  final _barDrag = PressCubit();
  Offset? _dragStart;
  bool get _wasSettled => _settle.state.settled;
  int get _generation => _settle.state.generation;
  Animation<double>? _animation;
  Animation<double>? _secondary;

  /// Sahifa joyida turibdi: o'zi to'liq ochilgan va ustida o'tish yo'q.
  bool get _settled => (_animation?.isCompleted ?? true) && (_secondary?.isDismissed ?? true);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    _listen(route?.animation, _animation, (a) => _animation = a);
    _listen(route?.secondaryAnimation, _secondary, (a) => _secondary = a);
    _settle.reset(_settled);
  }

  void _listen(
    Animation<double>? next,
    Animation<double>? current,
    void Function(Animation<double>?) assign,
  ) {
    if (identical(next, current)) return;
    current?.removeStatusListener(_onStatus);
    next?.addStatusListener(_onStatus);
    assign(next);
  }

  void _onStatus(AnimationStatus status) {
    if (mounted) _settle.update(_settled);
  }

  @override
  void dispose() {
    _animation?.removeStatusListener(_onStatus);
    _secondary?.removeStatusListener(_onStatus);
    _settle.close();
    _barDrag.close();
    super.dispose();
  }

  void _endDrag() {
    _dragStart = null;
    _barDrag.set(false);
  }

  void _select(int index) {
    if (index == JobbankBottomNav._quick) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.selectionClick();
    }
    widget.onTap(index);
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<RouteSettleCubit, RouteSettleState>(
        bloc: _settle,
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final dark = context.isDarkMode;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    // Bar ostida home indicator joyi (iOS 26 dagidek pastga yaqin).
    final bottomGap = safeBottom > 0 ? (safeBottom - 14).clamp(8.0, 40.0) : 12.0;

    // ⚡ — tab emas (alohida sahifa ochiladi), shuning uchun tanlangan
    // bo'lib qolmaydi.
    final current = widget.currentIndex == JobbankBottomNav._quick ? 0 : widget.currentIndex;

    // "Buyurtmalar" ustidagi badge — suhbatlardagi o'qilmagan xabarlar soni.
    final unread = context.select<ChatsBloc, int>((b) => b.state.unreadMessages);
    final ordersBadge = unread > 0 ? unreadBadgeLabel(unread) : null;

    final items = <_NavItem>[
      (icon: context.appSvgs.home, selectedIcon: context.appSvgs.homeBold, label: s.home, badge: null),
      (icon: context.appSvgs.category, selectedIcon: context.appSvgs.categoryBold, label: s.services, badge: null),
      (icon: context.appSvgs.quickBolt, selectedIcon: context.appSvgs.quickBolt, label: s.quick, badge: null),
      (icon: context.appSvgs.document, selectedIcon: context.appSvgs.document, label: s.orders, badge: ordersBadge),
      (icon: context.appSvgs.profile, selectedIcon: context.appSvgs.profileBold, label: s.profile, badge: null),
    ];

    Widget icon(String path) => AppSvgIcon(path, size: 24);
    // ⚡ tab: odatda ustini katta doira yopib turadi; linza surilganda
    // doira yashirinadi va linza shu ikonka ustidan o'tadi.
    final quickIcon = icon(context.appSvgs.quickBolt);

    final bar = !_wasSettled
        ? _StaticGlassBar(items: items, selected: current, selectedColor: c.primary)
        : GlassTabBar(
            // O'tish tugagach yangi kalit — bar tablar rasmini qayta oladi.
            key: ValueKey(_generation),
            selectedIndex: current,
            onSelected: _select,
            // Joriy tabni qayta bosish — tabning boshiga qaytish.
            onReselected: widget.onTap,
            brightness: dark ? Brightness.dark : Brightness.light,
            adaptive: false,
            selectedColor: c.primary,
            badgeColor: c.danger,
            // Shisha UIKit'nikidan 50% shaffofroq: o'zining oq/qora pardasi
            // o'rniga xiralashtirilgan fon ustidan yarim zichlikdagi rang.
            glass: GlassDecoration(
              color: (dark ? const Color(0xFF1C1C1E) : AppColors.cFFFFFF)
                  .withValues(alpha: dark ? 0.25 : 0.30),
              fill: GlassFill.paint,
            ),
            labelStyle: const TextStyle(fontFamily: AppTextStyles.fontFamily),
            items: [
              for (var i = 0; i < items.length; i++)
                i == JobbankBottomNav._quick
                    // Rangi doiradagi ⚡ bilan bir xil — linza ostida ham
                    // o'zgarmaydi.
                    ? GlassTabItem(
                        icon: quickIcon,
                        label: '',
                        selectedColor: c.primary,
                        unselectedColor: c.primary,
                      )
                    : GlassTabItem(
                        icon: icon(items[i].icon),
                        selectedIcon: icon(items[i].selectedIcon),
                        label: items[i].label,
                        badge: items[i].badge,
                      ),
            ],
          );

    // Alohida qatlam: bar har kadrda qayta chizilganda doira chizilmaydi.
    final orb = RepaintBoundary(
      child: _QuickOrb(
        label: s.quick,
        icon: context.appSvgs.quickBolt,
        color: c.primary,
        onTap: () => _select(JobbankBottomNav._quick),
      ),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomGap),
      child: SizedBox(
        height: _StaticGlassBar._height + JobbankBottomNav._orbRise,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: _StaticGlassBar._height,
              child: Listener(
                onPointerDown: (e) => _dragStart = e.position,
                onPointerMove: (e) {
                  final start = _dragStart;
                  if (start != null && (e.position.dx - start.dx).abs() > kTouchSlop) {
                    _barDrag.set(true);
                  }
                },
                onPointerUp: (_) => _endDrag(),
                onPointerCancel: (_) => _endDrag(),
                child: RepaintBoundary(child: bar),
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              // Linza surilganda doira bir zumda yashirinadi (animatsiyasiz:
              // liquid glass bar o'zi har kadrda chiziladi, ustiga qo'shimcha
              // animatsiya qotish berardi). O'lchami saqlanadi — joy siljimaydi.
              child: BlocBuilder<PressCubit, bool>(
                bloc: _barDrag,
                builder: (context, dragging) => Visibility(
                  visible: !dragging,
                  maintainState: true,
                  maintainAnimation: true,
                  maintainSize: true,
                  child: orb,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ⚡ Tezkor — katta shisha doira. Bosilganda UIKit shisha tugmalaridek
/// biroz shishib chiqadi (liquidum'dagi qidiruv doirasi kabi 79/62).
class _QuickOrb extends StatefulWidget {
  final String label;
  final String icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickOrb({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  static const double size = 62;

  @override
  State<_QuickOrb> createState() => _QuickOrbState();
}

class _QuickOrbState extends State<_QuickOrb> {
  /// Barmoq doirada turibdi — doira shishadi.
  final _pressed = PressCubit();
  bool get _down => _pressed.state;

  void _press(bool down) => _pressed.set(down);

  @override
  void dispose() {
    _pressed.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<PressCubit, bool>(
        bloc: _pressed,
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    final dark = context.isDarkMode;
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _press(true),
        onTapUp: (_) => _press(false),
        onTapCancel: () => _press(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? 79 / 62 : 1,
          duration: Duration(milliseconds: _down ? 220 : 380),
          curve: _down ? Curves.easeOutCubic : Curves.easeOutBack,
          child: SizedBox.square(
            dimension: _QuickOrb.size,
            // Xiralashtirishsiz (BackdropFilter yo'q): doira liquid glass bar
            // ustida turadi va bar har kadrda qayta chiziladi — blur har
            // kadrda qayta hisoblanib, qotish berardi.
            child: GlassSurface(
              circle: true,
              opacity: dark ? 0.72 : 0.86,
              blur: 0,
              child: Center(
                child: AppSvgIcon(widget.icon, size: 30, color: widget.color),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sahifa o'tishi paytidagi bar: `GlassTabBar` bilan bir xil o'lchamlar
/// (62 pt balandlik, 4 pt ichki chekka, 10 pt yozuvlar), shadersiz — oddiy
/// shisha.
class _StaticGlassBar extends StatelessWidget {
  final List<_NavItem> items;
  final int selected;
  final Color selectedColor;

  const _StaticGlassBar({
    required this.items,
    required this.selected,
    required this.selectedColor,
  });

  static const double _height = 62;

  /// UIKit'ning tanlanmagan tab rangi (GlassTabBar bilan bir xil).
  static Color unselectedColor(bool dark) =>
      dark ? const Color(0xFFF3F3F3) : const Color(0xFF191919);

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    final normal = unselectedColor(dark);
    return SizedBox(
      height: _height,
      child: GlassSurface(
        borderRadius: BorderRadius.circular(_height / 2),
        opacity: dark ? 0.55 : 0.72,
        blur: 12,
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: i == selected
                        ? (dark ? AppColors.cFFFFFF : AppColors.c000000)
                            .withValues(alpha: dark ? 0.12 : 0.06)
                        : AppColors.transparent,
                    borderRadius: BorderRadius.circular(27),
                  ),
                  child: i == JobbankBottomNav._quick
                      ? const SizedBox.shrink()
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                AppSvgIcon(
                                  i == selected ? items[i].selectedIcon : items[i].icon,
                                  size: 24,
                                  color: i == selected ? selectedColor : normal,
                                ),
                                if (items[i].badge case final badge?)
                                  // GlassTabBar badge'i bilan bir xil joy va o'lcham.
                                  Positioned(
                                    left: 19,
                                    top: -6,
                                    child: _Badge(text: badge),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              items[i].label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppTextStyles.fontFamily,
                                fontSize: 10,
                                height: 1.2,
                                letterSpacing: 0.1,
                                fontWeight: i == selected ? FontWeight.w600 : FontWeight.w500,
                                color: i == selected ? selectedColor : normal,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Pastki menyu tabi: ikonka, tanlangan ikonka, yozuv va badge.
typedef _NavItem = ({String icon, String selectedIcon, String label, String? badge});

/// O'tish paytidagi bar badge'i — liquidum `TabBadge` kabi (20 pt kapsula,
/// oq 12 pt yozuv).
class _Badge extends StatelessWidget {
  final String text;

  const _Badge({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 20),
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: ShapeDecoration(color: context.color.danger, shape: const StadiumBorder()),
      child: Text(
        text,
        maxLines: 1,
        style: const TextStyle(
          fontSize: 12,
          height: 1,
          fontWeight: FontWeight.w500,
          color: AppColors.cFFFFFF,
        ),
      ),
    );
  }
}
