import 'dart:async';

import 'package:flutter/services.dart';

import '../../../../src.dart';

/// Xizmatlar filtri oynasi (dizayn 2.2–2.2d): kategoriya (bittasi) va uning
/// yo'nalishi, narx oralig'i va reyting. Natija — [ServiceFilter] (bekor qilinsa `null`).
class ServicesFilterSheet extends StatefulWidget {
  /// Bo'sh bo'lsa — kategoriya bo'limi ko'rsatilmaydi.
  final List<CategoryEntity> categories;

  /// Kategoriyalar hali yuklanmoqda — bo'lim o'rnida skeleton.
  final bool categoriesLoading;
  final ServiceFilter initial;
  final String? keywords;

  /// Sarlavha (standart — "Filtr").
  final String? title;

  /// "Xizmat nomi" qidiruv maydoni (usta profili, dizayn 2.7).
  final bool showSearch;

  /// Natijalar sonini hisoblash (berilmasa — `GetServicesUseCase` orqali).
  final int Function(ServiceFilter filter)? localCount;

  /// [initial] filtr bo'yicha natijalar soni (ro'yxat sahifasida ma'lum).
  /// Oyna ochilganda so'rov yuborilmaydi; son faqat filtr o'zgarganda
  /// (debounce bilan) serverdan qayta hisoblanadi.
  final int? initialCount;

  const ServicesFilterSheet({
    super.key,
    required this.categories,
    this.categoriesLoading = false,
    this.initial = ServiceFilter.empty,
    this.keywords,
    this.title,
    this.showSearch = false,
    this.localCount,
    this.initialCount,
  });

  /// [categoriesBloc] berilsa, oyna kategoriyalarni kuzatadi: ular hali
  /// yuklanmagan bo'lsa skeleton chiqadi va kelishi bilan ko'rinadi.
  static Future<ServiceFilter?> show(
    BuildContext context, {
    List<CategoryEntity> categories = const [],
    CategoriesBloc? categoriesBloc,
    ServiceFilter initial = ServiceFilter.empty,
    String? keywords,
    String? title,
    bool showSearch = false,
    int Function(ServiceFilter filter)? localCount,
    int? initialCount,
  }) {
    return showModalBottomSheet<ServiceFilter>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) {
        Widget sheet(List<CategoryEntity> items, {bool loading = false}) => ServicesFilterSheet(
              categories: items,
              categoriesLoading: loading,
              initial: initial,
              keywords: keywords,
              title: title,
              showSearch: showSearch,
              localCount: localCount,
              initialCount: initialCount,
            );
        final bloc = categoriesBloc;
        if (bloc == null) return sheet(categories);
        return BlocBuilder<CategoriesBloc, CategoriesState>(
          bloc: bloc,
          builder: (_, state) => sheet(
            state.categories,
            loading: state.categories.isEmpty && state.status != CategoriesStatus.failure,
          ),
        );
      },
    );
  }

  @override
  State<ServicesFilterSheet> createState() => _ServicesFilterSheetState();
}

class _ServicesFilterSheetState extends State<ServicesFilterSheet> {
  late int? _category =
      widget.initial.categoryIds.isEmpty ? null : widget.initial.categoryIds.first;
  late int? _subCategory = widget.initial.subCategoryId;

  /// Yo'nalishlar ro'yxati ochiqmi (dizayn 2.2c).
  bool _subOpen = false;

  late RangeValues _price = RangeValues(
    (widget.initial.minPrice ?? 50000).toDouble(),
    (widget.initial.maxPrice ?? 500000).toDouble(),
  );
  late bool _priceTouched =
      widget.initial.minPrice != null || widget.initial.maxPrice != null;
  late final TextEditingController _minCtrl =
      TextEditingController(text: formatNumber(_price.start));
  late final TextEditingController _maxCtrl =
      TextEditingController(text: formatNumber(_price.end));
  late double? _rating = widget.initial.minRating;
  late final TextEditingController _query =
      TextEditingController(text: widget.initial.query ?? '');

  late int? _count = widget.localCount?.call(widget.initial) ?? widget.initialCount;
  int _request = 0;

  /// Filtr o'zgarishlari to'xtagach bitta so'rov (har bosishda emas).
  static const Duration _countDebounce = Duration(milliseconds: 400);
  Timer? _countTimer;

  CategoryEntity? get _selectedCategory {
    for (final c in widget.categories) {
      if (c.id == _category) return c;
    }
    return null;
  }

  void _selectCategory(int id) {
    _changed(() {
      _category = _category == id ? null : id;
      _subCategory = null;
      _subOpen = false;
    });
  }

  @override
  void dispose() {
    _countTimer?.cancel();
    _query.dispose();
    _minCtrl.dispose();
    _maxCtrl.dispose();
    super.dispose();
  }

  /// Figma v9: narx slayderi olib tashlandi — narx "Dan"/"Gacha"
  /// maydonlariga qo'lda kiritiladi.
  void _setPrice({double? start, double? end}) => _changed(() {
        _price = RangeValues(start ?? _price.start, end ?? _price.end);
        _priceTouched = true;
      });

  ServiceFilter get _filter => ServiceFilter(
        categoryIds: {if (_category != null) _category!},
        subCategoryId: _category == null ? null : _subCategory,
        minPrice: _priceTouched ? _price.start.round() : null,
        maxPrice: _priceTouched ? _price.end.round() : null,
        minRating: _rating,
        query: _query.text.trim().isEmpty ? null : _query.text.trim(),
      );

  void _changed(VoidCallback change) {
    setState(change);
    final local = widget.localCount;
    if (local != null) {
      setState(() => _count = local(_filter));
      return;
    }
    _countTimer?.cancel();
    _countTimer = Timer(_countDebounce, _loadCount);
  }

  Future<void> _loadCount() async {
    final request = ++_request;
    final result = await sl<GetServicesUseCase>()(
      GetServicesParams(keywords: widget.keywords, filter: _filter),
    );
    if (!mounted || request != _request) return;
    result.fold((_) {}, (r) => setState(() => _count = r.totalCount));
  }

  void _reset() => _changed(() {
        _category = null;
        _subCategory = null;
        _subOpen = false;
        _price = const RangeValues(50000, 500000);
        _priceTouched = false;
        _minCtrl.text = formatNumber(_price.start);
        _maxCtrl.text = formatNumber(_price.end);
        _rating = null;
        _query.clear();
      });

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: context.h * 0.88),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title ?? s.filter,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: AppSvgIcon(context.appSvgs.closeSmall, size: 24, color: c.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.showSearch) ...[
                      _head(context, s.serviceName, null),
                      const SizedBox(height: 10),
                      _SearchField(controller: _query, onChanged: () => _changed(() {})),
                      const SizedBox(height: 18),
                    ],
                    if (widget.categories.isNotEmpty) ...[
                      _categorySection(context),
                      const SizedBox(height: 18),
                    ] else if (widget.categoriesLoading) ...[
                      const _CategorySkeleton(),
                      const SizedBox(height: 18),
                    ],
                    _head(
                      context,
                      s.priceLabel,
                      '${formatNumber(_price.start)} – ${formatSum(_price.end, currency: s.sum)}',
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _PriceBox(
                            label: s.priceFrom,
                            hint: '0',
                            controller: _minCtrl,
                            onChanged: (v) => _setPrice(start: v),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _PriceBox(
                            label: s.priceTo,
                            hint: s.priceNoLimit,
                            controller: _maxCtrl,
                            onChanged: (v) => _setPrice(end: v),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _head(context, s.ratingTitle, null),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (final (i, value) in const [null, 4.5, 4.0, 3.5].indexed) ...[
                          if (i > 0) const SizedBox(width: 8),
                          Expanded(
                            child: _RatingChip(
                              value: value,
                              selected: _rating == value,
                              onTap: () => _changed(() => _rating = value),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 18),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  SizedBox(
                    width: 120,
                    child: _OutlineButton(label: s.reset, onTap: _reset),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      // Natijalar soni (serverdan, 400 ms kechikish bilan).
                      label: _count == null ? s.showResultsPlain : s.showResults(_count!),
                      expand: true,
                      onPressed: () => Navigator.of(context).pop(_filter),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Filtrdagi 6 ta asosiy kategoriya (dizayn 2.2): rasm, nom va tartib —
  /// bosh sahifadagi kabi.
  List<(CategoryEntity, String, String)> _visibleCategories(BuildContext context) {
    final s = context.s;
    final pngs = context.appPngs;
    final order = [
      ('santex', s.tilePlumbing, pngs.catIconPlumbing),
      ('elektr', s.tileElectrical, pngs.catIconElectrical),
      ('maishiy', s.tileAppliances, pngs.catIconAppliances),
      ('tozala', s.tileCleaning, pngs.catIconCleaning),
      ('tamir', s.tileRepair, pngs.catIconRepair),
      ('dezinf', s.tileDisinfection, pngs.catIconDisinfection),
    ];
    return [
      for (final (slug, label, icon) in order)
        for (final cat in widget.categories)
          if (cat.slug.contains(slug)) (cat, label, icon),
    ];
  }

  /// Kategoriya tugmalari (2 ustun) va "Yo'nalish" ochiladigan ro'yxati.
  Widget _categorySection(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final lang = context.lang;
    final category = _selectedCategory;
    CategoryEntity? sub;
    for (final e in category?.children ?? const <CategoryEntity>[]) {
      if (e.id == _subCategory) sub = e;
    }
    String? catLabel;
    for (final (cat, label, _) in _visibleCategories(context)) {
      if (cat.id == category?.id) catLabel = label;
    }
    final catName = catLabel ?? category?.titleOf(lang) ?? '';
    final headText = category == null
        ? null
        : sub == null
            ? catName
            : s.categoryWithSub(catName, 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                s.category,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.textPrimary),
              ),
            ),
            if (headText != null)
              Text(
                headText,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.primary),
              ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - 8) / 2;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (cat, label, icon) in _visibleCategories(context))
                  SizedBox(
                    width: width,
                    child: _CategoryButton(
                      label: label,
                      icon: icon,
                      selected: cat.id == _category,
                      onTap: () => _selectCategory(cat.id),
                    ),
                  ),
              ],
            );
          },
        ),
        if (category != null && category.children.isNotEmpty) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                s.subCategoryLabel,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.textSecondary),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  s.insideCategory(catName),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.hint),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () => setState(() => _subOpen = !_subOpen),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: sub != null ? c.primaryLight : c.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _subOpen || sub != null ? c.primary : c.border,
                  width: _subOpen || sub != null ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  AppSvgIcon(
                    context.appSvgs.category,
                    size: 18,
                    color: sub != null ? c.primary : c.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      sub?.titleOf(lang) ?? s.allSubCategories,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: sub != null ? FontWeight.w600 : FontWeight.w500,
                        color: sub != null ? c.primary : c.textPrimary,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _subOpen ? 0.5 : 0,
                    duration: const Duration(milliseconds: 150),
                    child: AppSvgIcon(context.appSvgs.chevronDown, size: 20, color: c.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            alignment: Alignment.topCenter,
            child: !_subOpen
                ? const SizedBox(width: double.infinity)
                : Container(
                    margin: const EdgeInsets.only(top: 6),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.border),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0F1733).withValues(alpha: 0.16),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _SubOption(
                          label: s.allSubCategories,
                          selected: _subCategory == null,
                          onTap: () => _changed(() {
                            _subCategory = null;
                            _subOpen = false;
                          }),
                        ),
                        for (final e in category.children)
                          _SubOption(
                            label: e.titleOf(lang),
                            // `services_count` — `GET /public/categories` dan.
                            count: e.servicesCount > 0 ? e.servicesCount : null,
                            selected: _subCategory == e.id,
                            onTap: () => _changed(() {
                              _subCategory = e.id;
                              _subOpen = false;
                            }),
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ],
    );
  }

  Widget _head(BuildContext context, String title, String? trailing) {
    final c = context.color;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.textPrimary),
          ),
        ),
        if (trailing != null)
          Text(
            trailing,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.primary),
          ),
      ],
    );
  }
}

/// "Xizmat nomi" qidiruv maydoni (ko'k hoshiya, ✕ tozalash).
class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onChanged;

  const _SearchField({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.primary, width: 1.5),
      ),
      child: Row(
        children: [
          AppSvgIcon(context.appSvgs.search, size: 20, color: c.primary),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: (_) => onChanged(),
              textInputAction: TextInputAction.search,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: c.textPrimary),
              decoration: InputDecoration(
                isCollapsed: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: context.s.servicesSearchHint,
                hintStyle: TextStyle(fontSize: 15, color: c.hint),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (_, value, __) => value.text.isEmpty
                ? const SizedBox.shrink()
                : GestureDetector(
                    onTap: () {
                      controller.clear();
                      onChanged();
                    },
                    child: AppSvgIcon(context.appSvgs.closeSmall, size: 18, color: c.hint),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Kategoriya tugmasi (dizayn `CatButton`): 44 balandlik, tanlanganda ko'k
/// fon/hoshiya va ✓.
class _CategoryButton extends StatelessWidget {
  final String label;
  final String icon;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 48,
        padding: const EdgeInsets.fromLTRB(6, 0, 10, 0),
        decoration: BoxDecoration(
          color: selected ? c.primaryLight : c.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? c.primary : c.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.asset(icon, width: 36, height: 36, fit: BoxFit.cover),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? c.primary : c.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Yo'nalishlar ro'yxatidagi qator (dizayn `DropdownMenu` / `Option`).
class _SubOption extends StatelessWidget {
  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  const _SubOption({
    required this.label,
    this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 38,
        color: selected ? c.primaryLight : null,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? c.primary : c.textPrimary,
                ),
              ),
            ),
            if (selected)
              AppSvgIcon(context.appSvgs.check, size: 18, color: c.primary)
            else if (count != null)
              Text(
                context.s.countPieces(count!),
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.hint),
              ),
          ],
        ),
      ),
    );
  }
}

class _PriceBox extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final ValueChanged<double> onChanged;

  const _PriceBox({
    required this.label,
    required this.hint,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    // Ixcham (≈44 px): ichki TextField'ga mavzudagi 14 px padding tushmasin.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              height: 13 / 10.5,
              fontWeight: FontWeight.w500,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: 1),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  inputFormatters: [_ThousandsFormatter()],
                  onChanged: (text) {
                    final digits = text.replaceAll(RegExp(r'\D'), '');
                    onChanged(double.tryParse(digits) ?? 0);
                  },
                  style: TextStyle(
                    fontSize: 14,
                    height: 18 / 14,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    filled: false,
                    hintText: hint,
                    hintStyle: TextStyle(
                      fontSize: 14,
                      height: 18 / 14,
                      fontWeight: FontWeight.w600,
                      color: c.hint,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                context.s.sum,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.hint),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Faqat raqamlar, 3 xonadan bo'shliq bilan: 1500000 → "1 500 000".
class _ThousandsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 9) digits = digits.substring(0, 9);
    final text = digits.isEmpty ? '' : formatNumber(int.parse(digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _RatingChip extends StatelessWidget {
  final double? value;
  final bool selected;
  final VoidCallback onTap;

  const _RatingChip({required this.value, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final fg = selected ? Colors.white : c.textPrimary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? c.primary : c.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? c.primary : c.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (value != null) ...[
              AppSvgIcon(
                context.appSvgs.starBold,
                size: 14,
                color: selected ? Colors.white : c.warning,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              value == null ? context.s.all : '${value!.toStringAsFixed(1)}+',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: fg),
            ),
          ],
        ),
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _OutlineButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: c.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          height: 50,
          child: Center(
            child: Text(
              label,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kategoriyalar yuklanayotganda (filtr oynasi birinchi ochilganda).
class _CategorySkeleton extends StatelessWidget {
  const _CategorySkeleton();

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    Widget box(double width, double height) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: c.surfaceSecondary,
            borderRadius: BorderRadius.circular(12),
          ),
        );
    return AppSkeleton.zone(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          box(110, 16),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final w in const [118.0, 96.0, 132.0, 104.0, 120.0, 90.0]) box(w, 40),
            ],
          ),
        ],
      ),
    );
  }
}
