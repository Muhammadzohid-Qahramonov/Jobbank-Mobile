import '../../../../src.dart';

/// Ro'yxatdan o'tish: ism + telefon (8.2) → SMS kod (8.4). Parol yo'q.
class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RegisterBloc>(),
      child: const _RegisterView(),
    );
  }
}

class _RegisterView extends StatefulWidget {
  const _RegisterView();

  @override
  State<_RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<_RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  bool _acceptTerms = false;
  bool _showTermsError = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _submit() {
    final formOk = _formKey.currentState?.validate() ?? false;
    setState(() => _showTermsError = !_acceptTerms);
    if (!formOk || !_acceptTerms) return;

    FocusScope.of(context).unfocus();
    context.read<RegisterBloc>().add(
          RegisterSubmitted(
            RegisterParams(
              fullName: _name.text.trim(),
              phone: PhoneUtils.toPlus998(_phone.text),
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return BlocConsumer<RegisterBloc, RegisterState>(
      listener: (context, state) {
        if (state.status == RequestStatus.failure) {
          AppToast.error(context, state.error ?? s.errorGeneric);
        } else if (state.status == RequestStatus.success) {
          // Kod tasdiqlangach foydalanuvchi tizimga kirgan bo'ladi.
          context.read<AuthBloc>().add(const AuthCheckRequested());
          AppToast.success(context, s.registerSuccess);
          context.pop();
        }
      },
      builder: (context, state) {
        final codeStep = state.step == RegisterStep.code;
        final params = state.params;
        return PopScope(
          canPop: !codeStep,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && codeStep) {
              context.read<RegisterBloc>().add(const RegisterEditRequested());
            }
          },
          child: Scaffold(
            appBar: JobbankAppBar(title: s.register),
            body: SingleChildScrollView(
              padding: codeStep
                  ? const EdgeInsets.fromLTRB(24, 14, 24, 16)
                  : const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: codeStep
                  ? OtpCodeView(
                      length: AppConstants.authOtpLength,
                      phone: params?.phone ?? '',
                      loading: state.isLoading,
                      header: AuthStepper(
                        current: 1,
                        labels: [s.stepDetails, s.stepSmsCode],
                      ),
                      message: s.registerCodeHint(
                        params?.firstName ?? '',
                        PhoneUtils.masked(params?.phone ?? ''),
                      ),
                      buttonLabel: s.confirmAndRegister,
                      editLabel: s.changeNumber,
                      onConfirm: (code) => context
                          .read<RegisterBloc>()
                          .add(RegisterCodeSubmitted(code)),
                      onResend: () => context
                          .read<RegisterBloc>()
                          .add(const RegisterCodeResent()),
                      onEdit: () => context
                          .read<RegisterBloc>()
                          .add(const RegisterEditRequested()),
                    )
                  : _buildForm(context, state),
            ),
          ),
        );
      },
    );
  }

  Widget _buildForm(BuildContext context, RegisterState state) {
    final s = context.s;
    final c = context.color;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.createAccount,
            style: TextStyle(
              fontSize: 22,
              height: 27 / 22,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            s.registerSubtitle,
            style: TextStyle(fontSize: 13, height: 18 / 13, color: c.textSecondary),
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _name,
            label: s.fullName,
            hint: s.yourNameHint,
            requiredMark: true,
            textInputAction: TextInputAction.next,
            prefix: AppSvgIcon(context.appSvgs.profile, color: c.textSecondary),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? s.requiredField : null,
          ),
          const SizedBox(height: 14),
          PhoneField(
            controller: _phone,
            divider: true,
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AuthCheckbox(
                value: _acceptTerms,
                error: _showTermsError,
                onChanged: (v) => setState(() {
                  _acceptTerms = v;
                  if (_acceptTerms) _showTermsError = false;
                }),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => setState(() {
                        _acceptTerms = !_acceptTerms;
                        if (_acceptTerms) _showTermsError = false;
                      }),
                      child: Text(
                        s.acceptTerms,
                        style: TextStyle(
                          fontSize: 12,
                          height: 16 / 12,
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () => sl<UrlLauncherService>()
                          .launchInBrowser(AppConstants.termsUrl),
                      child: Text(
                        s.readTerms,
                        style: TextStyle(
                          fontSize: 12,
                          height: 16 / 12,
                          fontWeight: FontWeight.w600,
                          color: c.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_showTermsError)
            Padding(
              padding: const EdgeInsets.only(left: 32, top: 6),
              child: Text(
                s.mustAcceptTerms,
                style: TextStyle(color: c.danger, fontSize: 12),
              ),
            ),
          const SizedBox(height: 14),
          AppButton(
            label: s.register,
            loading: state.isLoading,
            onPressed: _submit,
          ),
          const SizedBox(height: 14),
          AuthFooterLink(
            text: s.haveAccount,
            action: s.login,
            onTap: () => context.pushReplacement(AppRoutes.login),
          ),
        ],
      ),
    );
  }
}
