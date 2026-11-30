import '../../../../src.dart';

/// Buyurtma kartasi va tafsilot sahifasidagi umumiy amallar.
abstract class MyOrderActions {
  static void openDetail(BuildContext context, MyOrderEntity order) {
    context.push(AppRoutes.myOrderDetailPath(order.number));
  }

  static void callMaster(MyOrderEntity order) {
    if (!order.status.canContactMaster) return;
    final phone = order.master?.phone ?? '';
    if (phone.isNotEmpty) sl<UrlLauncherService>().makePhoneCall(phone);
  }

  /// Usta bilan chat (dizayn 5.9). Chat usta biriktirilgandan keyin ochiladi.
  static void openChat(BuildContext context, MyOrderEntity order) {
    if (!order.status.hasMaster && order.status != MyOrderStatus.completed) {
      AppToast.info(context, context.s.chatOpensAfterAssign);
      return;
    }
    context.push(AppRoutes.chatPath(order.number));
  }

  /// Shu kategoriya xizmatlari sahifasini ochadi (qayta buyurtma uchun).
  static void reorder(BuildContext context, MyOrderEntity order) {
    final category = order.category;
    if (category == null) {
      context.go(AppRoutes.services);
    } else {
      context.push(AppRoutes.categoryPath(category.id), extra: category);
    }
  }

  /// "Xizmatni baholash" sahifasi (dizayn 5.5). [stars] — oldindan tanlangan baho.
  static void rate(BuildContext context, MyOrderEntity order, {int? stars}) {
    context.push(AppRoutes.rateOrderPath(order.number), extra: stars);
  }

  /// Usta profili.
  static void openMaster(BuildContext context, MyOrderEntity order) {
    final id = order.master?.id;
    if (id != null) context.push(AppRoutes.providerPath(id));
  }

  /// "Buyurtmani bekor qilish" oynasi (dizayn 5.12) → sabab va izoh bilan
  /// bekor qilinadi, tepada "Buyurtma bekor qilindi" xabari chiqadi (5.13).
  static Future<void> cancel(BuildContext context, MyOrderEntity order) async {
    final s = context.s;
    final result = await CancelOrderSheet.show(context);
    if (result == null || !context.mounted) return;
    final (reason, comment) = result;
    // `POST /user/orders/{id}/cancel` — javobni kutamiz: muvaffaqiyatda
    // buyurtma yangilanadi, xatoda (masalan, 409 — usta yo'lga chiqqan) xabar.
    final bloc = context.read<MyOrdersBloc>();
    final response = await sl<CancelMyOrderUseCase>()(CancelMyOrderParams(
      number: order.number,
      reason: reason,
      comment: comment,
    ));
    if (!context.mounted) return;
    response.fold(
      (failure) => AppToast.error(context, failure.message),
      (updated) {
        bloc.add(MyOrderReplaced(updated));
        AppToast.success(
          context,
          order.master == null
              ? s.orderCancelledPlain(order.number)
              : s.orderCancelledToast(order.number),
          title: s.orderCancelled,
        );
      },
    );
  }
}
