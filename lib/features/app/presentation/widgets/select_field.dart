import '../../../../src.dart';

class SelectOption<T> {
  final T value;
  final String label;
  final String? subtitle;

  const SelectOption({required this.value, required this.label, this.subtitle});
}

/// Bosilganda pastdan ro'yxat ochadigan tanlash maydoni.
/// (DropdownButtonFormField'ning Flutter versiyalaridagi o'zgarishlariga
/// bog'liq bo'lmaslik va chiroyliroq ko'rinish uchun.)
class SelectField<T> extends StatelessWidget {
  final String label;
  final String hint;
  final T? value;
  final List<SelectOption<T>> options;
  final ValueChanged<T> onChanged;
  final bool enabled;
  final bool requiredMark;
  final String? errorText;

  /// Maydon boshidagi ikonka (masalan kategoriyaning 3D rasmi).
  final Widget? leading;

  const SelectField({
    super.key,
    required this.label,
    required this.hint,
    required this.options,
    required this.onChanged,
    this.value,
    this.enabled = true,
    this.requiredMark = false,
    this.errorText,
    this.leading,
  });

  String? get _selectedLabel {
    for (final option in options) {
      if (option.value == value) return option.label;
    }
    return null;
  }

  Future<void> _open(BuildContext context) async {
    final selected = await showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: sheetContext.h * 0.7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(label, style: sheetContext.textTheme.titleMedium),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final option = options[index];
                    final isSelected = option.value == value;
                    return ListTile(
                      title: Text(option.label),
                      subtitle:
                          option.subtitle == null ? null : Text(option.subtitle!),
                      trailing: isSelected
                          ? AppSvgIcon(context.appSvgs.tickSquareBold, color: context.color.primary)
                          : null,
                      onTap: () => Navigator.of(sheetContext).pop(option.value),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (selected != null) onChanged(selected);
  }

  @override
  Widget build(BuildContext context) {
    final selectedLabel = _selectedLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label: label, requiredMark: requiredMark),
        const SizedBox(height: 8),
        InkWell(
          onTap: enabled ? () => _open(context) : null,
          borderRadius: BorderRadius.circular(12),
          child: InputDecorator(
            isEmpty: selectedLabel == null,
            decoration: InputDecoration(
              hintText: hint,
              errorText: errorText,
              enabled: enabled,
              prefixIcon: leading == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(left: 14, right: 10),
                      child: leading,
                    ),
              suffixIcon: AppSvgIcon(
                context.appSvgs.chevronDown,
                size: 20,
                color: context.color.hint,
              ),
            ),
            child: selectedLabel == null
                ? null
                : Text(
                    selectedLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyLarge,
                  ),
          ),
        ),
      ],
    );
  }
}
