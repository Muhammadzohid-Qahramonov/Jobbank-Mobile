import 'dart:async';

import 'package:flutter/services.dart';

import '../../../../src.dart';

/// SMS kodni kiritish bosqichi (dizayn 8.3 / 8.4; buyurtma, tezkor buyurtma,
/// kirish va ro'yxatdan o'tish uchun umumiy).
class OtpCodeView extends StatefulWidget {
  final String phone;
  final bool loading;
  final ValueChanged<String> onConfirm;
  final VoidCallback? onResend;
  final VoidCallback? onEdit;

  /// Ikonka ostidagi qo'shimcha blok (masalan, 8.4 dagi bosqichlar).
  final Widget? header;

  /// Sarlavha ostidagi izoh. `null` — "… raqamiga SMS kod yuborildi".
  final String? message;

  /// Tugma matni. `null` — "Tasdiqlash".
  final String? buttonLabel;

  /// Pastki havola matni. `null` — "Ma'lumotlarni o'zgartirish".
  final String? editLabel;

  /// Kod uzunligi. Buyurtma / tezkor ariza — [AppConstants.otpLength] (6),
  /// kirish / ro'yxatdan o'tish (mobil API) — [AppConstants.authOtpLength] (4).
  final int length;

  const OtpCodeView({
    super.key,
    required this.phone,
    required this.onConfirm,
    this.loading = false,
    this.onResend,
    this.onEdit,
    this.header,
    this.message,
    this.buttonLabel,
    this.editLabel,
    this.length = AppConstants.otpLength,
  });

  @override
  State<OtpCodeView> createState() => _OtpCodeViewState();
}

class _OtpCodeViewState extends State<OtpCodeView> {
  static const int _cooldownSeconds = 60;

  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _secondsLeft = _cooldownSeconds;

  @override
  void initState() {
    super.initState();
    _runTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// setState ichida chaqirmasdan ham ishlaydi (initState uchun).
  void _runTimer() {
    _timer?.cancel();
    _secondsLeft = _cooldownSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_secondsLeft <= 1) {
          _secondsLeft = 0;
          timer.cancel();
        } else {
          _secondsLeft--;
        }
      });
    });
  }

  void _submit() {
    final code = _controller.text.trim();
    if (code.length < widget.length) return;
    FocusScope.of(context).unfocus();
    widget.onConfirm(code);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final gap = widget.header == null ? 16.0 : 11.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 80,
            height: 80,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: AppSvgIcon(context.appSvgs.message, size: 36, color: c.primary),
          ),
        ),
        if (widget.header != null) ...[
          SizedBox(height: gap),
          Center(child: widget.header),
        ],
        SizedBox(height: gap),
        Text(
          s.enterSmsCode,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            height: 23 / 18,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
        ),
        SizedBox(height: gap),
        Text(
          widget.message ?? s.codeSentTo(PhoneUtils.masked(widget.phone)),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, height: 20 / 14, color: c.textSecondary),
        ),
        SizedBox(height: gap),
        FieldLabel(label: s.enterCode, requiredMark: true),
        const SizedBox(height: 8),
        _CodeBox(length: widget.length, controller: _controller, focusNode: _focus, onChanged: (value) {
          setState(() {});
          if (value.length == widget.length) _submit();
        }, onSubmitted: _submit),
        SizedBox(height: gap),
        AppButton(
          label: widget.buttonLabel ?? s.confirm,
          loading: widget.loading,
          onPressed: _submit,
        ),
        SizedBox(height: gap),
        if (widget.onResend != null)
          Center(
            child: GestureDetector(
              onTap: _secondsLeft == 0 && !widget.loading
                  ? () {
                      widget.onResend!();
                      setState(_runTimer);
                    }
                  : null,
              child: Text(
                _secondsLeft == 0
                    ? s.resendCode
                    : '${s.resendCode} (${_secondsLeft ~/ 60}:${(_secondsLeft % 60).toString().padLeft(2, '0')})',
                style: TextStyle(
                  fontSize: 14,
                  height: 18 / 14,
                  fontWeight: FontWeight.w600,
                  color: _secondsLeft == 0 ? c.primary : c.hint,
                ),
              ),
            ),
          ),
        if (widget.onEdit != null) ...[
          SizedBox(height: gap),
          Center(
            child: GestureDetector(
              onTap: widget.loading ? null : widget.onEdit,
              child: Text(
                widget.editLabel ?? s.changeData,
                style: TextStyle(
                  fontSize: 14,
                  height: 18 / 14,
                  fontWeight: FontWeight.w600,
                  color: c.primary,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// "4 8 2 7 – –" ko'rinishidagi kod maydoni (dizayn 8.3): ustida ko'rinmas
/// [TextField] — tizim klaviaturasi va SMS avto-to'ldirish ishlaydi.
class _CodeBox extends StatelessWidget {
  final int length;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  const _CodeBox({
    required this.length,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final digits = controller.text;
    final chars = [
      for (var i = 0; i < length; i++)
        i < digits.length ? digits[i] : '–',
    ];
    return GestureDetector(
      onTap: focusNode.requestFocus,
      child: ListenableBuilder(
        listenable: focusNode,
        builder: (context, _) => Container(
          height: 60,
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: focusNode.hasFocus ? c.primary : c.border,
              width: focusNode.hasFocus ? 1.5 : 1,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                chars.join(' '),
                style: TextStyle(
                  fontSize: 20,
                  height: 26 / 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 6,
                  color: c.textPrimary,
                ),
              ),
              Positioned.fill(
                child: Opacity(
                  opacity: 0,
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    autofocus: true,
                    showCursor: false,
                    enableInteractiveSelection: false,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    maxLength: length,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      counterText: '',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                    ),
                    onChanged: onChanged,
                    onSubmitted: (_) => onSubmitted(),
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
