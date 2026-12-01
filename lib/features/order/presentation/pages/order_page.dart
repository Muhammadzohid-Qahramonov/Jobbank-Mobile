import '../../../../src.dart';

/// Xizmatni buyurtma qilish (dizayn 3.1–3.7). Kun/vaqt tanlanmaydi —
/// buyurtma darhol yuboriladi va eng yaqin bo'sh usta biriktiriladi.
///
/// * Kirgan foydalanuvchi: ism (o'zgartirsa bo'ladi), saqlangan manzil, izoh →
///   darhol "Buyurtma qabul qilindi".
/// * Mehmon: ism, xaritadan manzil, telefon, izoh → SMS kod → qabul qilindi.
class OrderPage extends StatelessWidget {
  final ServiceEntity service;

  const OrderPage({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<OrderBloc>(),
      child: _OrderView(service: service),
    );
  }
}

class _OrderView extends StatefulWidget {
  final ServiceEntity service;

  const _OrderView({required this.service});

  @override
  State<_OrderView> createState() => _OrderViewState();
}

class _OrderViewState extends State<_OrderView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _comment = TextEditingController();

  /// Manzil: kirgan foydalanuvchining saqlangan manzili yoki mehmon
  /// xaritadan tanlagan joy.
  late final _addressCubit = OrderAddressCubit(context.read<AddressesBloc>().state.defaultAddress);
  AddressEntity? get _address => _addressCubit.state.address;
  PickedLocation? get _picked => _addressCubit.state.picked;
  bool get _addressError => _addressCubit.state.error;

  /// Buyurtma berilgan vaqt (muvaffaqiyat ekrani va "Buyurtmalarim" uchun).
  DateTime? _orderedAt;

  /// Server qaytargan raqam (`JB-{id}`); javobda bo'lmasa — vaqtinchalik.
  String? _serverNumber;
  int? _serverId;
  late final String _localNumber =
      'JB-${20000 + DateTime.now().millisecondsSinceEpoch % 9000}';
  String get _orderNumber => _serverNumber ?? _localNumber;

  bool get _guest => !context.read<AuthBloc>().state.isAuthenticated;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthBloc>().state.user;
    if (user != null) {
      _name.text = user.fullName;
      final local = PhoneUtils.local9(user.phone);
      if (local.length == 9) {
        _phone.text = '${local.substring(0, 2)} ${local.substring(2, 5)} '
            '${local.substring(5, 7)} ${local.substring(7)}';
      }
    }
  }

  @override
  void dispose() {
    _addressCubit.close();
    _name.dispose();
    _phone.dispose();
    _comment.dispose();
    super.dispose();
  }

  String? get _addressText {
    if (_guest) return _picked?.address;
    final a = _address;
    return a == null ? null : AddressTexts.full(context, a);
  }

  void _submit() {
    final formValid = _formKey.currentState?.validate() ?? false;
    final address = _addressText;
    _addressCubit.validate(hasAddress: address != null);
    if (!formValid || address == null) return;
    FocusScope.of(context).unfocus();
    final comment = _comment.text.trim();
    // Manzil nuqtasi va xonadon ma'lumotlari ham yuboriladi.
    final saved = _guest ? null : _address;
    final point = _guest ? _picked?.point : saved?.point;
    context.read<OrderBloc>().add(
          OrderSubmitted(
            ServiceOrderParams(
              serviceId: widget.service.id,
              name: _name.text.trim(),
              address: address,
              phone: PhoneUtils.toPlus998(_phone.text),
              comment: comment.isEmpty ? null : comment,
              guest: _guest,
              lat: point?.latitude,
              lng: point?.longitude,
              apartment: saved?.apartment,
              entrance: saved?.entrance,
              floor: saved?.floor,
            ),
          ),
        );
  }

  Future<void> _pickOnMap() async {
    final result = await context.push<PickedLocation>(
      AppRoutes.mapPicker,
      extra: MapPickerArgs(
        initial: _picked?.point,
        confirmLabel: context.s.useThisAddress,
      ),
    );
    if (result != null && mounted) _addressCubit.pick(result);
  }

  /// Muvaffaqiyatdan keyin "Buyurtmalarim"ga yangi buyurtma qo'shiladi.
  void _onSuccess() {
    final now = DateTime.now();
    _orderedAt = now;
    final service = widget.service;
    final lang = context.lang;
    final address = _address;
    context.read<MyOrdersBloc>().add(MyOrderAdded(MyOrderEntity(
          id: _serverId,
          number: _orderNumber,
          status: MyOrderStatus.accepted,
          serviceTitle: service.titleOf(lang),
          categoryTitle: service.category?.titleOf(lang) ?? '',
          category: service.category,
          serviceId: service.id,
          date: now,
          addressTitle: _guest ? '' : (address?.title ?? ''),
          address: _guest ? (_picked?.address ?? '') : (address?.address ?? ''),
          fullAddress: _addressText ?? '',
          phone: PhoneUtils.pretty(PhoneUtils.toPlus998(_phone.text)),
          comment: _comment.text.trim(),
          price: service.price.round(),
          // Buyurtma to'g'ridan-to'g'ri xizmat egasiga yuboriladi (dizayn 3.7 / 5.1).
          master: service.provider == null
              ? null
              : MyOrderMaster(
                  id: service.provider!.id,
                  name: service.provider!.fullName,
                  rating: service.rating ?? 0,
                  specialty: service.category?.titleOf(lang) ?? '',
                  phone: service.provider!.phone,
                ),
        )));
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<OrderAddressCubit, OrderAddressState>(
        bloc: _addressCubit,
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    final s = context.s;
    return BlocConsumer<OrderBloc, OrderState>(
      listenWhen: (a, b) =>
          (b.status == RequestStatus.failure && b.error != null) ||
          (a.step != OrderStep.success && b.step == OrderStep.success),
      listener: (context, state) {
        if (state.step == OrderStep.success) {
          final id = state.orderId;
          if (id != null) {
            _serverId = id;
            _serverNumber = MyOrderApiMapper.numberOf(id);
          }
          final wasGuest = _guest;
          _onSuccess();
          // Mehmon buyurtmasidan keyin server token bergan — sessiya
          // yangilanadi (profil, buyurtmalar, sevimlilar serverdan).
          if (wasGuest) context.read<AuthBloc>().add(const AuthCheckRequested());
        } else {
          AppToast.error(context, state.error ?? s.errorGeneric);
        }
      },
      builder: (context, state) {
        final isSuccess = state.step == OrderStep.success;
        return Scaffold(
          // Liquid Glass: kontent shisha panel ortidan o'tadi.
          extendBodyBehindAppBar: true,
          appBar: JobbankAppBar(
            title: s.bookingTitle,
            onBack: state.step == OrderStep.code
                ? () => context.read<OrderBloc>().add(const OrderEditRequested())
                : null,
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              isSuccess ? 20 : (state.step == OrderStep.code ? 24 : 16),
              (isSuccess ? 24 : (state.step == OrderStep.code ? 28 : 12)) + JobbankAppBar.topInset(context),
              isSuccess ? 20 : (state.step == OrderStep.code ? 24 : 16),
              24,
            ),
            child: switch (state.step) {
              OrderStep.form => _buildForm(context, state),
              OrderStep.code => OtpCodeView(
                  phone: state.verifyPhone ?? state.params?.phone ?? '',
                  length: AppConstants.authOtpLength,
                  loading: state.isLoading,
                  onConfirm: (code) =>
                      context.read<OrderBloc>().add(OrderCodeSubmitted(code)),
                  onResend: () => context.read<OrderBloc>().add(const OrderCodeResent()),
                  onEdit: () => context.read<OrderBloc>().add(const OrderEditRequested()),
                ),
              OrderStep.success => _buildSuccess(context),
            },
          ),
          bottomNavigationBar: switch (state.step) {
            OrderStep.form => BottomActionBar(
                child: AppButton(
                  label: s.bookNow,
                  icon: context.appSvgs.calendar,
                  loading: state.isLoading,
                  onPressed: _submit,
                ),
              ),
            OrderStep.code => null,
            OrderStep.success => SuccessActions(
                primaryLabel: s.backToHome,
                onPrimary: () => context.go(AppRoutes.home),
                // Figma v9 (3.7): "Buyurtmalarga o'tish".
                secondaryLabel: s.goToMyOrders,
                onSecondary: () => context.go(AppRoutes.myOrders),
              ),
          },
          resizeToAvoidBottomInset: !isSuccess,
        );
      },
    );
  }

  Widget _buildSuccess(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final lang = context.lang;
    final at = _orderedAt ?? DateTime.now();
    final hm = '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';
    final address = _address;
    final addressValue = _guest
        ? (_picked?.address ?? '')
        : (address == null ? '' : '${address.title} — ${address.address}');
    return SuccessView(
      title: s.orderSuccessTitle,
      message: widget.service.provider == null
          ? s.orderAcceptedHint
          : s.orderSentTo(widget.service.provider!.fullName),
      status: SuccessStatus(
        label: widget.service.provider == null
            ? s.masterAssigning
            : s.awaitingMasterConfirmation,
        color: c.warning,
      ),
      badge: s.orderNumber(_orderNumber),
      rows: [
        SuccessRow(
          icon: context.appSvgs.bag,
          label: s.serviceLabel,
          value: widget.service.titleOf(lang),
        ),
        SuccessRow(
          icon: context.appSvgs.profile,
          label: s.statusLabel,
          value: widget.service.provider == null ? s.acceptedSearching : s.statusAccepted,
          valueColor: c.warning,
        ),
        SuccessRow(
          icon: context.appSvgs.calendar,
          label: s.orderTime,
          value: '${s.relativeDay(at)}, ${s.dayMonth(at)} · $hm',
        ),
        if (addressValue.isNotEmpty)
          SuccessRow(icon: context.appSvgs.location, label: s.address, value: addressValue),
      ],
    );
  }

  Widget _buildForm(BuildContext context, OrderState state) {
    final s = context.s;
    final c = context.color;
    final guest = _guest;
    String? validateRequired(String? v) =>
        (v == null || v.trim().isEmpty) ? s.requiredField : null;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OrderServiceSummary(service: widget.service),
          const SizedBox(height: 18),
          if (guest) ...[
            _GuestBanner(onLogin: () => context.push(AppRoutes.login)),
            const SizedBox(height: 18),
          ],
          AppTextField(
            controller: _name,
            label: guest ? s.yourNameLabel : s.customerName,
            hint: s.yourNameHint,
            requiredMark: true,
            textInputAction: TextInputAction.next,
            prefix: AppSvgIcon(context.appSvgs.profile, color: c.textSecondary),
            suffix: guest
                ? null
                : Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: AppSvgIcon(context.appSvgs.edit, size: 18, color: c.primary),
                  ),
            validator: validateRequired,
          ),
          if (!guest) ...[
            const SizedBox(height: 8),
            Text(
              s.customerNameHint,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c.textSecondary),
            ),
          ],
          const SizedBox(height: 18),
          if (guest)
            _GuestAddressField(
              picked: _picked,
              error: _addressError,
              onTap: _pickOnMap,
            )
          else
            BlocListener<AddressesBloc, AddressesState>(
              listenWhen: (a, b) => a.items != b.items,
              listener: (context, state) {
                AddressEntity? next;
                for (final item in state.items) {
                  if (item.id == _address?.id) next = item;
                }
                _addressCubit.sync(next ?? state.defaultAddress);
              },
              child: AddressSelector(
                selected: _address,
                errorText: _addressError ? s.locationRequired : null,
                onChanged: _addressCubit.select,
              ),
            ),
          if (guest) ...[
            const SizedBox(height: 18),
            PhoneField(controller: _phone, textInputAction: TextInputAction.next),
          ],
          const SizedBox(height: 18),
          AppTextField(
            controller: _comment,
            label: s.commentOptional,
            hint: s.bookingCommentHint,
            maxLines: 3,
            textInputAction: TextInputAction.done,
          ),
        ],
      ),
    );
  }
}

/// "Mehmon sifatida buyurtma ……… Kirish" (dizayn 3.4).
class _GuestBanner extends StatelessWidget {
  final VoidCallback onLogin;

  const _GuestBanner({required this.onLogin});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: c.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          AppSvgIcon(context.appSvgs.profile, size: 18, color: c.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.guestOrderTitle,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.textPrimary),
                ),
                const SizedBox(height: 1),
                Text(
                  s.guestOrderText,
                  style: TextStyle(
                    fontSize: 11,
                    height: 13 / 11,
                    fontWeight: FontWeight.w500,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onLogin,
            child: Text(
              s.login,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.primary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mehmon uchun manzil: "Xaritadan manzil tanlash" (dizayn 3.4) yoki
/// tanlangan joy + "O'zgartirish".
class _GuestAddressField extends StatelessWidget {
  final PickedLocation? picked;
  final bool error;
  final VoidCallback onTap;

  const _GuestAddressField({required this.picked, required this.error, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final location = picked;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(label: s.address, requiredMark: true),
        const SizedBox(height: 8),
        Material(
          color: location == null ? c.surface : c.primary.withValues(alpha: 0.05),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: error ? c.danger : c.primary, width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(location == null ? 14 : 12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: AppSvgIcon(
                      location == null ? context.appSvgs.map : context.appSvgs.location,
                      size: 20,
                      color: c.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: location == null
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.pickAddressOnMap,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: c.primary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                s.pickAddressOnMapHint,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: c.textSecondary,
                                ),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.selectedAddressLabel,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: c.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                location.address,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: c.textPrimary,
                                ),
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(width: 12),
                  if (location == null)
                    AppSvgIcon(context.appSvgs.arrowRight, size: 20, color: c.primary)
                  else
                    AddressChangeButton(onTap: onTap),
                ],
              ),
            ),
          ),
        ),
        if (error)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 6),
            child: Text(
              s.locationRequired,
              style: TextStyle(color: c.danger, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
