import 'package:yandex_mapkit/yandex_mapkit.dart' as ym;

import '../../../../src.dart';

/// Yandex xaritasidan manzil tanlash. Natija: [PickedLocation]
/// (`context.push<PickedLocation>(AppRoutes.mapPicker)`).
/// Xaritani ochish parametrlari (`extra` sifatida).
class MapPickerArgs {
  final GeoPoint? initial;

  /// Tasdiqlash tugmasi matni (standart — "Manzilni tasdiqlash").
  final String? confirmLabel;

  const MapPickerArgs({this.initial, this.confirmLabel});
}

class MapPickerPage extends StatelessWidget {
  final GeoPoint? initial;
  final String? confirmLabel;

  const MapPickerPage({super.key, this.initial, this.confirmLabel});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MapPickerBloc>()..add(MapPickerStarted(initial)),
      child: _MapPickerView(confirmLabel: confirmLabel),
    );
  }
}

class _MapPickerView extends StatefulWidget {
  final String? confirmLabel;

  const _MapPickerView({this.confirmLabel});

  @override
  State<_MapPickerView> createState() => _MapPickerViewState();
}

class _MapPickerViewState extends State<_MapPickerView> {
  ym.YandexMapController? _controller;
  int _handledMoveId = 0;

  /// Foydalanuvchi xaritani o'zi surdi — boshlang'ich kamera qayta urinishi to'xtaydi.
  bool _userMoved = false;
  int _handledNotFoundId = 0;
  final _search = TextEditingController();
  final _searchFocus = FocusNode();

  Future<void> _moveTo(GeoPoint point, {bool animate = true}) async {
    // Xarita yo'q (iOS simulyatori): nuqta to'g'ridan-to'g'ri tanlanadi.
    if (!MapSupport.canRenderMap) {
      context.read<MapPickerBloc>().add(MapPickerCameraIdle(point));
      return;
    }
    final controller = _controller;
    if (controller == null) return;
    await controller.moveCamera(
      ym.CameraUpdate.newCameraPosition(
        ym.CameraPosition(
          target: ym.Point(latitude: point.latitude, longitude: point.longitude),
          zoom: 16.5,
        ),
      ),
      animation: animate
          ? const ym.MapAnimation(type: ym.MapAnimationType.smooth, duration: 0.6)
          : null,
    );
  }

  /// "+" / "−" tugmalari: kattalashtirish va kichraytirish.
  Future<void> _zoom(int delta) async {
    final controller = _controller;
    if (controller == null) return;
    await controller.moveCamera(
      delta > 0 ? ym.CameraUpdate.zoomIn() : ym.CameraUpdate.zoomOut(),
      animation: const ym.MapAnimation(type: ym.MapAnimationType.smooth, duration: 0.25),
    );
  }

  void _onMapCreated(ym.YandexMapController controller) {
    _controller = controller;
    final state = context.read<MapPickerBloc>().state;
    _handledMoveId = state.moveId;
    // Sahifa ochilish animatsiyasi paytida birinchi surish e'tiborsiz
    // qolishi mumkin (xarita butun dunyoni ko'rsatadi) — qayta uriniladi.
    moveMapCameraReliably(
      controller,
      state.moveTarget ?? state.center,
      16.5,
      cancelled: () => _userMoved || !mounted,
    );
  }

  void _onCameraChanged(
    ym.CameraPosition position,
    ym.CameraUpdateReason reason,
    bool finished,
  ) {
    if (reason == ym.CameraUpdateReason.gestures) _userMoved = true;
    final bloc = context.read<MapPickerBloc>();
    if (finished) {
      bloc.add(MapPickerCameraIdle(
        GeoPoint(position.target.latitude, position.target.longitude),
      ));
    } else {
      bloc.add(const MapPickerCameraMoving());
    }
  }

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() {
      if (mounted) {
        context.read<MapPickerBloc>().add(MapPickerSearchFocusChanged(_searchFocus.hasFocus));
      }
    });
    // Xarita yo'q bo'lsa — boshlang'ich nuqta manzili darhol aniqlanadi.
    if (!MapSupport.canRenderMap) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final state = context.read<MapPickerBloc>().state;
        _handledMoveId = state.moveId;
        _moveTo(state.moveTarget ?? state.center, animate: false);
      });
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _submitSearch(String query) {
    FocusScope.of(context).unfocus();
    context.read<MapPickerBloc>().add(MapPickerSearchSubmitted(query));
  }

  void _select(AddressSuggestion item) {
    _search.text = item.title;
    FocusScope.of(context).unfocus();
    context.read<MapPickerBloc>()
      ..add(MapPickerSearchTextChanged(item.title))
      ..add(MapPickerSuggestionSelected(item));
  }

  void _clearSearch() {
    _search.clear();
    context.read<MapPickerBloc>()
      ..add(const MapPickerSearchTextChanged(''))
      ..add(const MapPickerQueryChanged(''))
      ..add(const MapPickerSearchClosed());
    _searchFocus.requestFocus();
  }

  /// "Xaritadan belgilash" — qidiruvni yopib, pinni qo'lda qo'yish.
  void _closeSearch() {
    FocusScope.of(context).unfocus();
    context.read<MapPickerBloc>().add(const MapPickerSearchClosed());
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final colors = context.color;
    final topInset = MediaQuery.paddingOf(context).top;

    return BlocConsumer<MapPickerBloc, MapPickerState>(
      listenWhen: (a, b) =>
          a.moveId != b.moveId ||
          a.notFoundId != b.notFoundId ||
          (b.locationError != null && a.locationError != b.locationError),
      listener: (context, state) {
        final target = state.moveTarget;
        if (state.moveId != _handledMoveId && target != null) {
          _handledMoveId = state.moveId;
          _moveTo(target);
        }
        if (state.notFoundId != _handledNotFoundId) {
          _handledNotFoundId = state.notFoundId;
        }
        final error = state.locationError;
        if (error != null) {
          AppToast.warning(context, AddressTexts.locationError(context, error));
        }
      },
      builder: (context, state) {
        final showPanel = state.searchStatus == AddressSearchStatus.results ||
            state.searchStatus == AddressSearchStatus.empty;
        final focused = state.searchFocused;
        return Scaffold(
          resizeToAvoidBottomInset: false,
          body: Stack(
            children: [
              Positioned.fill(
                child: !MapSupport.canRenderMap
                    ? const MapUnavailableView()
                    : ym.YandexMap(
                        nightModeEnabled: context.isDarkMode,
                        onMapCreated: _onMapCreated,
                        onCameraPositionChanged: _onCameraChanged,
                      ),
              ),
              Positioned.fill(child: _CenterPin(moving: state.resolving)),
              // Yuqori panel: orqaga + qidiruv
              Positioned(
                left: 16,
                right: 16,
                top: topInset + 8,
                child: Row(
                  children: [
                    _FloatingCircle(
                      icon: context.appSvgs.arrowLeft,
                      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                      onTap: () => context.pop(),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: _floatingDecoration(colors).copyWith(
                          border: focused
                              ? Border.all(color: colors.primary, width: 1.5)
                              : null,
                        ),
                        child: Row(
                          children: [
                            AppSvgIcon(context.appSvgs.search, size: 20, color: colors.hint),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _search,
                                focusNode: _searchFocus,
                                textInputAction: TextInputAction.search,
                                onSubmitted: _submitSearch,
                                onChanged: (v) => context.read<MapPickerBloc>()
                                  ..add(MapPickerSearchTextChanged(v))
                                  ..add(MapPickerQueryChanged(v)),
                                style: TextStyle(fontSize: 16, color: colors.textPrimary),
                                decoration: InputDecoration(
                                  isCollapsed: true,
                                  filled: false,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  hintText: s.searchAddressHint,
                                  hintStyle: TextStyle(fontSize: 16, color: colors.hint),
                                ),
                              ),
                            ),
                            if (state.searching ||
                                state.searchStatus == AddressSearchStatus.loading)
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            else if (state.searchText.isNotEmpty && focused)
                              GestureDetector(
                                onTap: _clearSearch,
                                child: Container(
                                  width: 20,
                                  height: 20,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: colors.textSecondary.withValues(alpha: 0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: AppSvgIcon(
                                    context.appSvgs.closeSmall,
                                    size: 14,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (showPanel)
                Positioned(
                  left: 16,
                  right: 16,
                  top: topInset + 8 + 48 + 10,
                  child: state.searchStatus == AddressSearchStatus.empty
                      ? _NotFoundCard(onPickOnMap: _closeSearch)
                      : _ResultsCard(
                          items: state.suggestions,
                          query: state.query,
                          origin: state.center,
                          onTap: _select,
                        ),
                ),
              if (!(showPanel && focused))
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 16, bottom: 12),
                      child: MapZoomButtons(
                        onZoomIn: () => _zoom(1),
                        onZoomOut: () => _zoom(-1),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 16, bottom: 16),
                      child: _FloatingCircle(
                        icon: context.appSvgs.target,
                        tooltip: s.myLocation,
                        loading: state.locating,
                        onTap: state.locating
                            ? null
                            : () => context
                                .read<MapPickerBloc>()
                                .add(const MapPickerMyLocationRequested()),
                      ),
                    ),
                    _AddressPanel(state: state, confirmLabel: widget.confirmLabel),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

BoxDecoration _floatingDecoration(AppThemeColors colors) => BoxDecoration(
      color: colors.surface,
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.12),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );

/// Xarita ustidagi 48px oq doira tugma.
class _FloatingCircle extends StatelessWidget {
  final String icon;
  final String tooltip;
  final VoidCallback? onTap;
  final bool loading;

  const _FloatingCircle({
    required this.icon,
    required this.tooltip,
    this.onTap,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    return Tooltip(
      message: tooltip,
      child: Container(
        width: 48,
        height: 48,
        decoration: _floatingDecoration(colors),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Center(
              child: loading
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.primary,
                      ),
                    )
                  : AppSvgIcon(icon, size: 22, color: colors.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

/// Xarita markazidagi pin: "Yetkazish shu yerga" yorlig'i, doira, oyoqcha va
/// soya. Oyoqcha uchi aynan markazda.
class _CenterPin extends StatelessWidget {
  final bool moving;

  const _CenterPin({required this.moving});

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    // Pin balandligi: 28 + 44 + 16 = 88 → uchi markazda bo'lishi uchun.
    return IgnorePointer(
      child: Center(
        child: Transform.translate(
          offset: const Offset(0, -41),
          child: AnimatedSlide(
            duration: const Duration(milliseconds: 180),
            offset: moving ? const Offset(0, -0.06) : Offset.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.c111827,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    context.s.deliverHere,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 16 / 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: colors.primary.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: AppSvgIcon(context.appSvgs.location, size: 22, color: Colors.white),
                ),
                Container(width: 3, height: 16, color: colors.primary),
                Container(
                  width: 14,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.25),
                    borderRadius: const BorderRadius.all(Radius.elliptical(7, 3)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddressPanel extends StatelessWidget {
  final MapPickerState state;
  final String? confirmLabel;

  const _AddressPanel({required this.state, this.confirmLabel});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final colors = context.color;
    final String text;
    if (state.resolving) {
      text = s.determiningAddress;
    } else if (state.address.isEmpty) {
      text = s.addressNotFound;
    } else {
      text = state.address;
    }
    final bottom = MediaQuery.paddingOf(context).bottom;

    // Dizayn 7.2 / 7.2c: tanlangan manzil + "Manzilni tasdiqlash".
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, 20, 20, bottom < 20 ? 20 : bottom),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: AppColors.c0F1733.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: AppSvgIcon(context.appSvgs.location, size: 22, color: colors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.selectedAddressLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        height: 20 / 15,
                        fontWeight: FontWeight.w600,
                        color: state.resolving ? colors.textSecondary : colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              if (state.resolving)
                const Padding(
                  padding: EdgeInsets.only(left: 8, top: 12),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          AppButton(
            label: confirmLabel ?? s.confirmLocation,
            onPressed: state.canConfirm
                ? () => context.pop(
                      PickedLocation(point: state.center, address: state.address),
                    )
                : null,
          ),
        ],
      ),
    );
  }
}

/// Qidiruv natijalari kartasi (dizayn 7.2b).
class _ResultsCard extends StatelessWidget {
  final List<AddressSuggestion> items;
  final String query;
  final GeoPoint origin;
  final ValueChanged<AddressSuggestion> onTap;

  const _ResultsCard({
    required this.items,
    required this.query,
    required this.origin,
    required this.onTap,
  });

  String _distance(AppStrings s, AddressSuggestion item) {
    final point = item.point;
    if (point == null) return '';
    final meters = origin.distanceTo(point);
    if (meters < 1000) return s.m('${(meters / 10).round() * 10}');
    return s.km((meters / 1000).toStringAsFixed(1));
  }

  /// Qidiruv so'zlariga mos qismlar qalin (w700), qolgani — w500.
  List<TextSpan> _highlight(String text) {
    final words = query
        .toLowerCase()
        .split(RegExp(r'[\s,]+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final spans = <TextSpan>[];
    final lower = text.toLowerCase();
    var i = 0;
    while (i < text.length) {
      String? hit;
      for (final w in words) {
        final atWordStart = i == 0 || RegExp(r'[\s,]').hasMatch(text[i - 1]);
        if (atWordStart && lower.startsWith(w, i)) {
          if (hit == null || w.length > hit.length) hit = w;
        }
      }
      if (hit != null) {
        spans.add(TextSpan(
          text: text.substring(i, i + hit.length),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ));
        i += hit.length;
      } else {
        final last = spans.isEmpty ? null : spans.last;
        if (last != null && last.style == null) {
          spans[spans.length - 1] = TextSpan(text: '${last.text}${text[i]}');
        } else {
          spans.add(TextSpan(text: text[i]));
        }
        i++;
      }
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.c0F1733.withValues(alpha: 0.14),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
            child: Text(
              s.searchResults,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.textSecondary),
            ),
          ),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.only(left: 62, right: 14),
                child: Divider(height: 1, thickness: 1, color: c.border),
              ),
            Material(
              color: i == 0 ? c.primary.withValues(alpha: 0.06) : Colors.transparent,
              child: InkWell(
                onTap: () => onTap(items[i]),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: c.surfaceSecondary,
                          shape: BoxShape.circle,
                        ),
                        child: AppSvgIcon(
                          context.appSvgs.location,
                          size: 18,
                          color: i == 0 ? c.primary : c.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text.rich(
                              TextSpan(children: _highlight(items[i].title)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: c.textPrimary,
                              ),
                            ),
                            if (items[i].subtitle.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                items[i].subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 12, color: c.textSecondary),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _distance(s, items[i]),
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c.hint),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Manzil topilmadi" kartasi (dizayn 7.2d).
class _NotFoundCard extends StatelessWidget {
  final VoidCallback onPickOnMap;

  const _NotFoundCard({required this.onPickOnMap});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.c0F1733.withValues(alpha: 0.14),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: c.surfaceSecondary, shape: BoxShape.circle),
            child: AppSvgIcon(context.appSvgs.search, size: 24, color: c.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            s.addressSearchNotFound,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.textPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            s.addressNotFoundHint,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, height: 18 / 12.5, color: c.textSecondary),
          ),
          const SizedBox(height: 8),
          Material(
            color: c.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: onPickOnMap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppSvgIcon(context.appSvgs.map, size: 16, color: c.primary),
                    const SizedBox(width: 6),
                    Text(
                      s.pickOnMap,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: c.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
