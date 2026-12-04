import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/physics.dart' show SpringDescription, SpringSimulation;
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
  /// Android (va yengil rejim) — liquidum o'rniga o'zimizning suriladigan
  /// kapsulali bar ([_DragTabBar]): liquidum linzasi Android'da surilmaydi.
  static bool get _useDragBar => Platform.isAndroid || DevicePerf.lite;

  static Future<void> precache() async {
    // Yengil rejimda liquid bar ishlatilmaydi — shaderlar kompilyatsiya
    // qilinmaydi (emulyatorda bu ham ishga tushishni qotirardi).
    if (_useDragBar) return;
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

    // Android / yengil rejim — suriladigan kapsulali o'z bar'imiz;
    // iOS — liquid glass (sahifa o'tishi paytida oddiy shisha bar).
    final bar = JobbankBottomNav._useDragBar
        ? _DragTabBar(
            items: items,
            selected: current,
            selectedColor: c.primary,
            quickIcon: context.appSvgs.quickBolt,
            onSelected: _select,
            onReselected: widget.onTap,
            onDragging: _barDrag.set,
          )
        : !_wasSettled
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
            // Shisha: xiralashtirilgan fon ustidan yarim shaffof rang
            // (ilovadagi boshqa shisha sirtlar kabi zichlik — 0.6).
            glass: GlassDecoration(
              color: (dark ? const Color(0xFF1C1C1E) : AppColors.cFFFFFF)
                  .withValues(alpha: dark ? 0.30 : 0.36),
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
            // Ostidagi bar'da xuddi shu ⚡ (linza o'tganda ko'rinishi uchun)
            // turadi. Umumiy 50% shaffoflik (GlassSurface.density) doirani
            // ham ochib, pastki ⚡ ko'rinib qolardi — "ustma-ust" effekti.
            // Doira avvalgi zichligida (72% / 86%) qoladi; blur yo'q —
            // bar har kadrda chizilganda qotish bermasligi uchun.
            child: GlassSurface(
              circle: true,
              opacity: (dark ? 0.72 : 0.86) / GlassSurface.density,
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

/// Sahifa o'tishi paytidagi bar (iOS): `GlassTabBar` bilan bir xil o'lchamlar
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
                      : _TabContent(
                          item: items[i],
                          active: i == selected,
                          activeColor: selectedColor,
                          color: normal,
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


/// Tab ichi: ikonka (badge bilan) va yozuv — [_StaticGlassBar] va
/// [_DragTabBar] uchun umumiy.
class _TabContent extends StatelessWidget {
  final _NavItem item;
  final bool active;
  final Color activeColor;
  final Color color;

  const _TabContent({
    required this.item,
    required this.active,
    required this.activeColor,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final tint = active ? activeColor : color;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            AppSvgIcon(active ? item.selectedIcon : item.icon, size: 24, color: tint),
            if (item.badge case final badge?)
              // GlassTabBar badge'i bilan bir xil joy va o'lcham.
              Positioned(left: 19, top: -6, child: _Badge(text: badge)),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          item.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 10,
            height: 1.2,
            letterSpacing: 0.1,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            color: tint,
          ),
        ),
      ],
    );
  }
}

/// Android (va yengil rejim) pastki menyusi: liquidum'siz, shadersiz.
///
/// Tanlangan tab ostida yarim shaffof kapsula. Bosilganda u biroz
/// kattalashadi; barmoq bilan bar bo'ylab suriladi; qo'yib yuborilganda eng
/// yaqin tabga prujina bilan o'tiradi va o'sha tab ochiladi. Flutter'ning
/// oddiy imo-ishoralari — har qanday Android qurilmada ishlaydi.
class _DragTabBar extends StatefulWidget {
  final List<_NavItem> items;
  final int selected;
  final Color selectedColor;

  /// O'rtadagi ⚡ (ustini katta doira yopadi; surilganda ko'rinadi).
  final String quickIcon;
  final ValueChanged<int> onSelected;
  final ValueChanged<int> onReselected;

  /// Surish boshlandi / tugadi (⚡ doirasini yashirish uchun).
  final ValueChanged<bool> onDragging;

  const _DragTabBar({
    required this.items,
    required this.selected,
    required this.selectedColor,
    required this.quickIcon,
    required this.onSelected,
    required this.onReselected,
    required this.onDragging,
  });

  @override
  State<_DragTabBar> createState() => _DragTabBarState();
}

class _DragTabBarState extends State<_DragTabBar> with TickerProviderStateMixin {
  /// Kapsula joyi — tab indeksi (surilayotganda kasr: tablar orasida).
  late final AnimationController _pos =
      AnimationController.unbounded(vsync: this, value: widget.selected.toDouble());

  /// Bosilganlik 0 → 1: kapsula kattalashadi va zichlashadi.
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 140),
    reverseDuration: const Duration(milliseconds: 220),
  );

  /// iOS tab bar linzasidek yumshoq, ozgina "sakraydigan" prujina.
  static const _spring = SpringDescription(mass: 1, stiffness: 520, damping: 30);

  /// Bitta tab kengligi (layoutda hisoblanadi).
  double _slot = 1;

  /// Barmoq kapsulaning qayeridan ushlagani (tab birligida) — surilganda
  /// kapsula sakramaydi.
  double _grab = 0;
  bool _dragging = false;

  int get _last => widget.items.length - 1;

  @override
  void didUpdateWidget(covariant _DragTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_dragging && oldWidget.selected != widget.selected) _settle(widget.selected);
  }

  @override
  void dispose() {
    _pos.dispose();
    _press.dispose();
    super.dispose();
  }

  void _settle(int index, [double velocity = 0]) {
    _pos.animateWith(SpringSimulation(_spring, _pos.value, index.toDouble(), velocity));
  }

  /// Barmoq ostidagi joy — tab indeksida (kasr).
  double _at(double dx) => (dx / _slot - 0.5).clamp(0.0, _last.toDouble());

  void _release(int index, [double velocity = 0]) {
    _press.reverse();
    _settle(index, velocity);
    if (index == widget.selected) {
      widget.onReselected(index);
      return;
    }
    widget.onSelected(index);
    // Tanlov qabul qilinmasa (⚡ — alohida sahifa ochiladi) — kapsula joyiga
    // qaytadi.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_dragging && widget.selected != index) _settle(widget.selected);
    });
  }

  void _dragStart(DragStartDetails d) {
    _dragging = true;
    widget.onDragging(true);
    _pos.stop();
    _press.forward();
    final offset = _at(d.localPosition.dx) - _pos.value;
    // Kapsuladan ushlansa — o'sha joyidan suriladi; boshqa tabdan
    // boshlansa — kapsula barmoq ostiga keladi.
    _grab = offset.abs() <= 0.5 ? offset : 0;
    _pos.value = (_at(d.localPosition.dx) - _grab).clamp(0.0, _last.toDouble());
  }

  void _dragUpdate(DragUpdateDetails d) {
    _pos.value = (_at(d.localPosition.dx) - _grab).clamp(0.0, _last.toDouble());
  }

  void _dragEnd(double velocityPx) {
    _dragging = false;
    widget.onDragging(false);
    final velocity = velocityPx / _slot;
    // Tez "otilsa" — harakat yo'nalishidagi tabga.
    final target = (_pos.value + velocity * 0.06).round().clamp(0, _last);
    _release(target, velocity);
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    final normal = _StaticGlassBar.unselectedColor(dark);
    final ink = dark ? AppColors.cFFFFFF : AppColors.c000000;
    return SizedBox(
      height: _StaticGlassBar._height,
      child: GlassSurface(
        borderRadius: BorderRadius.circular(_StaticGlassBar._height / 2),
        opacity: dark ? 0.55 : 0.72,
        blur: 12,
        padding: const EdgeInsets.all(4),
        child: LayoutBuilder(
          builder: (context, box) {
            _slot = box.maxWidth / widget.items.length;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) => _press.forward(),
              onTapUp: (d) => _release(_at(d.localPosition.dx).round()),
              onTapCancel: () {
                if (!_dragging) _press.reverse();
              },
              onHorizontalDragStart: _dragStart,
              onHorizontalDragUpdate: _dragUpdate,
              onHorizontalDragEnd: (d) => _dragEnd(d.primaryVelocity ?? 0),
              onHorizontalDragCancel: () {
                if (_dragging) _dragEnd(0);
              },
              child: AnimatedBuilder(
                animation: Listenable.merge([_pos, _press]),
                builder: (context, _) {
                  final p = _pos.value;
                  final pressed = _press.value;
                  // Kapsula qaysi tab ustida bo'lsa — o'sha rangli.
                  final active = p.round().clamp(0, _last);
                  return Stack(
                    children: [
                      Positioned(
                        left: p * _slot,
                        top: 0,
                        bottom: 0,
                        width: _slot,
                        child: Transform.scale(
                          scaleX: 1 + 0.14 * pressed,
                          scaleY: 1 + 0.06 * pressed,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: ink.withValues(
                                alpha: (dark ? 0.12 : 0.06) + (dark ? 0.08 : 0.05) * pressed,
                              ),
                              borderRadius: BorderRadius.circular(27),
                              border: Border.all(
                                color: AppColors.cFFFFFF.withValues(alpha: (dark ? 0.18 : 0.6) * pressed),
                                width: 0.8,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < widget.items.length; i++)
                            Expanded(
                              child: i == JobbankBottomNav._quick
                                  ? Center(
                                      child: AppSvgIcon(widget.quickIcon, size: 24, color: widget.selectedColor),
                                    )
                                  : _TabContent(
                                      item: widget.items[i],
                                      active: i == active,
                                      activeColor: widget.selectedColor,
                                      color: normal,
                                    ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
