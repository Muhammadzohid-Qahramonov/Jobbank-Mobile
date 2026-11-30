import '../../../../src.dart';

/// Muvaffaqiyat qatori (dizayn: xulosa kartasidagi "Xizmat / Usta / Sana…").
class SuccessRow {
  final String icon;
  final String label;
  final String value;

  /// Qiymat rangi (masalan "Qabul qilindi · usta qidirilmoqda" — sariq).
  final Color? valueColor;

  const SuccessRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });
}

/// Muvaffaqiyat ekranidagi rangli holat belgisi ("● Usta qidirilmoqda…").
class SuccessStatus {
  final String label;
  final Color color;

  const SuccessStatus({required this.label, required this.color});
}

/// Muvaffaqiyat ekrani (dizayn 3.4 / 4.3): yashil halo + ✓, sarlavha, matn,
/// buyurtma raqami va xulosa kartasi. Tugmalar [SuccessActions] bilan
/// sahifa pastiga (`bottomNavigationBar`) qo'yiladi; [buttonLabel] berilsa —
/// tugma shu yerning o'zida chiziladi (eski foydalanish).
class SuccessView extends StatelessWidget {
  final String title;
  final String? message;
  final String? buttonLabel;
  final VoidCallback? onPressed;

  /// "Buyurtma #JB-20482" ko'rinishidagi belgi.
  final String? badge;
  final List<SuccessRow> rows;

  /// Badge ustidagi holat belgisi (dizayn 3.7).
  final SuccessStatus? status;

  const SuccessView({
    super.key,
    required this.title,
    this.buttonLabel,
    this.onPressed,
    this.message,
    this.badge,
    this.rows = const [],
    this.status,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 120,
              height: 120,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.success.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: c.success.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: AppSvgIcon(context.appSvgs.check, size: 44, color: c.success),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: context.appTextTheme.headlineMedium,
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(color: c.textSecondary),
            ),
          ],
          if (status != null) ...[
            const SizedBox(height: 16),
            Center(
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
                decoration: BoxDecoration(
                  color: status!.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: status!.color, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      status!.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: status!.color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (badge != null) ...[
            const SizedBox(height: 16),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: c.primary.withValues(alpha: 0.1),
                  borderRadius: context.radius.chip,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppSvgIcon(context.appSvgs.document, size: 16, color: c.primary),
                    const SizedBox(width: 6),
                    Text(badge!, style: context.appTextTheme.labelLarge.copyWith(color: c.primary)),
                  ],
                ),
              ),
            ),
          ],
          if (rows.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: context.radius.card,
                border: Border.all(color: c.border),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < rows.length; i++) ...[
                    if (i > 0) Divider(height: 1, thickness: 1, color: c.border),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: c.primary.withValues(alpha: 0.1),
                              borderRadius: context.radius.iconButton,
                            ),
                            child: AppSvgIcon(rows[i].icon, size: 18, color: c.primary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  rows[i].label,
                                  style: context.appTextTheme.labelSmall.copyWith(
                                    color: c.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  rows[i].value,
                                  style: context.textTheme.titleSmall
                                      ?.copyWith(color: rows[i].valueColor),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (buttonLabel != null) ...[
            const SizedBox(height: 28),
            PrimaryButton(label: buttonLabel!, onPressed: onPressed),
          ],
        ],
      ),
    );
  }
}

/// Muvaffaqiyat sahifasining pastki paneli: asosiy va ixtiyoriy ikkinchi tugma.
class SuccessActions extends StatelessWidget {
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  const SuccessActions({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return BottomActionBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(label: primaryLabel, onPressed: onPrimary),
          if (secondaryLabel != null) ...[
            const SizedBox(height: 10),
            AppButton.outline(
              label: secondaryLabel!,
              expand: true,
              onPressed: onSecondary,
            ),
          ],
        ],
      ),
    );
  }
}
