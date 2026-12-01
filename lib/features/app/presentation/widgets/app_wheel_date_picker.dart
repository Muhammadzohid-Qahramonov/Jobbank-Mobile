import 'package:flutter/services.dart';

import '../../../../src.dart';

/// iOS uslubidagi g'ildirakli sana tanlagich (kun · oy · yil), pastdan
/// chiqadigan oynada (Figma 6.13). Markazdagi qiymat qalin, yonidagilar
/// xiralashib boradi.
///
/// ```dart
/// final date = await AppWheelDatePicker.show(context, title: s.birthDate,
///     initial: DateTime(2000, 5, 12), first: DateTime(1920), last: DateTime.now());
/// ```
class AppWheelDatePicker extends StatefulWidget {
  final String title;
  final DateTime initial;
  final DateTime first;
  final DateTime last;

  const AppWheelDatePicker({
    super.key,
    required this.title,
    required this.initial,
    required this.first,
    required this.last,
  });

  static Future<DateTime?> show(
    BuildContext context, {
    required String title,
    required DateTime initial,
    required DateTime first,
    required DateTime last,
  }) {
    return showModalBottomSheet<DateTime>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      elevation: 0,
      barrierColor: AppColors.c0A0F1F.withValues(alpha: 0.40),
      builder: (_) => AppWheelDatePicker(
        title: title,
        initial: initial.isBefore(first) ? first : (initial.isAfter(last) ? last : initial),
        first: first,
        last: last,
      ),
    );
  }

  @override
  State<AppWheelDatePicker> createState() => _AppWheelDatePickerState();
}

class _AppWheelDatePickerState extends State<AppWheelDatePicker> {
  late final _date = WheelDateCubit(widget.initial);
  int get _day => _date.state.day;
  int get _month => _date.state.month;
  int get _year => _date.state.year;

  late final FixedExtentScrollController _dayCtrl =
      FixedExtentScrollController(initialItem: _day - 1);
  late final FixedExtentScrollController _monthCtrl =
      FixedExtentScrollController(initialItem: _month - 1);
  late final FixedExtentScrollController _yearCtrl =
      FixedExtentScrollController(initialItem: _year - widget.first.year);

  @override
  void dispose() {
    _date.close();
    _dayCtrl.dispose();
    _monthCtrl.dispose();
    _yearCtrl.dispose();
    super.dispose();
  }

  int get _daysInMonth => _date.state.daysInMonth;

  /// Oy / yil o'zgarganda kun oxirgi kunga tushirilgan bo'lsa (31-fevral) —
  /// kun barabani ham o'sha kunga suriladi.
  void _syncDayWheel(int before) {
    if (_day == before) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_dayCtrl.hasClients) _dayCtrl.jumpToItem(_day - 1);
    });
  }

  void _setMonth(int month) {
    final before = _day;
    _date.setMonth(month);
    _syncDayWheel(before);
  }

  void _setYear(int year) {
    final before = _day;
    _date.setYear(year);
    _syncDayWheel(before);
  }

  DateTime get _value {
    final d = DateTime(_year, _month, _day);
    if (d.isAfter(widget.last)) return widget.last;
    if (d.isBefore(widget.first)) return widget.first;
    return d;
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<WheelDateCubit, WheelDateState>(
        bloc: _date,
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final years = widget.last.year - widget.first.year + 1;
    final bottom = MediaQuery.paddingOf(context).bottom;
    const font = AppTextStyles.fontFamily;

    Widget toolbarButton(String label, FontWeight weight, VoidCallback onTap) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            height: 52,
            child: Center(
              child: Text(
                label,
                style: TextStyle(fontFamily: font, fontSize: 16, fontWeight: weight, color: c.primary),
              ),
            ),
          ),
        );

    // Liquid Glass sheet.
    return GlassSurface.sheet(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottom > 0 ? bottom : 34),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Toolbar: Bekor qilish · sarlavha · Tayyor (Figma 6.13)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  toolbarButton(s.cancel, FontWeight.w400, () => Navigator.of(context).pop()),
                  Expanded(
                    child: Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: font,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  toolbarButton(s.done, FontWeight.w700, () => Navigator.of(context).pop(_value)),
                ],
              ),
            ),
            Container(height: 1, color: c.border),
            SizedBox(
              height: 224,
              child: Stack(
                children: [
                  // Tanlangan qator foni
                  Positioned(
                    left: 12,
                    right: 12,
                    top: 92,
                    height: 40,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.surfaceSecondary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 80,
                          child: _Wheel(
                            controller: _dayCtrl,
                            count: _daysInMonth,
                            selected: _day - 1,
                            label: (i) => '${i + 1}',
                            onChanged: (i) => _date.setDay(i + 1),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          flex: 150,
                          child: _Wheel(
                            controller: _monthCtrl,
                            count: 12,
                            selected: _month - 1,
                            label: (i) => s.monthName(i + 1),
                            onChanged: (i) => _setMonth(i + 1),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          flex: 100,
                          child: _Wheel(
                            controller: _yearCtrl,
                            count: years,
                            selected: _year - widget.first.year,
                            label: (i) => '${widget.first.year + i}',
                            onChanged: (i) => _setYear(widget.first.year + i),
                          ),
                        ),
                      ],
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
}

/// Bitta g'ildirak ustuni (Figma 6.13): markaz — 21/600, ±1 — 18/400 (0.55),
/// ±2 — 16/400 (0.30), ±3 — 16/400 (0.15). Qator balandligi 36.
class _Wheel extends StatelessWidget {
  final FixedExtentScrollController controller;
  final int count;
  final int selected;
  final String Function(int index) label;
  final ValueChanged<int> onChanged;

  const _Wheel({
    required this.controller,
    required this.count,
    required this.selected,
    required this.label,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: 36,
      diameterRatio: 40,
      perspective: 0.0001,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: (i) {
        HapticFeedback.selectionClick();
        onChanged(i);
      },
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: count,
        builder: (context, i) {
          final distance = (i - selected).abs();
          final (double size, FontWeight weight, double opacity) = switch (distance) {
            0 => (21.0, FontWeight.w600, 1.0),
            1 => (18.0, FontWeight.w400, 0.55),
            2 => (16.0, FontWeight.w400, 0.30),
            _ => (16.0, FontWeight.w400, 0.15),
          };
          return Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 120),
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: size,
                  fontWeight: weight,
                  color: c.textPrimary.withValues(alpha: opacity),
                ),
                child: Text(label(i), maxLines: 1),
              ),
            ),
          );
        },
      ),
    );
  }
}
