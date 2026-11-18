import '../../../../src.dart';

/// Band qilish uchun kun va vaqt oralig'ini tanlash.
///
/// Kunlar — bugundan boshlab 7 kun (gorizontal), vaqt — 4 ta oraliq.
/// Bugun uchun o'tib ketgan oraliqlar o'chirib qo'yiladi.
class BookingSchedulePicker extends StatelessWidget {
  final DateTime? date;
  final String? timeSlot;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<String> onTimeSlotChanged;
  final String? errorText;

  const BookingSchedulePicker({
    super.key,
    required this.date,
    required this.timeSlot,
    required this.onDateChanged,
    required this.onTimeSlotChanged,
    this.errorText,
  });

  /// (boshlanish soati, matn)
  static const List<(int, String)> slots = [
    (9, '09:00–12:00'),
    (12, '12:00–15:00'),
    (15, '15:00–18:00'),
    (18, '18:00–21:00'),
  ];

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  static bool isSlotAvailable(DateTime day, int startHour) {
    final now = DateTime.now();
    if (_day(day) != _day(now)) return true;
    // Bugun: oraliq boshlanishiga kamida 1 soat qolgan bo'lishi kerak.
    return startHour > now.hour;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final colors = context.color;
    final today = _day(DateTime.now());
    final days = [for (var i = 0; i < 7; i++) today.add(Duration(days: i))];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AppSvgIcon(context.appSvgs.calendar, size: 20, color: colors.primary),
            const SizedBox(width: 8),
            Text(s.bookingDate, style: context.appTextTheme.titleSmall),
            Text(' *', style: context.appTextTheme.titleSmall.copyWith(color: colors.danger)),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 68,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: days.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final day = days[index];
              final selected = date != null && _day(date!) == day;
              final label = index == 0
                  ? s.today
                  : index == 1
                      ? s.tomorrow
                      : s.weekdayShort(day.weekday);
              return _ChoiceBox(
                width: 64,
                selected: selected,
                onTap: () => onDateChanged(day),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.appTextTheme.labelSmall.copyWith(
                        color: selected ? colors.onPrimary : colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${day.day}',
                      style: context.appTextTheme.headlineSmall.copyWith(
                        color: selected ? colors.onPrimary : colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            AppSvgIcon(context.appSvgs.timeCircle, size: 20, color: colors.primary),
            const SizedBox(width: 8),
            Text(s.bookingTime, style: context.appTextTheme.titleSmall),
            Text(' *', style: context.appTextTheme.titleSmall.copyWith(color: colors.danger)),
          ],
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - 8) / 2;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (start, label) in slots)
                  Builder(builder: (context) {
                    final enabled = date == null || isSlotAvailable(date!, start);
                    final selected = timeSlot == label;
                    return Opacity(
                      opacity: enabled ? 1 : 0.4,
                      child: _ChoiceBox(
                        width: width,
                        height: 46,
                        selected: selected,
                        onTap: enabled ? () => onTimeSlotChanged(label) : null,
                        child: Text(
                          label,
                          style: context.appTextTheme.labelLarge.copyWith(
                            color: selected ? colors.onPrimary : colors.textPrimary,
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            );
          },
        ),
        if (errorText != null) ...[
          const SizedBox(height: 8),
          Text(
            errorText!,
            style: context.appTextTheme.caption.copyWith(color: colors.danger),
          ),
        ],
      ],
    );
  }
}

class _ChoiceBox extends StatelessWidget {
  final double width;
  final double? height;
  final bool selected;
  final VoidCallback? onTap;
  final Widget child;

  const _ChoiceBox({
    required this.width,
    required this.selected,
    required this.onTap,
    required this.child,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    final radius = context.radius.button;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: selected ? colors.primary : colors.surface,
        borderRadius: radius,
        border: Border.all(color: selected ? colors.primary : colors.border),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Center(child: child),
        ),
      ),
    );
  }
}
