import '../../../../src.dart';

/// "Xabar berish": usta bo'shaganda bildirishnoma (`POST
/// /user/services/{id}/notify`). Kirmagan foydalanuvchiga — kirish taklifi.
/// Xizmat sahifasi va xizmatlar kartasi birga ishlatadi.
Future<void> notifyWhenServiceAvailable(BuildContext context, ServiceEntity service) async {
  final s = context.s;
  if (!context.read<AuthBloc>().state.isAuthenticated) {
    final login = await AppConfirmSheet.show(
      context,
      title: s.guestLoginTitle,
      message: s.guestLoginHint,
      confirmLabel: s.login,
      destructive: false,
    );
    if (login && context.mounted) context.push(AppRoutes.login);
    return;
  }
  final result = await sl<NotifyWhenAvailableUseCase>()(service.id);
  if (!context.mounted) return;
  result.fold(
    (failure) => AppToast.error(context, failure.message),
    (_) => AppToast.success(context, s.notifyMeDone),
  );
}
