import '../../../../src.dart';

/// Manzil qo'shish / tahrirlash. Saqlangach `context.pop(AddressEntity)`.
class AddressFormPage extends StatefulWidget {
  /// Tahrirlash uchun; `null` — yangi manzil.
  final AddressEntity? address;

  const AddressFormPage({super.key, this.address});

  @override
  State<AddressFormPage> createState() => _AddressFormPageState();
}

class _AddressFormPageState extends State<AddressFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _apartment = TextEditingController();
  final _entrance = TextEditingController();
  final _floor = TextEditingController();
  final _comment = TextEditingController();

  late final _form = AddressFormCubit(widget.address);
  PickedLocation? get _location => _form.state.location;
  bool get _isDefault => _form.state.isDefault;
  bool get _saving => _form.state.saving;
  AddressEntity? get _pending => _form.state.pending;

  bool get _isEdit => widget.address != null;

  @override
  void initState() {
    super.initState();
    final a = widget.address;
    if (a != null) {
      _title.text = a.title;
      _apartment.text = a.apartment ?? '';
      _entrance.text = a.entrance ?? '';
      _floor.text = a.floor ?? '';
      _comment.text = a.comment ?? '';
    } else {
      // Yangi manzil — darhol xaritani ochamiz.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_title.text.isEmpty) _setTitle(context.s.addressHome);
        _pickOnMap();
      });
    }
  }

  void _setTitle(String value) {
    _title.text = value;
    _form.title(value);
  }

  @override
  void dispose() {
    _form.close();
    _title.dispose();
    _apartment.dispose();
    _entrance.dispose();
    _floor.dispose();
    _comment.dispose();
    super.dispose();
  }

  Future<void> _pickOnMap() async {
    final result = await context.push<PickedLocation>(
      AppRoutes.mapPicker,
      extra: _location?.point,
    );
    if (result != null && mounted) _form.location(result);
  }

  String? _clean(TextEditingController c) {
    final v = c.text.trim();
    return v.isEmpty ? null : v;
  }

  void _save() {
    final s = context.s;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final location = _location;
    if (location == null) {
      AppToast.warning(context, s.locationRequired);
      return;
    }
    FocusScope.of(context).unfocus();

    final address = AddressEntity(
      id: widget.address?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _title.text.trim().isEmpty ? s.addressOther : _title.text.trim(),
      address: location.address,
      point: location.point,
      apartment: _clean(_apartment),
      entrance: _clean(_entrance),
      floor: _clean(_floor),
      comment: _clean(_comment),
      isDefault: _isDefault,
    );
    _form.saving(address);
    context.read<AddressesBloc>().add(AddressSaved(address));
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<AddressFormCubit, AddressFormState>(
        bloc: _form,
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    final s = context.s;
    final colors = context.color;

    return BlocListener<AddressesBloc, AddressesState>(
      listenWhen: (a, b) =>
          _saving &&
          a.actionStatus == RequestStatus.loading &&
          b.actionStatus != RequestStatus.loading,
      listener: (context, state) {
        _form.saved();
        if (state.actionStatus == RequestStatus.success) {
          AppToast.success(context, s.addressSaved);
          context.pop(_pending);
        } else {
          AppToast.error(context, state.error ?? s.errorGeneric);
        }
      },
      child: Scaffold(
        // Liquid Glass: kontent shisha panel ortidan o'tadi.
        extendBodyBehindAppBar: true,
        appBar: JobbankAppBar(title: _isEdit ? s.editAddress : s.addAddress),
        bottomNavigationBar: BottomActionBar(
          child: AppButton(
            label: s.save,
            loading: _saving,
            onPressed: _save,
          ),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.fromLTRB(16, 12 + JobbankAppBar.topInset(context), 16, 16),
            children: [
              MapPreviewCard(point: _location?.point, onTap: _pickOnMap),
              const SizedBox(height: 14),
              InkWell(
                onTap: _pickOnMap,
                child: Row(
                  children: [
                    AppSvgIcon(context.appSvgs.location, size: 18, color: colors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _location?.address ?? s.selectOnMap,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          height: 19 / 14,
                          fontWeight: FontWeight.w600,
                          color: _location == null ? colors.primary : colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              FieldLabel(label: s.addressName, requiredMark: true),
              const SizedBox(height: 8),
              TextFormField(
                controller: _title,
                maxLength: 30,
                textInputAction: TextInputAction.next,
                onChanged: _form.title,
                validator: (v) => (v == null || v.trim().isEmpty) ? s.requiredField : null,
                style: TextStyle(fontSize: 16, color: colors.textPrimary),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: s.addressTitleHint,
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 14, right: 10),
                    child: AppSvgIcon(context.appSvgs.edit, size: 20, color: colors.primary),
                  ),
                  prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        '${_title.text.length}/30',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: colors.hint,
                        ),
                      ),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: colors.primary, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                s.addressNameHint,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                s.quickPick,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in [s.addressHome, s.addressWork, s.addressParents])
                    AppChip(
                      label: t,
                      selected: _form.state.title.trim() == t,
                      onTap: () => _setTitle(t),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _apartment,
                      label: s.apartment,
                      hint: '12',
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppTextField(
                      controller: _entrance,
                      label: s.entrance,
                      hint: '2',
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppTextField(
                      controller: _floor,
                      label: s.floor,
                      hint: '5',
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _comment,
                label: s.addressComment,
                hint: s.addressCommentHint,
                maxLines: 3,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.surfaceSecondary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.warning.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: AppSvgIcon(
                        context.appSvgs.starBold,
                        size: 18,
                        color: colors.warning,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        s.makeDefault,
                        style: TextStyle(
                          fontSize: 14,
                          height: 19 / 14,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    Switch(
                      value: _isDefault,
                      onChanged: _form.isDefault,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
