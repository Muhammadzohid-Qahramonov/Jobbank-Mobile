import 'dart:ui' show ImageFilter;

import '../../../../src.dart';

/// "Ha / Yo'q" tasdiqlashlar uchun iOS uslubidagi pastdan chiqadigan oyna
/// (Figma 6.10 · 6.11 · 6.12 · 7.4): chiqish, hisobni o'chirish,
/// manzilni o'chirish, sevimlilarni tozalash va h.k.
///
/// ```dart
/// final ok = await AppConfirmSheet.show(
///   context,
///   title: s.logoutConfirm,
///   message: s.logoutMessage,
///   confirmLabel: s.logout,
/// );
/// ```
abstract final class AppConfirmSheet {
  static Future<bool> show(
    BuildContext context, {
    String? title,
    String? message,
    required String confirmLabel,
    String? cancelLabel,
    bool destructive = true,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      elevation: 0,
      barrierColor: AppColors.c0A0F1F.withValues(alpha: 0.40),
      builder: (sheetContext) => _ConfirmSheet(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel ?? context.s.cancel,
        destructive: destructive,
      ),
    );
    return result ?? false;
  }
}

class _ConfirmSheet extends StatelessWidget {
  const _ConfirmSheet({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.destructive,
  });

  final String? title;
  final String? message;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final bottom = MediaQuery.paddingOf(context).bottom;
    const font = AppTextStyles.fontFamily;
    final hasHeader = title != null || message != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(8, 0, 8, bottom > 0 ? bottom : 34),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: ColoredBox(
                color: c.surface.withValues(alpha: 0.96),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (hasHeader) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (title != null)
                              Text(
                                title!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: font,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: c.textSecondary,
                                ),
                              ),
                            if (title != null && message != null) const SizedBox(height: 4),
                            if (message != null)
                              Text(
                                message!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: font,
                                  fontSize: 13,
                                  height: 18 / 13,
                                  fontWeight: FontWeight.w400,
                                  color: c.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Container(height: 1, color: c.border),
                    ],
                    _SheetAction(
                      label: confirmLabel,
                      color: destructive ? c.danger : c.primary,
                      weight: FontWeight.w500,
                      onTap: () => Navigator.of(context).pop(true),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: ColoredBox(
              color: c.surface,
              child: _SheetAction(
                label: cancelLabel,
                color: c.primary,
                weight: FontWeight.w700,
                onTap: () => Navigator.of(context).pop(false),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetAction extends StatelessWidget {
  const _SheetAction({
    required this.label,
    required this.color,
    required this.weight,
    required this.onTap,
  });

  final String label;
  final Color color;
  final FontWeight weight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 17,
                fontWeight: weight,
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
