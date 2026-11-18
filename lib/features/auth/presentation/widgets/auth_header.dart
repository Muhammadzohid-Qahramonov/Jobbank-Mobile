import '../../../../src.dart';

/// Kirish sahifasi sarlavhasi (dizayn 8.1).
///
/// [AuthHeader.logo] — gradient logo + "Jobbank"; oddiy konstruktor — halo
/// doira ichida ikonka.
class AuthHeader extends StatelessWidget {
  final String? icon;
  final String title;
  final String? subtitle;
  final bool _logo;

  const AuthHeader({
    super.key,
    required String this.icon,
    required this.title,
    this.subtitle,
  }) : _logo = false;

  const AuthHeader.logo({
    super.key,
    required this.title,
    this.subtitle,
  })  : icon = null,
        _logo = true;

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Column(
      children: [
        if (_logo) ...[
          SvgPicture.asset(context.appPngs.logoMark, width: 64, height: 64),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              text: 'Job',
              children: [
                TextSpan(text: 'bank', style: TextStyle(color: c.primary)),
              ],
            ),
            style: TextStyle(
              fontSize: 18,
              height: 23 / 18,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
        ] else
          Container(
            width: 96,
            height: 96,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Container(
              width: 68,
              height: 68,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.primary.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: AppSvgIcon(icon!, size: 32, color: c.primary),
            ),
          ),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            height: 26 / 20,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 16),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, height: 20 / 14, color: c.textSecondary),
          ),
        ],
      ],
    );
  }
}

/// "Parol kerak emas — …" izohi (dizayn 8.1, `NoPasswordNote`).
class AuthNote extends StatelessWidget {
  final String icon;
  final String text;

  const AuthNote({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: c.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          AppSvgIcon(icon, size: 18, color: c.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                height: 15 / 12,
                fontWeight: FontWeight.w500,
                color: c.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Akkauntingiz yo'qmi? Ro'yxatdan o'tish" ko'rinishidagi pastki havola.
class AuthFooterLink extends StatelessWidget {
  final String text;
  final String action;
  final VoidCallback onTap;

  const AuthFooterLink({
    super.key,
    required this.text,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            text,
            style: TextStyle(fontSize: 14, height: 20 / 14, color: c.textSecondary),
          ),
        ),
        const SizedBox(width: 4),
        AuthTextLink(label: action, onTap: onTap),
      ],
    );
  }
}

/// Ko'k, qalin matnli havola (14/600).
class AuthTextLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final double fontSize;

  const AuthTextLink({
    super.key,
    required this.label,
    required this.onTap,
    this.fontSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            height: 18 / 14,
            fontWeight: FontWeight.w600,
            color: context.color.primary,
          ),
        ),
      ),
    );
  }
}

/// Ixcham bosqichlar: ✓ Ma'lumotlar —— 2 SMS kod (dizayn 8.4).
class AuthStepper extends StatelessWidget {
  /// 0 dan boshlanadi.
  final int current;
  final List<String> labels;

  const AuthStepper({super.key, required this.current, required this.labels});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final children = <Widget>[];
    for (var i = 0; i < labels.length; i++) {
      if (i > 0) {
        children.addAll([
          const SizedBox(width: 6),
          Container(width: 28, height: 2, color: c.border),
          const SizedBox(width: 6),
        ]);
      }
      final done = i < current;
      final active = i == current;
      children.addAll([
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: done ? c.success : (active ? c.primary : c.surfaceSecondary),
            shape: BoxShape.circle,
          ),
          child: done
              ? AppSvgIcon(context.appSvgs.check, size: 12, color: Colors.white)
              : Text(
                  '${i + 1}',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    color: active ? Colors.white : c.textSecondary,
                  ),
                ),
        ),
        const SizedBox(width: 6),
        Text(
          labels[i],
          style: TextStyle(
            fontSize: 12,
            height: 15 / 12,
            fontWeight: FontWeight.w600,
            color: active ? c.primary : c.textSecondary,
          ),
        ),
      ]);
    }
    return Row(mainAxisSize: MainAxisSize.min, children: children);
  }
}

/// 22×22 yumaloq kvadrat checkbox (dizayn 8.2).
class AuthCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool error;

  const AuthCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.error = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: value ? c.primary : c.surface,
          borderRadius: BorderRadius.circular(6),
          border: value
              ? null
              : Border.all(color: error ? c.danger : c.border, width: 1.5),
        ),
        child: value
            ? AppSvgIcon(context.appSvgs.check, size: 12, color: Colors.white)
            : null,
      ),
    );
  }
}
