import '../../../../src.dart';

/// Buyurtma tafsiloti (dizayn 5.3). Ma'lumot `MyOrdersBloc` dan olinadi —
/// sahifa ochilganda buyurtma serverdan to'liq yuklanadi (baho, to'liq
/// manzil), baholashdan keyin darhol yangilanadi.
class MyOrderDetailPage extends StatefulWidget {
  final String number;

  const MyOrderDetailPage({super.key, required this.number});

  @override
  State<MyOrderDetailPage> createState() => _MyOrderDetailPageState();
}

class _MyOrderDetailPageState extends State<MyOrderDetailPage> {
  String get number => widget.number;

  @override
  void initState() {
    super.initState();
    context.read<MyOrdersBloc>().add(MyOrderDetailRequested(widget.number));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyOrdersBloc, MyOrdersState>(
      builder: (context, state) {
        final order = state.byNumber(number);
        if (order == null) {
          return state.status == RequestStatus.loading || state.status == RequestStatus.initial
              ? Scaffold(
                  appBar: JobbankAppBar(title: context.s.orderNumber(number)),
                  body: const OrderDetailLoadingSkeleton(),
                )
              : const NotFoundPage();
        }
        return _DetailView(order: order);
      },
    );
  }
}

class _DetailView extends StatelessWidget {
  final MyOrderEntity order;

  const _DetailView({required this.order});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final schedule = order.scheduleOf(s, withDate: true);
    final cancelled = order.status == MyOrderStatus.cancelled;
    final cancellation = order.cancellation;

    return Scaffold(
      // Liquid Glass: kontent shisha panel ortidan o'tadi.
      extendBodyBehindAppBar: true,
      appBar: JobbankAppBar(
        title: order.isQuick ? s.requestNumber(order.number) : s.orderNumber(order.number),
      ),
      body: AppRefresh(
        onRefresh: () => refreshAndWait(
          (done) => context.read<MyOrdersBloc>().add(MyOrderDetailRequested(order.number, done: done)),
        ),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16, 12 + JobbankAppBar.topInset(context), 16, 16),
          children: [
            _StatusHero(order: order),
            const SizedBox(height: 12),
            if (cancelled && cancellation != null) ...[
              _CancelReasonCard(order: order, cancellation: cancellation),
              const SizedBox(height: 12),
            ],
            if (order.master != null) ...[
              // Qo'ng'iroq va chat — faqat mutaxassis buyurtmani tasdiqlagandan keyin.
              _MasterCard(order: order, actions: order.status.canContactMaster),
              const SizedBox(height: 12),
            ],
            _Section(
              title: s.orderInfo,
              children: [
                // Tezkor arizada xizmat yo'q — kategoriya nomi.
                _Row(
                  label: s.serviceLabel,
                  value: order.serviceTitle.isEmpty ? order.categoryTitle : order.serviceTitle,
                ),
                if (schedule != null) _Row(label: s.orderTime, value: schedule),
                if (order.fullAddress.isNotEmpty) _Row(label: s.address, value: order.fullAddress),
                if (order.phone.isNotEmpty) _Row(label: s.phoneLabel, value: PhoneUtils.pretty(order.phone)),
                if (order.comment.isNotEmpty) _Row(label: s.commentLabel, value: order.comment),
              ],
            ),
            if (!cancelled) ...[
              const SizedBox(height: 12),
              _Section(
                children: [
                  _Row(label: s.servicePrice, value: formatApproxSum(order.price, currency: s.sum)),
                  _Row(
                    label: s.callFee,
                    value: order.callFee == 0 ? s.free : formatSum(order.callFee, currency: s.sum),
                    valueColor: order.callFee == 0 ? c.success : null,
                  ),
                  Divider(height: 1, thickness: 1, color: c.border),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.approxTotal, style: context.textTheme.titleSmall?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      )),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          formatApproxSum(order.total, currency: s.sum),
                          textAlign: TextAlign.right,
                          style: context.appTextTheme.price.copyWith(fontSize: 17),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    s.approxPaymentNote,
                    style: context.appTextTheme.labelSmall.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: _BottomBar(order: order),
    );
  }
}

/// Gradientli holat paneli: sarlavha, izoh, progress va bosqichlar.
class _StatusHero extends StatelessWidget {
  final MyOrderEntity order;

  const _StatusHero({required this.order});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final status = order.status;
    final master = order.master;
    final (String icon, String title, String text, List<Color> colors) = switch (status) {
      MyOrderStatus.accepted => (
          context.appSvgs.timeCircle,
          master == null ? s.masterAssigning : s.statusAccepted,
          master == null ? s.heroAcceptedText : s.heroAwaitingText(master.name),
          const [AppColors.cD97706, AppColors.cF59E0B],
        ),
      MyOrderStatus.assigned => (
          context.appSvgs.addUser,
          s.heroAssignedTitle,
          master == null ? s.masterAssigningHint : s.heroAssignedText(master.name),
          context.isDarkMode
              ? const [AppColors.c1D4ED8, AppColors.c3B82F6]
              : const [AppColors.c2563EB, AppColors.c3B82F6],
        ),
      MyOrderStatus.inProgress => (
          context.appSvgs.timeCircle,
          s.statusInProgress,
          master == null ? s.statusInProgress : s.heroStartedText(master.name),
          const [AppColors.cD97706, AppColors.cF59E0B],
        ),
      MyOrderStatus.completed => (
          context.appSvgs.check,
          s.heroCompletedTitle,
          s.heroCompletedText,
          const [AppColors.c16A34A, AppColors.c22C55E],
        ),
      MyOrderStatus.cancelled => (
          context.appSvgs.closeSmall,
          s.heroCancelledTitle,
          switch (order.cancellation) {
            null => s.heroCancelledText,
            final x when x.bySystem => s.heroCancelledText,
            final x when x.byMaster => s.heroMasterCancelled(cancelWhenOf(s, x.at)),
            final x => s.heroYouCancelled(cancelWhenOf(s, x.at)),
          },
          // Dizayn 5.11 / 5.13: qizil fon.
          [context.color.danger, context.color.danger],
        ),
    };
    const white = AppColors.cFFFFFF;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(colors: colors),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: AppSvgIcon(icon, size: 20, color: white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: context.appTextTheme.headlineSmall.copyWith(color: white)),
                    const SizedBox(height: 2),
                    Text(
                      text,
                      style: context.appTextTheme.labelMedium.copyWith(
                        color: white.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (status != MyOrderStatus.cancelled) ...[
            const SizedBox(height: 10),
            OrderProgressSteps(status: status, onDark: true),
          ],
        ],
      ),
    );
  }
}

/// "Bekor qilish sababi" kartasi (dizayn 5.11 / 5.13): sabab belgisi,
/// izoh, kim va qachon bekor qilgani, to'lov haqida eslatma.
class _CancelReasonCard extends StatelessWidget {
  final MyOrderEntity order;
  final MyOrderCancellation cancellation;

  const _CancelReasonCard({required this.order, required this.cancellation});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final byMaster = cancellation.byMaster;
    final bySystem = cancellation.bySystem;
    final reason = cancellation.reason;
    final comment = cancellation.comment;
    final who = bySystem
        ? AppConstants.appName
        : (byMaster ? (order.master?.name ?? s.masterLabel) : s.youPrefix);
    final userName = context.select<AuthBloc, String>((b) => b.state.user?.fullName ?? '');
    final initials = bySystem
        ? 'JB'
        : _initialsOf(byMaster ? (order.master?.name ?? '') : userName);
    // Mijoz tanlagan sabab yoki tizim sababi (usta javob bermadi / topilmadi).
    final chipLabel = switch (cancellation.code) {
      'no_response' => s.cancelNoResponse,
      'no_providers' => s.cancelNoProviders,
      _ => !byMaster && !bySystem && reason != null ? reason.labelOf(s) : null,
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: context.radius.card,
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.danger.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: AppSvgIcon(context.appSvgs.chat, size: 16, color: c.danger),
              ),
              const SizedBox(width: 8),
              Text(
                s.cancelReasonTitle,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.surfaceSecondary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (chipLabel != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: c.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      chipLabel,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.primary),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                if (comment.isNotEmpty) ...[
                  Text(
                    '“$comment”',
                    style: TextStyle(
                      fontSize: 13,
                      height: 19 / 13,
                      fontWeight: FontWeight.w500,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: c.primaryLight, shape: BoxShape.circle),
                      child: Text(
                        initials,
                        style: TextStyle(fontSize: 7, fontWeight: FontWeight.w700, color: c.primary),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '$who · ${cancelWhenOf(s, cancellation.at)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c.hint),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: c.info.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSvgIcon(context.appSvgs.infoBold, size: 16, color: c.info),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    byMaster
                        ? s.noChargeFindAnother
                        // Usta biriktirilmagan bo'lsa — "mutaxassisga xabar yuborildi" emas.
                        : (order.master == null ? s.noChargePlain : s.noChargeNotified),
                    style: TextStyle(
                      fontSize: 12,
                      height: 17 / 12,
                      fontWeight: FontWeight.w500,
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Akmal Karimov" → "AK", "Muhammadzohid Qahramonov" → "MQ".
String _initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '';
  return parts.take(2).map((p) => p[0].toUpperCase()).join();
}

class _MasterCard extends StatelessWidget {
  final MyOrderEntity order;

  /// Chat va qo'ng'iroq tugmalari — faqat mutaxassis tasdiqlagandan keyin.
  final bool actions;

  const _MasterCard({required this.order, this.actions = true});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final master = order.master!;
    Widget action(String icon, Color color, VoidCallback onTap) => Material(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: SizedBox(
              width: 40,
              height: 40,
              child: AppSvgIcon(icon, size: 19, color: color),
            ),
          ),
        );

    // Kartaning istalgan joyi bosilsa — mutaxassis profili.
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: context.radius.card,
        side: BorderSide(color: c.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: master.id == null ? null : () => context.push(AppRoutes.providerPath(master.id!)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: c.primaryLight, shape: BoxShape.circle),
                    child: Text(
                      master.initial,
                      style: context.appTextTheme.headlineSmall.copyWith(color: c.primary),
                    ),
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
                                master.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.titleSmall?.copyWith(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (master.verified) ...[
                              const SizedBox(width: 4),
                              AppSvgIcon(context.appSvgs.verified, size: 14, tint: false),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            AppSvgIcon(context.appSvgs.starBold, size: 12, color: c.warning),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                [
                                  master.rating.toStringAsFixed(1),
                                  if (master.specialty.isNotEmpty) master.specialty,
                                ].join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.appTextTheme.labelMedium.copyWith(
                                  color: c.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (actions) ...[
                    const SizedBox(width: 12),
                    action(context.appSvgs.chat, c.primary,
                        () => MyOrderActions.openChat(context, order)),
                    const SizedBox(width: 12),
                    action(context.appSvgs.calling, c.success, () => MyOrderActions.callMaster(order)),
                  ],
                ],
              ),
              // 5.3b: usta hali tasdiqlamagan — chat/qo'ng'iroq nega yo'qligi.
              if (order.status == MyOrderStatus.accepted) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: c.warning.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      AppSvgIcon(context.appSvgs.infoBold, size: 14, color: c.warning),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          context.s.contactAfterConfirmHint,
                          style: context.appTextTheme.labelMedium.copyWith(
                            color: c.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String? title;
  final List<Widget> children;

  const _Section({this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: context.radius.card,
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Text(title!, style: context.textTheme.titleSmall?.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            )),
            const SizedBox(height: 10),
          ],
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _Row({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final base = context.appTextTheme.labelLarge.copyWith(fontSize: 13);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: base.copyWith(fontWeight: FontWeight.w500, color: c.textSecondary)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: base.copyWith(color: valueColor ?? c.textPrimary),
          ),
        ),
      ],
    );
  }
}

/// Pastki panel: holatga qarab "Bekor qilish" / "Ustaga qo'ng'iroq" yoki
/// "Baholash" / "Qayta buyurtma".
class _BottomBar extends StatelessWidget {
  final MyOrderEntity order;

  const _BottomBar({required this.order});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final buttons = <Widget>[];
    switch (order.status) {
      case MyOrderStatus.accepted:
      case MyOrderStatus.assigned:
        if (AppConstants.clientCanCancelOrders) {
          buttons.add(AppButton(
            label: s.cancelOrder,
            variant: AppButtonVariant.danger,
            height: 48,
            expand: true,
            onPressed: () => MyOrderActions.cancel(context, order),
          ));
        }
        // Mutaxassis tasdiqlamaguncha qo'ng'iroq tugmasi yo'q.
        if (order.master != null && order.status.canContactMaster) {
          buttons.add(AppButton(
            label: s.callMaster,
            icon: context.appSvgs.calling,
            height: 48,
            expand: true,
            onPressed: () => MyOrderActions.callMaster(order),
          ));
        }
      case MyOrderStatus.inProgress:
        buttons.add(AppButton.tonal(
          label: s.writeMessage,
          icon: context.appSvgs.chat,
          height: 48,
          expand: true,
          onPressed: () => MyOrderActions.openChat(context, order),
        ));
        buttons.add(AppButton(
          label: s.callMaster,
          icon: context.appSvgs.calling,
          height: 48,
          expand: true,
          onPressed: () => MyOrderActions.callMaster(order),
        ));
      case MyOrderStatus.completed:
        if (order.needsReview) {
          buttons.add(AppButton(
            label: s.rate,
            icon: context.appSvgs.starBold,
            variant: AppButtonVariant.warning,
            height: 48,
            expand: true,
            onPressed: () => MyOrderActions.rate(context, order),
          ));
        }
        if (order.master?.id != null) {
          buttons.add(AppButton.tonal(
            label: s.masterProfile,
            icon: context.appSvgs.profile,
            height: 48,
            expand: true,
            onPressed: () => MyOrderActions.openMaster(context, order),
          ));
        }
      case MyOrderStatus.cancelled:
        // Dizayn 5.11: mutaxassis bekor qilsa — "Boshqa mutaxassis topish",
        // 5.13: o'zingiz bekor qilsangiz — "Xizmatlarga o'tish".
        final byMaster = order.cancellation?.byMaster ?? false;
        buttons.add(AppButton(
          label: byMaster ? s.findAnotherMaster : s.goToServices,
          icon: context.appSvgs.search,
          height: 48,
          expand: true,
          onPressed: () => byMaster
              ? MyOrderActions.reorder(context, order)
              : context.go(AppRoutes.services),
        ));
    }

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 14),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              for (var i = 0; i < buttons.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(child: buttons[i]),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
