import '../../../../src.dart';

class NotificationTile extends StatefulWidget {
  final NotificationEntity item;

  const NotificationTile({super.key, required this.item});

  @override
  State<NotificationTile> createState() => _NotificationTileState();
}

class _NotificationTileState extends State<NotificationTile> {
  NotificationEntity get item => widget.item;

  (String, Color) _visualOf(BuildContext context) => NotificationVisual.of(context, item.kind);

  /// "Usta bo'shadi": xizmat serverdan olinadi va uning sahifasi ochiladi.
  Future<void> _openService(int serviceId) async {
    final result = await sl<GetServiceUseCase>()(serviceId);
    if (!mounted) return;
    result.fold(
      (failure) => AppToast.error(context, failure.message),
      (service) => context.push(AppRoutes.serviceDetail, extra: service),
    );
  }

  /// Bugun — "5 daqiqa oldin", kecha — "Kecha, 18:40", avvalroq — "5-noyabr".
  String _timeOf(BuildContext context) {
    final s = context.s;
    final t = item.createdAt;
    final now = DateTime.now();
    final day = DateTime(t.year, t.month, t.day);
    final diff = DateTime(now.year, now.month, now.day).difference(day).inDays;
    if (diff <= 0) return s.timeAgo(t);
    final hm = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    if (diff == 1) return '${s.yesterday}, $hm';
    return s.dayMonth(t);
  }

  void _rate(int stars) {
    final number = item.orderNumber;
    if (number == null) return;
    context.push(AppRoutes.rateOrderPath(number), extra: stars == 0 ? null : stars);
  }

  /// Bekor qilingan buyurtma kategoriyasidagi boshqa mutaxassislar.
  void _findAnother() {
    final number = item.orderNumber;
    final order = number == null ? null : context.read<MyOrdersBloc>().state.byNumber(number);
    if (order == null) {
      context.go(AppRoutes.services);
    } else {
      MyOrderActions.reorder(context, order);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final lang = context.lang;
    final (icon, accent) = _visualOf(context);
    final unread = !item.isRead;
    final master = item.master;
    final number = item.orderNumber;
    // "Ishni boshlash" (`on_the_way`) — server matni "yo'lda" bo'lsa ham
    // ilovada "Usta ishni boshladi".
    final started = item.kind == AppNotificationKind.masterOnTheWay;
    final masterName = master?.name.trim() ?? '';
    final text = started
        ? (masterName.isNotEmpty ? context.s.workStartedBody(masterName) : context.s.workStartedBodyNoName)
        : item.bodyOf(lang).trim();
    final body = text.isNotEmpty ? text : (number == null ? '' : context.s.orderNumber(number));

    final extras = <Widget>[];
    // Bog'liq amal bajarilganmi — server (`action_done`, `rating`) yoki
    // buyurtmalar ro'yxati bo'yicha. Bajarilgan bo'lsa tugmalar o'rniga natija.
    final order = number == null
        ? null
        : context.select<MyOrdersBloc, MyOrderEntity?>((b) => b.state.byNumber(number));
    final myRating = item.rating ?? order?.myRating;
    final rateKind = item.kind == AppNotificationKind.rateRequest ||
        item.kind == AppNotificationKind.rateService ||
        item.kind == AppNotificationKind.orderCompleted;
    final rated = myRating != null || (order?.reviewed ?? false) || (rateKind && item.actionDone);

    if (item.kind == AppNotificationKind.rateRequest && rated) {
      extras.add(_RatedRow(stars: myRating));
    } else if (item.kind == AppNotificationKind.rateRequest) {
      extras.add(_RateRow(onRate: _rate));
    } else if (item.kind == AppNotificationKind.orderCancelled &&
        item.canceledBy != 'client' &&
        !item.actionDone) {
      // Mijozning o'zi bekor qilgan bo'lsa "boshqa usta topish" taklif qilinmaydi.
      // Dizayn 1.5: "🔍 Boshqa mutaxassis topish" tugmasi.
      extras.add(Align(
        alignment: Alignment.centerLeft,
        child: AppButton.tonal(
          label: context.s.findAnotherMaster,
          icon: context.appSvgs.search,
          height: 31,
          radius: 10,
          fontSize: 12,
          onPressed: _findAnother,
        ),
      ));
    } else if (item.kind == AppNotificationKind.masterAssigned && master != null) {
      extras.add(_MasterCard(master: master));
      // Keyin buyurtma bekor qilingan bo'lsa — hozirgi holat.
      if (item.actionDone && item.orderStatus != null) {
        extras.add(_OrderStatusNote(status: item.orderStatus!));
      }
    } else if (item.actionDone &&
        item.orderStatus != null &&
        (item.kind == AppNotificationKind.masterOnTheWay ||
            item.kind == AppNotificationKind.orderConfirmed ||
            item.kind == AppNotificationKind.requestAccepted)) {
      extras.add(_OrderStatusNote(status: item.orderStatus!));
    } else if (item.rating != null) {
      extras.add(OrderRatingStars(value: item.rating!, size: 14, spacing: 3));
    }

    // Baholangan buyurtma — baholash emas, buyurtma tafsiloti ochiladi.
    final link = rated && rateKind && number != null
        ? AppRoutes.myOrderDetailPath(number)
        : NotificationLinks.locationOf(item.kind, item.orderNumber);
    final serviceId = item.kind == AppNotificationKind.serviceAvailable ? item.serviceId : null;
    return Material(
      color: unread ? c.primary.withValues(alpha: 0.05) : c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: context.radius.card,
        side: BorderSide(
          color: unread ? c.primary.withValues(alpha: 0.25) : c.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: link == null && serviceId == null
            ? null
            : () {
                // `POST /user/notifications/{id}/read`.
                context.read<NotificationsBloc>().add(NotificationRead(item.id));
                if (link != null) {
                  context.push(link);
                } else if (serviceId != null) {
                  _openService(serviceId);
                }
              },
        // Figma v9 (1.5): o'qilmagan bildirishnoma — chap chetda 4 px ko'k chiziq.
        child: Stack(
          children: [
            if (unread)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Container(width: 4, color: c.primary),
              ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: AppSvgIcon(icon, color: accent, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          started ? context.s.workStartedTitle : item.titleOf(lang),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                        // Matn bo'lmasa — buyurtma raqami (bo'sh joy qolmasin).
                        if (body.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            body,
                            style: TextStyle(fontSize: 12.5, height: 18 / 12.5, color: c.textSecondary),
                          ),
                        ],
                        for (final e in extras) ...[const SizedBox(height: 6), e],
                        const SizedBox(height: 6),
                        Text(
                          _timeOf(context),
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c.hint),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Biriktirilgan usta kartasi: avatar, ism, reyting · yo'nalish, "Qo'ng'iroq".
class _MasterCard extends StatelessWidget {
  final NotificationMaster master;

  const _MasterCard({required this.master});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          ChatAvatar(
            initials: master.initial,
            size: 34,
            imageUrl: master.avatar,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  master.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.textPrimary),
                ),
                const SizedBox(height: 1),
                Row(
                  children: [
                    AppSvgIcon(context.appSvgs.starBold, size: 11, color: c.warning),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        [
                          master.rating.toStringAsFixed(1),
                          if (master.specialty.isNotEmpty) master.specialty,
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Figma v9: yashil doira ichida qo'ng'iroq ikonkasi (36×36).
          Material(
            color: c.success.withValues(alpha: 0.12),
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: master.phone.isEmpty
                  ? null
                  : () => sl<UrlLauncherService>().makePhoneCall(master.phone),
              child: Tooltip(
                message: context.s.call,
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: Center(
                    child: AppSvgIcon(context.appSvgs.calling, size: 18, color: c.success),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// AppBar'dagi 🔔 tugma (o'qilmaganlar soni bilan).
class NotificationButton extends StatelessWidget {
  const NotificationButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationsBloc, NotificationsState>(
      buildWhen: (a, b) => a.unreadCount != b.unreadCount,
      builder: (context, state) {
        final count = state.unreadCount;
        // Belgi ikonkaning o'ng yuqorisida, lekin tugma chegarasidan
        // chiqmaydi — shisha kapsula uni kesib qo'ymaydi.
        return IconButton(
          tooltip: context.s.notifications,
          onPressed: () => context.push(AppRoutes.notifications),
          icon: Badge(
            isLabelVisible: count > 0,
            offset: const Offset(6, -4),
            label: Text(count > 99 ? '99+' : '$count'),
            child: AppSvgIcon(context.appSvgs.notification),
          ),
        );
      },
    );
  }
}

/// "Baholash" bildirishnomasi: yulduzlar + "Baholash" tugmasi (tanlangan
/// yulduzlar baholash sahifasiga uzatiladi).
class _RateRow extends StatelessWidget {
  final ValueChanged<int> onRate;

  const _RateRow({required this.onRate});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RatingStarsCubit(),
      child: BlocBuilder<RatingStarsCubit, int>(
        builder: (context, stars) => Row(
          children: [
            OrderRatingStars(
              value: stars,
              size: 22,
              spacing: 4,
              onChanged: context.read<RatingStarsCubit>().set,
            ),
            const Spacer(),
            AppButton(
              label: context.s.rate,
              variant: AppButtonVariant.warningSolid,
              height: 36,
              radius: 10,
              fontSize: 13,
              onPressed: () => onRate(stars),
            ),
          ],
        ),
      ),
    );
  }
}

/// Baholangan buyurtma: "✓ Baholandi" va qo'yilgan yulduzlar (ma'lum bo'lsa).
class _RatedRow extends StatelessWidget {
  final int? stars;

  const _RatedRow({this.stars});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final value = stars;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: c.success.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppSvgIcon(context.appSvgs.tickSquareBold, size: 14, color: c.success),
              const SizedBox(width: 6),
              Text(
                context.s.youRated,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.success),
              ),
            ],
          ),
        ),
        if (value != null) ...[
          const SizedBox(width: 10),
          OrderRatingStars(value: value, size: 16, spacing: 3),
        ],
      ],
    );
  }
}

/// Amal bajarilgan buyurtma bildirishnomasi: buyurtmaning hozirgi holati
/// (masalan "Bekor qilingan").
class _OrderStatusNote extends StatelessWidget {
  final String status;

  const _OrderStatusNote({required this.status});

  @override
  Widget build(BuildContext context) {
    final value = MyOrderApiMapper.statusOf(status);
    final color = value.colorOf(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          value.labelOf(context.s),
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
        ),
      ),
    );
  }
}
