import '../../../../src.dart';

/// ⚡ Tezkor buyurtma — alohida sahifa (pastki menyusiz). ← bosilganda
/// foydalanuvchi qaysi sahifadan kelgan bo'lsa, o'shanga qaytadi.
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
  final _phoneFocus = FocusNode();

  /// Telefon qulfi va xatolar.
  final _form = QuickOrderFormCubit();

  /// Kirgan foydalanuvchining raqami avtomatik qo'yiladi va "Tahrirlash"
  /// bosilguncha qulflangan turadi.
  bool get _phoneLocked => _form.state.phoneLocked;
  bool get _showErrors => _form.state.showErrors;

  @override
  void initState() {
    super.initState();
    _fillPhone();
  }

  void _fillPhone() {
    final user = context.read<AuthBloc>().state.user;
    final local = PhoneUtils.local9(user?.phone ?? '');
    if (local.length != 9) {
      _form.phoneLocked(false);
      return;
    }
    _phone.text = '${local.substring(0, 2)} ${local.substring(2, 5)} '
        '${local.substring(5, 7)} ${local.substring(7)}';
    _form.phoneLocked(true);
  }

  void _unlockPhone() {
    _form.phoneLocked(false);
    _phoneFocus.requestFocus();
    _phone.selection = TextSelection.collapsed(offset: _phone.text.length);
  }

  /// Orqaga — kelgan sahifaga (bo'lmasa bosh sahifaga).
  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }
  final _notes = TextEditingController();

  @override
  void dispose() {
    _form.close();
    _phone.dispose();
    _phoneFocus.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _submit(QuickOrderState state) {
    _form.showErrors(true);
    final formOk = _formKey.currentState?.validate() ?? false;
    if (!formOk || !state.selectsOk) return;

    FocusScope.of(context).unfocus();
    context.read<QuickOrderBloc>().add(
          QuickOrderSubmitted(phone: _phone.text, notes: _notes.text.trim()),
        );
  }

  void _reset() {
    _phone.clear();
    _notes.clear();
    _form.showErrors(false);
    _fillPhone();
    context.read<QuickOrderBloc>().add(const QuickOrderReset());
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<QuickOrderFormCubit, QuickOrderFormState>(
        bloc: _form,
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    final s = context.s;
    // Pastki xavfsiz hudud (alohida sahifa — pastki menyu yo'q).
    final navInset = MediaQuery.paddingOf(context).bottom;
    return BlocConsumer<QuickOrderBloc, QuickOrderState>(
      listenWhen: (a, b) =>
          (b.status == RequestStatus.failure && b.error != null) || a.step != b.step,
      listener: (context, state) {
        if (state.status == RequestStatus.failure && state.error != null) {
          AppToast.error(context, state.error ?? s.errorGeneric);
        }
        if (state.step == QuickOrderStep.success) {
          // Kirgan foydalanuvchida ariza "Buyurtmalarim" da ham chiqadi.
          if (context.read<AuthBloc>().state.isAuthenticated) {
            context.read<MyOrdersBloc>().add(const MyOrdersRefreshed());
          }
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
          body = SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: switch (state.step) {
              QuickOrderStep.form => _buildForm(context, state),
              QuickOrderStep.success => _buildSuccess(context, state),
            },
          );
          action = switch (state.step) {
            QuickOrderStep.form => PrimaryButton(
                label: s.confirmOrder,
                loading: state.isLoading,
                onPressed: () => _submit(state),
              ),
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
            onBack: _back,
          ),
          body: Column(
            children: [
              Expanded(child: body),
              if (action != null)
                // Tugma ekran pastida qotib turadi.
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
    final place = [
      if (state.region case final region?) region.nameOf(lang),
      if (state.district case final district?) district.nameOf(lang),
    ].join(', ');
    final phone = state.params?.phone ?? '';
    final result = state.result;
    final orderId = result?.orderId;
    // Takroriy ariza: yangisi yaratilmadi — avvalgisi ko'rsatiladi.
    final duplicate = result?.duplicate ?? false;
    final hint = duplicate ? s.quickDuplicateHint : s.quickSuccessHint;
    // Mehmonga token qaytmaydi — ariza shu raqam bilan kirgach ko'rinadi.
    final guest = !context.read<AuthBloc>().state.isAuthenticated;
    return SuccessView(
      title: duplicate ? s.quickDuplicateTitle : s.quickSuccessTitle,
      message: guest ? '$hint\n\n${s.quickGuestHint}' : hint,
      badge: orderId == null ? null : s.requestNumber(MyOrderApiMapper.numberOf(orderId)),
      rows: [
        if (category != null)
          SuccessRow(
            icon: context.appSvgs.category,
            label: s.serviceType,
            value: [category.titleOf(lang), if (sub != null) sub.titleOf(lang)].join(' · '),
          ),
        if (place.isNotEmpty)
          SuccessRow(icon: context.appSvgs.location, label: s.address, value: place),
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
          // Viloyat / shahar (standart — Toshkent shahri).
          SelectField<int>(
            label: s.quickRegion,
            hint: switch (state.regionsStatus) {
              RequestStatus.loading || RequestStatus.initial => s.loading,
              RequestStatus.failure => s.quickPlacesFailed,
              RequestStatus.success => s.quickSelectRegion,
            },
            requiredMark: true,
            enabled: state.regions.isNotEmpty,
            value: state.region?.id,
            errorText: _showErrors && state.region == null ? s.requiredField : null,
            options: [
              for (final r in state.regions) SelectOption(value: r.id, label: r.nameOf(lang)),
            ],
            onChanged: (id) =>
                bloc.add(QuickOrderRegionSelected(state.regions.firstWhere((r) => r.id == id))),
          ),
          if (state.regionsStatus == RequestStatus.failure)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => bloc.add(const QuickOrderStarted()),
                child: Text(s.retry),
              ),
            ),
          // Tuman — viloyatda tumanlar bo'lsa (majburiy).
          if (state.region != null &&
              (state.districtsStatus != RequestStatus.success || state.districts.isNotEmpty)) ...[
            const SizedBox(height: 14),
            SelectField<int>(
              label: s.district,
              hint: switch (state.districtsStatus) {
                RequestStatus.loading || RequestStatus.initial => s.loading,
                RequestStatus.failure => s.quickPlacesFailed,
                RequestStatus.success => s.selectDistrict,
              },
              requiredMark: true,
              enabled: state.districts.isNotEmpty,
              value: state.district?.id,
              errorText: _showErrors && state.districtRequired && state.district == null
                  ? s.requiredField
                  : null,
              options: [
                for (final d in state.districts) SelectOption(value: d.id, label: d.nameOf(lang)),
              ],
              onChanged: (id) => bloc
                  .add(QuickOrderDistrictSelected(state.districts.firstWhere((d) => d.id == id))),
            ),
            if (state.districtsStatus == RequestStatus.failure)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => bloc.add(const QuickOrderDistrictsRetried()),
                  child: Text(s.retry),
                ),
              ),
          ],
          const SizedBox(height: 14),
          PhoneField(
            controller: _phone,
            focusNode: _phoneFocus,
            divider: true,
            readOnly: _phoneLocked,
            suffix: _phoneLocked
                ? TextButton(
                    onPressed: _unlockPhone,
                    child: Text(s.edit),
                  )
                : null,
          ),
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
