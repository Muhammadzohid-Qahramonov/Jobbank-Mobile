import '../../../../src.dart';

/// "Manzillarim" — saqlangan manzillar (qo'shish, tahrirlash, o'chirish,
/// asosiy qilish).
class AddressesPage extends StatelessWidget {
  const AddressesPage({super.key});

  Future<void> _confirmDelete(BuildContext context, AddressEntity address) async {
    final s = context.s;
    final ok = await AppConfirmSheet.show(
      context,
      title: s.deleteAddressTitle,
      message: s.deleteAddressConfirm(address.title),
      confirmLabel: s.delete,
    );
    if (ok && context.mounted) {
      context.read<AddressesBloc>().add(AddressDeleted(address.id));
      AppToast.success(context, s.addressDeleted);
    }
  }

  /// Figma 7.1c: asosiy manzil qilishdan oldin tasdiqlash oynasi.
  Future<void> _confirmMakeDefault(BuildContext context, AddressEntity address) async {
    final s = context.s;
    final ok = await AppConfirmSheet.show(
      context,
      title: s.makeDefaultTitle(address.title),
      message: s.makeDefaultMessage,
      confirmLabel: s.makeDefaultShort,
      destructive: false,
    );
    if (ok && context.mounted) {
      context.read<AddressesBloc>().add(AddressDefaultSet(address.id));
    }
  }

  void _onMenu(BuildContext context, AddressEntity address, AddressMenuAction action) {
    switch (action) {
      case AddressMenuAction.edit:
        context.push(AppRoutes.addressForm, extra: address);
      case AddressMenuAction.makeDefault:
        _confirmMakeDefault(context, address);
      case AddressMenuAction.delete:
        _confirmDelete(context, address);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Scaffold(
      // Yangi manzil — pastdagi "Yangi manzil qo'shish" tugmasi orqali.
      // Liquid Glass: kontent shisha panel ortidan o'tadi.
      extendBodyBehindAppBar: true,
      appBar: JobbankAppBar(title: s.myAddresses),
      bottomNavigationBar: BottomActionBar(
        child: PrimaryButton(
          label: s.addNewAddress,
          onPressed: () => context.push(AppRoutes.addressForm),
        ),
      ),
      body: BlocBuilder<AddressesBloc, AddressesState>(
        builder: (context, state) {
          if (!state.loaded) {
            return const BelowAppBar(child: AddressesLoadingSkeleton());
          }
          Future<void> refresh() => refreshAndWait(
                (done) => context.read<AddressesBloc>().add(AddressesStarted(done: done)),
              );
          if (state.items.isEmpty) {
            return AppRefresh.fill(
              onRefresh: refresh,
              child: EmptyView(
                icon: context.appSvgs.location,
                title: s.addressesEmpty,
                subtitle: s.addressesEmptyHint,
              ),
            );
          }
          return AppRefresh(
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16, 12 + JobbankAppBar.topInset(context), 16, 24),
              children: [
                for (final address in state.items) ...[
                  AddressCard(
                    address: address,
                    onTap: () => context.push(AppRoutes.addressForm, extra: address),
                    onMenu: (action) => _onMenu(context, address, action),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
