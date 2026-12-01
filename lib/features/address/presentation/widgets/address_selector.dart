import '../../../../src.dart';

/// Buyurtma sahifasidagi "Manzil" maydoni: saqlangan manzillardan tanlash
/// yoki yangisini (xaritadan) qo'shish.
class AddressSelector extends StatelessWidget {
  final AddressEntity? selected;
  final ValueChanged<AddressEntity> onChanged;
  final String? errorText;

  const AddressSelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.errorText,
  });

  Future<void> _open(BuildContext context) async {
    final result = await showGlassSheet<Object>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _AddressPickerSheet(selectedId: selected?.id),
    );
    if (!context.mounted) return;

    if (result is AddressEntity) {
      onChanged(result);
    } else if (result == _AddressPickerSheet.addNew) {
      final created = await context.push<AddressEntity>(AppRoutes.addressForm);
      if (created != null) onChanged(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final hasError = errorText != null;
    final address = selected;
    final hasSaved = context.select<AddressesBloc, bool>((b) => b.state.items.isNotEmpty);

    final Widget body;
    if (address != null) {
      body = Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: c.primary.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.primary, width: 1.5),
        ),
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
              child: AppSvgIcon(addressIconOf(context, address), size: 20, color: c.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          address.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      if (address.isDefault) ...[
                        const SizedBox(width: 6),
                        const AddressDefaultBadge(),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AddressTexts.short(context, address),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            AddressChangeButton(onTap: () => _open(context)),
          ],
        ),
      );
    } else if (!hasSaved) {
      body = AddressEmptyBox(
        error: hasError,
        onAdd: () async {
          final created = await context.push<AddressEntity>(AppRoutes.addressForm);
          if (created != null) onChanged(created);
        },
      );
    } else {
      body = Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: hasError ? c.danger : c.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(context),
          child: Padding(
            padding: const EdgeInsets.all(12),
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
                  child: AppSvgIcon(context.appSvgs.location, size: 20, color: c.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    s.selectAddress,
                    style: TextStyle(fontSize: 15, color: c.textSecondary),
                  ),
                ),
                AppSvgIcon(context.appSvgs.arrowRight, size: 20, color: c.hint),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(label: s.address, requiredMark: true),
        const SizedBox(height: 8),
        body,
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 6),
            child: Text(
              errorText!,
              style: TextStyle(color: c.danger, fontSize: 12),
            ),
          ),
      ],
    );
  }
}

/// "O'zgartirish" — oq fonli kichik tugma (manzil kartasida).
class AddressChangeButton extends StatelessWidget {
  final VoidCallback onTap;

  const AddressChangeButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: c.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Text(
            context.s.change,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.primary),
          ),
        ),
      ),
    );
  }
}

/// Saqlangan manzil yo'q (dizayn 3.2): ikonka, matn va "Manzil qo'shish".
class AddressEmptyBox extends StatelessWidget {
  final VoidCallback onAdd;
  final bool error;

  const AddressEmptyBox({super.key, required this.onAdd, this.error = false});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: c.surfaceSecondary,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: error ? c.danger : c.border, width: 1.5),
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: AppSvgIcon(context.appSvgs.location, size: 22, color: c.primary),
          ),
          const SizedBox(height: 10),
          Text(
            s.noSavedAddress,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.textPrimary),
          ),
          const SizedBox(height: 10),
          Text(
            s.noSavedAddressHint,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.textSecondary),
          ),
          const SizedBox(height: 10),
          AppButton(
            label: s.addAddress,
            icon: context.appSvgs.plus,
            height: 38,
            fontSize: 14,
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}

/// Bosh sahifadagi joylashuv: "Manzilni tanlang" oynasi. Tanlangan manzil
/// **asosiy** bo'ladi (kirgan foydalanuvchida profilga ham yoziladi) va
/// joylashuv darhol shunga almashadi. Yangi qo'shilgan manzil ham asosiy bo'ladi.
abstract final class DefaultAddressPicker {
  static Future<void> show(BuildContext context) async {
    final bloc = context.read<AddressesBloc>();
    final result = await showGlassSheet<Object>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _AddressPickerSheet(selectedId: bloc.state.defaultAddress?.id),
    );
    if (!context.mounted) return;

    AddressEntity? chosen;
    if (result is AddressEntity) {
      chosen = result;
    } else if (result == _AddressPickerSheet.addNew) {
      chosen = await context.push<AddressEntity>(AppRoutes.addressForm);
    }
    if (chosen == null || !context.mounted) return;
    if (bloc.state.defaultAddress?.id == chosen.id) return;

    final done = bloc.stream
        .firstWhere((s) => s.actionStatus != RequestStatus.loading)
        .timeout(const Duration(seconds: 20), onTimeout: () => bloc.state);
    bloc.add(AddressDefaultSet(chosen.id));
    final state = await done;
    if (!context.mounted) return;
    if (state.actionStatus == RequestStatus.failure) {
      AppToast.error(context, state.error ?? context.s.errorGeneric);
    }
  }
}

/// "Manzilni tanlang" oynasi (dizayn 3.2): saqlangan manzillar (radio),
/// "Xaritadan tanlash" va "Manzil qo'shish" / "Tanlash" tugmalari.
class _AddressPickerSheet extends StatefulWidget {
  static const String addNew = 'add_new_address';

  final String? selectedId;

  const _AddressPickerSheet({this.selectedId});

  @override
  State<_AddressPickerSheet> createState() => _AddressPickerSheetState();
}

class _AddressPickerSheetState extends State<_AddressPickerSheet> {
  /// Belgilangan manzil.
  late final _selection = AddressSelectionCubit(widget.selectedId);
  String? get _selectedId => _selection.state;

  @override
  void dispose() {
    _selection.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<AddressSelectionCubit, String?>(
        bloc: _selection,
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return SafeArea(
      minimum: const EdgeInsets.only(bottom: 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: context.h * 0.8),
        child: BlocBuilder<AddressesBloc, AddressesState>(
          builder: (context, state) {
            AddressEntity? selected;
            for (final a in state.items) {
              if (a.id == _selectedId) selected = a;
            }
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SheetHeader(title: s.selectAddress, showClose: true),
                  const SizedBox(height: 16),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      children: [
                        for (final address in state.items)
                          SelectableTile(
                            radio: true,
                            leading: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: c.primary.withValues(alpha: 0.12),
                                borderRadius: context.radius.iconButton,
                              ),
                              child: AppSvgIcon(addressIconOf(context, address),
                                  size: 22, color: c.primary),
                            ),
                            title: address.title,
                            badge: address.isDefault ? const AddressDefaultBadge() : null,
                            subtitle: AddressTexts.full(context, address),
                            selected: address.id == _selectedId,
                            onTap: () => _selection.select(address.id),
                          ),
                        // Xaritadan tanlash.
                        Material(
                          color: c.surfaceSecondary,
                          borderRadius: context.radius.card,
                          child: InkWell(
                            borderRadius: context.radius.card,
                            onTap: () => Navigator.of(context).pop(_AddressPickerSheet.addNew),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: c.info.withValues(alpha: 0.14),
                                      borderRadius: context.radius.iconButton,
                                    ),
                                    child: AppSvgIcon(context.appSvgs.map, size: 20, color: c.info),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(s.selectOnMap, style: context.textTheme.titleSmall),
                                  ),
                                  AppSvgIcon(context.appSvgs.arrowRight, size: 18, color: c.hint),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton.outline(
                          label: s.addAddress,
                          expand: true,
                          onPressed: () =>
                              Navigator.of(context).pop(_AddressPickerSheet.addNew),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppButton(
                          label: s.choose,
                          expand: true,
                          onPressed: selected == null
                              ? null
                              : () => Navigator.of(context).pop(selected),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Yashil "Asosiy" belgisi (asosiy manzil).
class AddressDefaultBadge extends StatelessWidget {
  const AddressDefaultBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.success.withValues(alpha: 0.14),
        borderRadius: context.radius.chip,
      ),
      child: Text(
        context.s.defaultLabel,
        style: context.appTextTheme.labelSmall.copyWith(color: c.success),
      ),
    );
  }
}
