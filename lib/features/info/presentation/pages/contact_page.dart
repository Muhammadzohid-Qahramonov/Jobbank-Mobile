import 'package:flutter/services.dart';

import '../../../../src.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ContactBloc>(),
      child: const _ContactView(),
    );
  }
}

class _ContactView extends StatefulWidget {
  const _ContactView();

  @override
  State<_ContactView> createState() => _ContactViewState();
}

class _ContactViewState extends State<_ContactView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _message = TextEditingController();
  final _phoneMask = MaskTextInputFormatter(
    mask: '## ### ## ##',
    filter: {'#': RegExp(r'[0-9]')},
  );

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _message.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final phone = PhoneUtils.isValid(_phone.text)
        ? PhoneUtils.toPlus998(_phone.text)
        : '';
    context.read<ContactBloc>().add(
          ContactSubmitted(
            ContactMessageParams(
              name: _name.text.trim(),
              phone: phone,
              message: _message.text.trim(),
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final urls = sl<UrlLauncherService>();

    return Scaffold(
      // Liquid Glass: kontent shisha panel ortidan o'tadi.
      extendBodyBehindAppBar: true,
      appBar: JobbankAppBar(title: s.contact),
      body: BlocConsumer<ContactBloc, ContactState>(
        listener: (context, state) {
          if (state.status == RequestStatus.failure) {
            AppToast.error(context, state.error ?? s.errorGeneric);
          } else if (state.status == RequestStatus.success) {
            AppToast.success(context, s.messageSent);
            _name.clear();
            _phone.clear();
            _message.clear();
          }
        },
        builder: (context, state) {
          return ListView(
            padding: EdgeInsets.fromLTRB(16, 16 + JobbankAppBar.topInset(context), 16, 16),
            children: [
              Text(
                s.contactSubtitle,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.color.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              _ContactsCard(urls: urls),
              const SizedBox(height: 14),
              Text(s.sendMessageTitle, style: context.textTheme.titleMedium),
              const SizedBox(height: 14),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      controller: _name,
                      label: s.fullName,
                      hint: s.yourNameHint,
                      requiredMark: true,
                      textInputAction: TextInputAction.next,
                      prefix: AppSvgIcon(context.appSvgs.profile, color: context.color.hint),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? s.requiredField : null,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _phone,
                      requiredMark: true,
                      label: s.phoneNumber,
                      hint: '90 123 45 67',
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      inputFormatters: <TextInputFormatter>[_phoneMask],
                      prefix: const Padding(
                        padding: EdgeInsets.only(left: 14, right: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [Text('+998')],
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return s.requiredField;
                        return PhoneUtils.isValid(v) ? null : s.invalidPhone;
                      },
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _message,
                      label: s.message,
                      hint: s.contactMessageHint,
                      requiredMark: true,
                      maxLines: 4,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? s.requiredField : null,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: BlocBuilder<ContactBloc, ContactState>(
        builder: (context, state) => BottomActionBar(
          child: PrimaryButton(
            label: s.send,
            icon: context.appSvgs.sendBold,
            loading: state.isLoading,
            onPressed: _submit,
          ),
        ),
      ),
    );
  }
}

/// Kontaktlar kartasi: telefon, email, manzil, veb-sayt (rangli ikonkalar bilan).
class _ContactsCard extends StatelessWidget {
  final UrlLauncherService urls;

  const _ContactsCard({required this.urls});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    // Kontaktlar `GET /public/app-config` dan (berilmaganlari — standart).
    final telegram = AppConfig.telegram;
    final telegramUrl = AppConfig.telegramUrl;
    final rows = <(String, Color, String, String, VoidCallback?)>[
      (context.appSvgs.calling, c.success, s.phone247, AppConfig.supportPhoneLabel,
          () => urls.makePhoneCall(AppConfig.supportPhone)),
      (context.appSvgs.envelope, c.primary, s.emailLabel, AppConfig.email,
          () => urls.sendEmail(AppConfig.email)),
      if (telegram != null && telegramUrl != null)
        (context.appSvgs.sendBold, c.info, 'Telegram', telegram,
            () => urls.launchInBrowser(telegramUrl)),
      (context.appSvgs.location, c.danger, s.address, s.officeAddress, null),
      (context.appSvgs.globe, c.info, s.website, 'jobbank.uz',
          () => urls.launchInBrowser(AppConstants.websiteUrl)),
    ];
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: context.radius.card,
        border: Border.all(color: c.border),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Divider(height: 1, thickness: 1, color: c.border),
                ),
              InkWell(
                onTap: rows[i].$5,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: rows[i].$2.withValues(alpha: 0.12),
                          borderRadius: context.radius.iconButton,
                        ),
                        child: AppSvgIcon(rows[i].$1, size: 20, color: rows[i].$2),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              rows[i].$3,
                              style: context.appTextTheme.labelSmall.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(rows[i].$4, style: context.textTheme.titleSmall),
                          ],
                        ),
                      ),
                      AppSvgIcon(context.appSvgs.arrowRight, size: 18, color: c.hint),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
