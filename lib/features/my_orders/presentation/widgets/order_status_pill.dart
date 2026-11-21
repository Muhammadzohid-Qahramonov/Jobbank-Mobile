import '../../../../src.dart';

/// Holat rangi va nomi.
extension MyOrderStatusView on MyOrderStatus {
  Color colorOf(BuildContext context) {
    final c = context.color;
    return switch (this) {
      MyOrderStatus.accepted => c.warning,
      MyOrderStatus.assigned => c.primary,
      MyOrderStatus.inProgress => c.warning,
      MyOrderStatus.completed => c.success,
      MyOrderStatus.cancelled => c.danger,
    };
  }

  String labelOf(AppStrings s) => switch (this) {
        MyOrderStatus.accepted => s.statusAccepted,
        MyOrderStatus.assigned => s.statusAssigned,
        MyOrderStatus.inProgress => s.statusInProgress,
        MyOrderStatus.completed => s.statusCompleted,
        MyOrderStatus.cancelled => s.statusCancelled,
      };
}

/// Buyurtma vaqti: "Bugun, 10:42", "5-noyabr, 10:00 · 3 soat",
/// tafsilotda — "Bugun, 10-noyabr · 10:42".
extension MyOrderScheduleView on MyOrderEntity {
  String? scheduleOf(AppStrings s, {bool withDate = false}) {
    final d = date;
    if (d == null) return null;
    final relative = s.relativeDay(d);
    final isNear = relative != s.dayMonth(d);
    final multiDay = (duration ?? '').contains(RegExp(r'kun|дн|day'));
    final hm = '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    final String main;
    if (withDate) {
      main = isNear ? '$relative, ${s.dayMonth(d)} · $hm' : '${s.dayMonth(d)} · $hm';
    } else if (multiDay) {
      // Ko'p kunlik ish: "28-oktabr · 2 kun".
      return '${s.dayMonth(d)} · $duration';
    } else {
      main = '$relative, $hm';
      final started = startedAt;
      if (status == MyOrderStatus.inProgress && started != null) {
        // "Bugun, 08:40 · ish 09:20 da boshlandi".
        return '$main · ${s.workStartedAt(_hm(started))}';
      }
    }
    return [main, if (duration != null) duration!].join(' · ');
  }
}

String _hm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Holat bosqichlari: progress chizig'i + "Qabul qilindi · Mutaxassis
/// biriktirildi · Bajarildi" yozuvlari (dizayn: `Progress` + `Steps`).
class OrderProgressSteps extends StatelessWidget {
  final MyOrderStatus status;

  /// Gradient hero ichida (oq ranglar).
  final bool onDark;

  const OrderProgressSteps({super.key, required this.status, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final step = status.step;
    final fill = onDark
        ? Colors.white
        : (status == MyOrderStatus.accepted ? c.warning : c.primary);
    final track = onDark ? Colors.white.withValues(alpha: 0.25) : c.border;
    final labels = [s.stepAccepted, s.stepAssigned, s.stepStarted, s.stepCompleted];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: status.progress,
            minHeight: onDark ? 6 : 4,
            backgroundColor: track,
            color: fill,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < labels.length; i++)
              Flexible(
                child: Text(
                  labels[i],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    height: 12 / 10,
                    fontWeight: i <= step ? FontWeight.w600 : FontWeight.w500,
                    color: onDark
                        ? Colors.white.withValues(alpha: i <= step ? 1 : 0.6)
                        : (i <= step ? c.primary : c.hint),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Dizayn: `Status` — nuqta + matn, rangli 12% fon.
class OrderStatusPill extends StatelessWidget {
  final MyOrderStatus status;

  /// Serverdagi aniq holat: `in_conversation` → "Usta bog'landi",
  /// `rejected` → "Rad etildi".
  final String? serverStatus;

  const OrderStatusPill({super.key, required this.status, this.serverStatus});

  @override
  Widget build(BuildContext context) {
    final color = status.colorOf(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            switch (serverStatus) {
              'in_conversation' => context.s.statusInConversation,
              'rejected' => context.s.statusRejected,
              _ => status.labelOf(context.s),
            },
            style: context.appTextTheme.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// 5 ta yulduz (baho ko'rsatish yoki tanlash).
class OrderRatingStars extends StatelessWidget {
  final int value;
  final double size;
  final double spacing;
  final ValueChanged<int>? onChanged;

  const OrderRatingStars({
    super.key,
    required this.value,
    this.size = 14,
    this.spacing = 4,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Padding(
            padding: EdgeInsets.only(right: i < 5 ? spacing : 0),
            child: GestureDetector(
              onTap: onChanged == null ? null : () => onChanged!(i),
              child: AppSvgIcon(
                context.appSvgs.starBold,
                size: size,
                color: i <= value ? c.warning : c.border,
              ),
            ),
          ),
      ],
    );
  }
}
