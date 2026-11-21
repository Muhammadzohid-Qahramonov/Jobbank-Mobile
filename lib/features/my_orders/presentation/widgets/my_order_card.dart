import '../../../../src.dart';

/// "Buyurtmalarim" ro'yxatidagi karta (dizayn: `OrderCard`).
class MyOrderCard extends StatelessWidget {
  final MyOrderEntity order;

  const MyOrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final status = order.status;
    final active = status.isActive;
    final cancelled = status == MyOrderStatus.cancelled;
    final schedule = cancelled ? order.cancelledLineOf(s) : order.scheduleOf(s);
    final cancellation = order.cancellation;

    // Figma 5.1 `OrderCard`: oq fon, #E5E7EB chegara, #0F1729 5% soya.
    // (Avval soya `Ink` ichida edi va Material uni kesib qo'yardi.)
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: context.radius.card,
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(
            color: context.isDarkMode
                ? AppColors.c000000.withValues(alpha: 0.23)
                : AppColors.c0F1729.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: context.radius.card,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => MyOrderActions.openDetail(context, order),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        order.isQuick ? s.requestNumber(order.number) : s.orderNumber(order.number),
                        style: context.appTextTheme.labelMedium.copyWith(color: c.textSecondary),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OrderStatusPill(status: status, serverStatus: order.serverStatus),
                  ],
                ),
                const SizedBox(height: 12),
                _ServiceRow(order: order),
                if (schedule != null) ...[
                  const SizedBox(height: 12),
                  _InfoLine(
                    icon: active ? context.appSvgs.timeCircle : context.appSvgs.calendar,
                    text: schedule,
                  ),
                ],
                if (active && order.address.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  _InfoLine(icon: context.appSvgs.location, text: order.addressLine),
                ],
                if (active) ...[
                  const SizedBox(height: 12),
                  OrderProgressSteps(status: status),
                ],
                const SizedBox(height: 12),
                Divider(height: 1, thickness: 1, color: c.border),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: cancelled && order.master == null
                          ? const SizedBox.shrink()
                          : _MasterRow(order: order),
                    ),
                    const SizedBox(width: 8),
                    if (cancelled)
                      // Dizayn 5.10: bekor qilinganda narx o'rniga "To'lov olinmadi".
                      Text(
                        s.paymentNotTaken,
                        style: context.appTextTheme.labelMedium.copyWith(
                          color: c.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      )
                    else
                      Text(
                        formatApproxSum(order.price, currency: s.sum),
                        style: context.appTextTheme.price.copyWith(
                          color: active ? c.primary : c.textPrimary,
                        ),
                      ),
                  ],
                ),
                if (cancelled && cancellation != null) ...[
                  const SizedBox(height: 12),
                  OrderCancelNote(cancellation: cancellation),
                ],
                if (status == MyOrderStatus.completed && order.myRating != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        s.yourRating,
                        style: context.appTextTheme.labelMedium.copyWith(
                          color: c.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 4),
                      OrderRatingStars(value: order.myRating!),
                    ],
                  ),
                ],
                ..._actions(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _actions(BuildContext context) {
    final s = context.s;
    final buttons = <Widget>[];
    switch (order.status) {
      case MyOrderStatus.accepted:
        buttons.addAll([
          if (AppConstants.clientCanCancelOrders)
            AppButton(
              label: s.cancelOrder,
              variant: AppButtonVariant.danger,
              height: 40,
              expand: true,
              onPressed: () => MyOrderActions.cancel(context, order),
            ),
          AppButton.tonal(
            label: s.details,
            height: 40,
            expand: true,
            onPressed: () => MyOrderActions.openDetail(context, order),
          ),
        ]);
      case MyOrderStatus.assigned:
      case MyOrderStatus.inProgress:
        buttons.addAll([
          AppButton.tonal(
            label: s.call,
            icon: context.appSvgs.calling,
            height: 40,
            expand: true,
            onPressed: () => MyOrderActions.callMaster(order),
          ),
          AppButton(
            label: s.details,
            height: 40,
            expand: true,
            onPressed: () => MyOrderActions.openDetail(context, order),
          ),
        ]);
      case MyOrderStatus.completed:
        if (order.needsReview) {
          buttons.add(AppButton(
            label: s.rate,
            icon: context.appSvgs.starBold,
            variant: AppButtonVariant.warning,
            height: 40,
            expand: true,
            onPressed: () => MyOrderActions.rate(context, order),
          ));
        }
        if (order.master?.id != null) {
          buttons.add(AppButton.tonal(
            label: s.masterProfile,
            icon: context.appSvgs.profile,
            height: 40,
            expand: true,
            onPressed: () => MyOrderActions.openMaster(context, order),
          ));
        }
      case MyOrderStatus.cancelled:
        buttons.add(AppButton.tonal(
          label: s.details,
          height: 40,
          expand: true,
          onPressed: () => MyOrderActions.openDetail(context, order),
        ));
    }
    if (buttons.isEmpty) return const [];
    return [
      const SizedBox(height: 12),
      Row(
        children: [
          for (var i = 0; i < buttons.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: buttons[i]),
          ],
        ],
      ),
    ];
  }
}

class _ServiceRow extends StatelessWidget {
  final MyOrderEntity order;

  const _ServiceRow({required this.order});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: c.primaryLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Image.asset(CategoryVisuals.pngOf(context, order.category)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                // Tezkor arizada xizmat yo'q — kategoriya nomi.
                order.serviceTitle.isEmpty ? order.categoryTitle : order.serviceTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleSmall?.copyWith(fontSize: 15),
              ),
              const SizedBox(height: 2),
              Text(
                order.isQuick
                    ? (order.priceRange.isEmpty
                        ? context.s.quickRequest
                        : order.priceRange)
                    : order.categoryTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.appTextTheme.labelMedium.copyWith(
                  color: c.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoLine extends StatelessWidget {
  final String icon;
  final String text;

  const _InfoLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Row(
      children: [
        AppSvgIcon(icon, size: 14, color: c.hint),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.appTextTheme.labelMedium.copyWith(
              color: c.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

/// Karta pastidagi usta (yoki "Usta tayinlanmoqda…").
class _MasterRow extends StatelessWidget {
  final MyOrderEntity order;

  const _MasterRow({required this.order});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final master = order.master;
    final small = context.appTextTheme.labelSmall.copyWith(color: c.textSecondary);

    // Usta tanlangan, lekin hali tasdiqlamagan (dizayn 5.1, "Qabul qilindi").
    if (master != null && order.status == MyOrderStatus.accepted) {
      return Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: c.warning.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: AppSvgIcon(context.appSvgs.search, size: 15, color: c.warning),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(master.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.appTextTheme.labelLarge.copyWith(fontSize: 13)),
                Text(s.awaitingConfirmation, style: small),
              ],
            ),
          ),
        ],
      );
    }

    if (master == null) {
      return Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: c.warning.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: AppSvgIcon(context.appSvgs.search, size: 15, color: c.warning),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.masterAssigning,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.appTextTheme.labelLarge.copyWith(fontSize: 13)),
                Text(s.masterAssigningHint, style: small),
              ],
            ),
          ),
        ],
      );
    }

    // Faol buyurtmada — "4.8 · Elektrik", yakunlanganda — faqat reyting.
    final rating = [
      master.rating.toStringAsFixed(1),
      if (order.status.isActive && master.specialty.isNotEmpty) master.specialty,
    ].join(' · ');

    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: c.primaryLight, shape: BoxShape.circle),
          child: Text(
            master.initial,
            style: context.appTextTheme.labelLarge.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: c.primary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(master.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.appTextTheme.labelLarge.copyWith(fontSize: 13)),
              Row(
                children: [
                  AppSvgIcon(context.appSvgs.starBold, size: 11, color: c.warning),
                  const SizedBox(width: 3),
                  Flexible(
                    child: Text(rating,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: small),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
