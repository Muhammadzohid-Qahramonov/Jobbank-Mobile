import '../../../../src.dart';

/// Kirish: telefon raqami (8.1) → SMS kod (8.3). Parol yo'q.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LoginBloc>(),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    context.read<LoginBloc>().add(LoginSubmitted(_phone.text));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return BlocConsumer<LoginBloc, LoginState>(
      listener: (context, state) {
        if (state.status == RequestStatus.failure) {
          AppToast.error(context, state.error ?? s.errorGeneric);
        } else if (state.status == RequestStatus.success && state.user != null) {
          context.read<AuthBloc>().add(AuthUserChanged(state.user!));
          context.pop();
        }
      },
      builder: (context, state) {
        final codeStep = state.step == LoginStep.code;
        return PopScope(
          // Kod bosqichida "orqaga" — raqamni o'zgartirishga qaytadi.
          canPop: !codeStep,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && codeStep) {
              context.read<LoginBloc>().add(const LoginEditRequested());
            }
          },
          child: Scaffold(
            // Liquid Glass: kontent shisha panel ortidan o'tadi.
            extendBodyBehindAppBar: true,
            appBar: JobbankAppBar(title: s.login),
            body: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(24, (codeStep ? 28 : 24) + JobbankAppBar.topInset(context), 24, 16),
              child: codeStep
                  ? OtpCodeView(
                      length: AppConstants.authOtpLength,
                      phone: state.phone ?? '',
                      loading: state.isLoading,
                      message: s.loginCodeHint(PhoneUtils.masked(state.phone ?? '')),
                      buttonLabel: s.login,
                      editLabel: s.changeNumber,
                      onConfirm: (code) =>
                          context.read<LoginBloc>().add(LoginCodeSubmitted(code)),
                      onResend: () =>
                          context.read<LoginBloc>().add(const LoginCodeResent()),
                      onEdit: () =>
                          context.read<LoginBloc>().add(const LoginEditRequested()),
                    )
                  : _buildPhone(context, state),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPhone(BuildContext context, LoginState state) {
    final s = context.s;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthHeader.logo(title: s.welcome),
          const SizedBox(height: 16),
          PhoneField(
            controller: _phone,
            divider: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          AppButton(
            label: s.login,
            loading: state.isLoading,
            onPressed: _submit,
          ),
          const SizedBox(height: 16),
          AuthFooterLink(
            text: s.noAccount,
            action: s.register,
            onTap: () => context.pushReplacement(AppRoutes.register),
          ),
        ],
      ),
    );
  }
}
