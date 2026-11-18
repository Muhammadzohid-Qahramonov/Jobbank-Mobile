import '../../../../src.dart';

/// ⚡ Tezkor buyurtma tabi.
class QuickOrderPage extends StatelessWidget {
  const QuickOrderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<QuickOrderBloc>()..add(const QuickOrderStarted()),
      child: const _QuickOrderView(),
    );
  }
}

class _QuickOrderView extends StatefulWidget {
  const _QuickOrderView();

  @override
  State<_QuickOrderView> createState() => _QuickOrderViewState();
}

class _QuickOrderViewState extends State<_QuickOrderView> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _notes = TextEditingController();
  bool _showErrors = false;

  // API: backend qaytargan ariza raqami bilan almashtiriladi.
  String _requestNumber = _newNumber();

  static String _newNumber() =>
      'JB-${20000 + DateTime.now().millisecondsSinceEpoch % 9000}';

  @override
  void dispose() {
    _phone.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _submit(QuickOrderState state) {
    setState(() => _showErrors = true);
    final formOk = _formKey.currentState?.validate() ?? false;
    final selectsOk = state.category != null &&
        state.subCategory != null &&
        state.districtSlug != null;
    if (!formOk || !selectsOk) return;

    FocusScope.of(context).unfocus();
    context.read<QuickOrderBloc>().add(
          QuickOrderSubmitted(phone: _phone.text, notes: _notes.text.trim()),
        );
  }

  void _reset() {
    _phone.clear();
    _notes.clear();
    setState(() => _showErrors = false);
    context.read<QuickOrderBloc>().add(const QuickOrderReset());
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    // Pastki suzuvchi menyu balandligi (MainShell'da extendBody).
    final navInset = MediaQuery.paddingOf(context).bottom;
    return BlocConsumer<QuickOrderBloc, QuickOrderState>(
      listenWhen: (a, b) =>
          (b.status == RequestStatus.failure && b.error != null) || a.step != b.step,
      listener: (context, state) {
        if (state.status == RequestStatus.failure && state.error != null) {
          AppToast.error(context, state.error ?? s.errorGeneric);
        }
        if (state.step == QuickOrderStep.success) {
          setState(() => _requestNumber = _newNumber());
        }
      },
      builder: (context, state) {
        Widget body;
        Widget? action;
        if (state.categoriesStatus == RequestStatus.loading && state.categories.isEmpty) {
          body = const QuickOrderLoadingSkeleton();
        } else if (state.categoriesStatus == RequestStatus.failure && state.categories.isEmpty) {
          body = ErrorView(
            message: state.error ?? s.errorGeneric,
            onRetry: () => context.read<QuickOrderBloc>().add(const QuickOrderStarted()),
          );
        } else {
          final isCode = state.step == QuickOrderStep.code;
          body = SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(isCode ? 24 : 16, isCode ? 28 : 12, isCode ? 24 : 16, 16),
            child: switch (state.step) {
              QuickOrderStep.form => _buildForm(context, state),
              QuickOrderStep.code => OtpCodeView(
                  phone: state.params?.phone ?? '',
                  loading: state.isLoading,
                  onConfirm: (code) =>
                      context.read<QuickOrderBloc>().add(QuickOrderCodeSubmitted(code)),
                  onResend: () =>
                      context.read<QuickOrderBloc>().add(const QuickOrderCodeResent()),
                  onEdit: () =>
                      context.read<QuickOrderBloc>().add(const QuickOrderEditRequested()),
                ),
              QuickOrderStep.success => _buildSuccess(context, state),
            },
          );
          action = switch (state.step) {
            QuickOrderStep.form => PrimaryButton(
                label: s.confirmOrder,
                loading: state.isLoading,
                onPressed: () => _submit(state),
              ),
            QuickOrderStep.code => null,
            QuickOrderStep.success => PrimaryButton(
                label: s.backToHome,
                onPressed: () {
                  _reset();
                  context.go(AppRoutes.home);
                },
              ),
          };
        }

        return Scaffold(
          appBar: JobbankAppBar(
            title: s.quickTitle,
            onBack: state.step == QuickOrderStep.code
                ? () => context.read<QuickOrderBloc>().add(const QuickOrderEditRequested())
                : null,
          ),
          body: Column(
            children: [
              Expanded(child: body),
              if (action != null)
                // Tugma suzuvchi pastki menyu ustida qotib turadi.
                Container(
                  color: context.color.surface,
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + navInset),
                  child: action,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSuccess(BuildContext context, QuickOrderState state) {
    final s = context.s;
    final lang = context.lang;
    final category = state.category;
    final sub = state.subCategory;
    String? district;
    for (final d in Districts.all) {
      if (d.slug == state.districtSlug) district = d.nameOf(lang);
    }
    final phone = state.params?.phone ?? '';
    return SuccessView(
      title: s.quickSuccessTitle,
      message: s.quickSuccessHint,
      badge: s.requestNumber(_requestNumber),
      rows: [
        if (category != null)
          SuccessRow(
            icon: context.appSvgs.category,
            label: s.serviceType,
            value: [category.titleOf(lang), if (sub != null) sub.titleOf(lang)].join(' · '),
          ),
        if (district != null)
          SuccessRow(icon: context.appSvgs.location, label: s.district, value: district),
        if (phone.isNotEmpty)
          SuccessRow(
            icon: context.appSvgs.calling,
            label: s.phoneLabel,
            value: PhoneUtils.pretty(phone),
          ),
        if (sub?.price != null)
          SuccessRow(
            icon: context.appSvgs.graph,
            label: s.standardPriceShort,
            value: formatApproxSum(sub!.price!, currency: s.sum),
          ),
      ],
    );
  }

  Widget _buildForm(BuildContext context, QuickOrderState state) {
    final s = context.s;
    final lang = context.lang;
    final bloc = context.read<QuickOrderBloc>();
    final sub = state.subCategory;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.color.warning.withValues(alpha: 0.1),
              borderRadius: context.radius.card,
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: context.color.warning.withValues(alpha: 0.18),
                    borderRadius: context.radius.iconButton,
                  ),
                  child: AppSvgIcon(context.appSvgs.lightning,
                      color: context.color.warning, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    s.quickSubtitle,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.color.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SelectField<int>(
            leading: state.category == null
                ? null
                : Image.asset(CategoryVisuals.pngOf(context, state.category),
                    width: 26, height: 26),
            label: s.serviceType,
            hint: s.selectServiceType,
            requiredMark: true,
            value: state.category?.id,
            errorText:
                _showErrors && state.category == null ? s.requiredField : null,
            options: [
              for (final c in state.categories)
                SelectOption(value: c.id, label: c.titleOf(lang)),
            ],
            onChanged: (id) {
              final category = state.categories.firstWhere((c) => c.id == id);
              bloc.add(QuickOrderCategorySelected(category));
            },
          ),
          const SizedBox(height: 14),
          SelectField<int>(
            label: s.subCategory,
            hint: state.category == null
                ? s.selectCategoryFirst
                : s.selectSubCategory,
            requiredMark: true,
            enabled: state.category != null,
            value: sub?.id,
            errorText: _showErrors && state.category != null && sub == null
                ? s.requiredField
                : null,
            options: [
              for (final c in state.subCategories)
                SelectOption(
                  value: c.id,
                  label: c.titleOf(lang),
                  subtitle: c.price == null
                      ? null
                      : formatApproxSum(c.price!, currency: s.sum),
                ),
            ],
            onChanged: (id) {
              final subCategory =
                  state.subCategories.firstWhere((c) => c.id == id);
              bloc.add(QuickOrderSubCategorySelected(subCategory));
            },
          ),
          if (sub != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: context.color.primary.withValues(alpha: 0.06),
                borderRadius: context.radius.textField,
                border: Border.all(color: context.color.primary.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.standardPrice,
                          style: context.appTextTheme.labelSmall.copyWith(
                            color: context.color.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          sub.price == null ? '—' : formatApproxSum(sub.price!, currency: s.sum),
                          style: context.appTextTheme.price,
                        ),
                      ],
                    ),
                  ),
                  AppSvgIcon(context.appSvgs.infoBold, size: 20, color: context.color.primary),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          SelectField<String>(
            label: s.district,
            hint: s.selectDistrict,
            requiredMark: true,
            value: state.districtSlug,
            errorText:
                _showErrors && state.districtSlug == null ? s.requiredField : null,
            options: [
              for (final d in Districts.all)
                SelectOption(value: d.slug, label: d.nameOf(lang)),
            ],
            onChanged: (slug) => bloc.add(QuickOrderDistrictSelected(slug)),
          ),
          const SizedBox(height: 14),
          PhoneField(controller: _phone, divider: true),
          const SizedBox(height: 14),
          AppTextField(
            controller: _notes,
            label: s.comment,
            hint: s.bookingCommentHint,
            maxLines: 3,
            textInputAction: TextInputAction.newline,
            keyboardType: TextInputType.multiline,
          ),
        ],
      ),
    );
  }
}
