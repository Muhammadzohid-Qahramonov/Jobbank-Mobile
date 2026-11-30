import 'package:flutter/services.dart';

import '../../../../src.dart';

/// Ustida yorlig'i (label) bo'lgan matn maydoni.
class AppTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String label;
  final String? hint;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int maxLines;
  final bool obscureText;
  final bool readOnly;
  final bool requiredMark;
  final Widget? prefix;
  final Widget? suffix;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;

  const AppTextField({
    super.key,
    this.controller,
    required this.label,
    this.hint,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.obscureText = false,
    this.readOnly = false,
    this.requiredMark = false,
    this.prefix,
    this.suffix,
    this.inputFormatters,
    this.validator,
    this.onSubmitted,
    this.onChanged,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label: label, requiredMark: requiredMark),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          maxLines: maxLines,
          obscureText: obscureText,
          readOnly: readOnly,
          inputFormatters: inputFormatters,
          validator: validator,
          onFieldSubmitted: onSubmitted,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: prefix,
            suffixIcon: suffix,
          ),
        ),
      ],
    );
  }
}

class FieldLabel extends StatelessWidget {
  final String label;
  final bool requiredMark;

  const FieldLabel({super.key, required this.label, this.requiredMark = false});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: label,
        children: [
          if (requiredMark)
            TextSpan(
              text: ' *',
              style: TextStyle(color: context.color.danger),
            ),
        ],
      ),
      style: context.textTheme.titleSmall,
    );
  }
}
