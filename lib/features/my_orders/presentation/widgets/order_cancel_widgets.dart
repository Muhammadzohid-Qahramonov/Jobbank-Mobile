import '../../../../src.dart';

/// Bekor qilish sababi nomlari.
extension MyOrderCancelReasonView on MyOrderCancelReason {
  /// "Rejalarim o'zgardi" — tanlash oynasi va tafsilotdagi belgi.
  String labelOf(AppStrings s) => switch (this) {
        MyOrderCancelReason.masterLate => s.reasonMasterLate,
        MyOrderCancelReason.foundAnother => s.reasonFoundAnother,
        MyOrderCancelReason.wrongOrder => s.reasonWrongOrder,
        MyOrderCancelReason.plansChanged => s.reasonPlansChanged,
        MyOrderCancelReason.other => s.reasonOther,
      };

  /// "rejalar o'zgardi" — kartadagi "Sabab: …" qatori uchun.
  String shortOf(AppStrings s) => switch (this) {
        MyOrderCancelReason.masterLate => s.reasonMasterLateShort,
        MyOrderCancelReason.foundAnother => s.reasonFoundAnotherShort,
        MyOrderCancelReason.wrongOrder => s.reasonWrongOrderShort,
        MyOrderCancelReason.plansChanged => s.reasonPlansChangedShort,
        MyOrderCancelReason.other => s.reasonOtherShort,
      };
}

/// Bekor qilingan buyurtma vaqtlari.
extension MyOrderCancelView on MyOrderEntity {
  /// Kartadagi qator: "Bugun, 09:15 · 11:42 da bekor qilindi" yoki
  /// "8-noyabr, 14:20 · bekor qilindi".
  String? cancelledLineOf(AppStrings s) {
    final at = cancellation?.at;
    final d = date;
    if (at == null) return scheduleOf(s);
    if (d != null && DateUtils.isSameDay(d, at)) {
      return s.cancelledSameDay('${s.relativeDay(d)}, ${_hm(d)}', _hm(at));
    }
    return s.cancelledOn('${s.relativeDay(at)}, ${_hm(at)}');
  }
}

/// "Bugun, 11:42".
String cancelWhenOf(AppStrings s, DateTime at) => '${s.relativeDay(at)}, ${_hm(at)}';

String _hm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Kartadagi bekor qilish izohi (dizayn 5.10, `CancelReason`):
/// mutaxassis bekor qilganda — qizil, o'zingiz bekor qilganda — kulrang.
class OrderCancelNote extends StatelessWidget {
  final MyOrderCancellation cancellation;

  const OrderCancelNote({super.key, required this.cancellation});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final byMaster = cancellation.byMaster;
    final accent = byMaster ? c.danger : c.textSecondary;
    final reason = cancellation.reason;
    final system = switch (cancellation.code) {
      'no_response' => s.cancelNoResponse,
      'no_providers' => s.cancelNoProviders,
      _ => null,
    };
    final text = system ??
        (byMaster
            ? cancellation.comment
            : (reason != null ? s.reasonLine(reason.shortOf(s)) : cancellation.comment));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppSvgIcon(
                byMaster ? context.appSvgs.dangerBold : context.appSvgs.infoBold,
                size: 14,
                color: accent,
              ),
              const SizedBox(width: 6),
              Text(
                cancellation.bySystem
                    ? s.systemCancelled
                    : (byMaster ? s.masterCancelled : s.youCancelled),
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: accent),
              ),
            ],
          ),
          if (text.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              text,
              style: TextStyle(
                fontSize: 12.5,
                height: 18 / 12.5,
                fontWeight: FontWeight.w500,
                color: c.textPrimary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Buyurtmani bekor qilish" oynasi (dizayn 5.12): sabab, ixtiyoriy izoh,
/// ogohlantirish, "Ortga" / "Bekor qilish".
class CancelOrderSheet extends StatefulWidget {
  const CancelOrderSheet({super.key});

  static Future<(MyOrderCancelReason, String)?> show(BuildContext context) {
    return showGlassSheet<(MyOrderCancelReason, String)>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const CancelOrderSheet(),
    );
  }

  @override
  State<CancelOrderSheet> createState() => _CancelOrderSheetState();
}

class _CancelOrderSheetState extends State<CancelOrderSheet> {
  static const _maxLength = 300;

  final _comment = TextEditingController();
  final _form = CancelOrderFormCubit();
  MyOrderCancelReason? get _reason => _form.state.reason;

  @override
  void initState() {
    super.initState();
    _comment.addListener(() => _form.comment(_comment.text));
  }

  @override
  void dispose() {
    _form.close();
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<CancelOrderFormCubit, CancelOrderFormState>(
        bloc: _form,
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final media = MediaQuery.of(context);
    final labelStyle = TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.textSecondary);

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.9),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + media.padding.bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                s.cancelOrderTitle,
                style: TextStyle(
                  fontSize: 20,
                  height: 24 / 20,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                s.cancelOrderSubtitle,
                style: TextStyle(fontSize: 13, height: 18 / 13, color: c.textSecondary),
              ),
              for (final reason in MyOrderCancelReason.values) ...[
                const SizedBox(height: 10),
                _ReasonTile(
                  label: reason.labelOf(s),
                  selected: _reason == reason,
                  onTap: () => _form.reason(reason),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: Text(s.commentOptional, style: labelStyle)),
                  Text(
                    '${_comment.text.length} / $_maxLength',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c.hint),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _comment,
                minLines: 2,
                maxLines: 4,
                maxLength: _maxLength,
                textCapitalization: TextCapitalization.sentences,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 19 / 13.5,
                  fontWeight: FontWeight.w500,
                  color: c.textPrimary,
                ),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: context.s.cancelReasonHint,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                s.cancelCommentHint,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c.hint),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.warning.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSvgIcon(context.appSvgs.dangerBold, size: 18, color: c.warning),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s.cancelWarning,
                        style: TextStyle(
                          fontSize: 12,
                          height: 17 / 12,
                          fontWeight: FontWeight.w500,
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: AppButton.tonal(
                      label: s.back,
                      height: 52,
                      expand: true,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      label: s.cancelOrder,
                      variant: AppButtonVariant.danger,
                      height: 52,
                      expand: true,
                      onPressed: _reason == null
                          ? null
                          : () => Navigator.of(context).pop((_reason!, _comment.text.trim())),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReasonTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ReasonTile({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Material(
      color: selected ? c.primaryLight : c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: selected ? c.primary : c.border),
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: selected ? c.primary : c.border, width: 2),
                ),
                child: selected
                    ? Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
                      )
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    height: 18 / 15,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
