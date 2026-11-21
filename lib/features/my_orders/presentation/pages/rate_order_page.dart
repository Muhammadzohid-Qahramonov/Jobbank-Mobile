import '../../../../src.dart';

/// "Xizmatni baholash" (dizayn 5.5) va "Baho yuborildi" (5.7).
class RateOrderPage extends StatefulWidget {
  final String number;

  /// Bildirishnomada oldindan tanlangan yulduzlar soni.
  final int? initialStars;

  const RateOrderPage({super.key, required this.number, this.initialStars});

  @override
  State<RateOrderPage> createState() => _RateOrderPageState();
}

/// "Nima yoqdi?" — barcha xizmatlar uchun umumiy teglar (dizayn 5.5).
enum _Liked { master, polite, quality, fast, price, recommend }

class _RateOrderPageState extends State<RateOrderPage> {
  static const int _maxComment = 500;
  static const int _maxPhotos = 5;

  /// Ish natijasi rasmlari (dizayn 5.5) — qurilmadagi fayl yo'llari.
  final List<String> _photos = [];

  late int _stars = widget.initialStars ?? 0;
  final Set<_Liked> _liked = {};
  final _comment = TextEditingController();
  bool _sending = false;
  bool _done = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit(MyOrderEntity order) async {
    if (_stars == 0) {
      AppToast.warning(context, context.s.rateFirst);
      return;
    }
    setState(() => _sending = true);
    // Baho va izoh serverga yuboriladi (POST /user/reviews).
    final result = await sl<RateMyOrderUseCase>()(RateMyOrderParams(
      number: order.number,
      rating: _stars,
      comment: _comment.text.trim(),
      photos: List.of(_photos),
      tags: [
        for (final l in _liked)
          switch (l) {
            _Liked.master => 'master',
            _Liked.polite => 'polite',
            _Liked.quality => 'quality',
            _Liked.fast => 'fast',
            _Liked.price => 'cheap',
            _Liked.recommend => 'recommend',
          },
      ],
    ));
    if (!mounted) return;
    result.fold(
      (failure) {
        setState(() => _sending = false);
        AppToast.error(context, failure.message);
      },
      (updated) {
        context.read<MyOrdersBloc>().add(MyOrderReplaced(updated));
        setState(() {
          _sending = false;
          _done = true;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return BlocBuilder<MyOrdersBloc, MyOrdersState>(
      builder: (context, state) {
        final order = state.byNumber(widget.number);
        if (order == null) {
          return Scaffold(
            appBar: JobbankAppBar(title: s.rateServiceTitle),
            body: state.status == RequestStatus.loading
                ? const RateOrderLoadingSkeleton()
                : EmptyView(icon: context.appSvgs.document, title: s.notFound),
          );
        }
        if (_done) return _SuccessView(order: order, stars: _stars);
        return Scaffold(
          appBar: JobbankAppBar(title: s.rateServiceTitle),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            children: [
              _MasterHeader(order: order),
              const SizedBox(height: 16),
              _question(context),
              const SizedBox(height: 16),
              _likedSection(context),
              const SizedBox(height: 16),
              _commentSection(context),
              const SizedBox(height: 16),
              _photosSection(context),
            ],
          ),
          bottomNavigationBar: BottomActionBar(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppButton(
                  label: s.sendRating,
                  loading: _sending,
                  onPressed: () => _submit(order),
                ),
                const SizedBox(height: 10),
                Center(
                  child: GestureDetector(
                    onTap: () => context.pop(),
                    child: Text(
                      s.later,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: context.color.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _question(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        children: [
          Text(
            s.howWasJob,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.textPrimary),
          ),
          const SizedBox(height: 10),
          OrderRatingStars(
            value: _stars,
            size: 40,
            spacing: 10,
            onChanged: (v) => setState(() => _stars = v),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 17,
            child: Text(
              s.ratingLabel(_stars),
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.warning),
            ),
          ),
        ],
      ),
    );
  }

  Widget _likedSection(BuildContext context) {
    final s = context.s;
    final svgs = context.appSvgs;
    final options = [
      (_Liked.master, svgs.award, s.likedMaster),
      (_Liked.polite, svgs.smile, s.likedPoliteShort),
      (_Liked.quality, svgs.diamond, s.likedQuality),
      (_Liked.fast, svgs.fast, s.likedFast),
      (_Liked.price, svgs.priceTag, s.likedCheap),
      (_Liked.recommend, svgs.thumbsUp, s.likedRecommend),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHead(title: s.whatLiked, hint: s.likedHint),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - 10) / 2;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final (value, icon, label) in options)
                  SizedBox(
                    width: width,
                    child: _LikedOption(
                      icon: icon,
                      label: label,
                      selected: _liked.contains(value),
                      onTap: () => setState(() {
                        if (!_liked.remove(value)) _liked.add(value);
                      }),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _commentSection(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHead(title: s.commentLabel, hint: s.optional),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _comment,
                minLines: 2,
                maxLines: 5,
                maxLength: _maxComment,
                onChanged: (_) => setState(() {}),
                style: TextStyle(fontSize: 14, height: 20 / 14, color: c.textPrimary),
                decoration: InputDecoration(
                  isCollapsed: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  counterText: '',
                  hintText: s.reviewCommentHint,
                  hintStyle: TextStyle(fontSize: 14, color: c.hint),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${_comment.text.length}/$_maxComment',
                textAlign: TextAlign.end,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c.hint),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _addPhotos() async {
    final left = _maxPhotos - _photos.length;
    if (left <= 0) return;
    FocusScope.of(context).unfocus();
    final source = await showModalBottomSheet<_PhotoSource>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (_) => _AddPhotoSheet(left: left, max: _maxPhotos),
    );
    if (source == null || !mounted) return;
    final picker = sl<ImagePickerService>();
    final List<String> picked;
    if (source == _PhotoSource.camera) {
      final file = await picker.pickImageFromCamera();
      picked = file == null ? const [] : [file.path];
    } else {
      final files = await picker.pickMultipleImages(limit: left);
      picked = files.map((f) => f.path).toList();
    }
    if (picked.isEmpty || !mounted) return;
    setState(() => _photos.addAll(picked.take(_maxPhotos - _photos.length)));
  }

  /// "Rasmlar" bloki (dizayn 5.5): 64×64 rasmlar, ✕, "Qo'shish".
  Widget _photosSection(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHead(
          title: s.photosTitle,
          hint: s.photosOptionalCount(_photos.length, _maxPhotos),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < _photos.length; i++)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      GestureDetector(
                        onTap: () => PhotoViewerPage.open(
                          context,
                          photos: List.of(_photos),
                          initialIndex: i,
                        ),
                        child: AppPhoto(_photos[i], cacheWidth: 192),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => setState(() => _photos.removeAt(i)),
                          child: Container(
                            width: 20,
                            height: 20,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.c000000.withValues(alpha: 0.6),
                              shape: BoxShape.circle,
                            ),
                            child: AppSvgIcon(
                              context.appSvgs.closeSmall,
                              size: 14,
                              color: AppColors.cFFFFFF,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (_photos.length < _maxPhotos)
              GestureDetector(
                onTap: _addPhotos,
                child: CustomPaint(
                  painter: DashedBorderPainter(color: c.primary, radius: 12, dash: 4, gap: 3),
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: c.primary.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppSvgIcon(context.appSvgs.camera, size: 20, color: c.primary),
                        const SizedBox(height: 4),
                        Text(
                          s.addPhotoShort,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: c.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          s.photoFormatHint,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c.hint),
        ),
      ],
    );
  }
}

/// Rasm manbai: kamera yoki galereya (dizayn 5.5b).
enum _PhotoSource { camera, gallery }

/// "Rasm qo'shish" oynasi (dizayn 5.5b).
class _AddPhotoSheet extends StatelessWidget {
  final int left;
  final int max;

  const _AddPhotoSheet({required this.left, required this.max});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    Widget option(String icon, String title, String subtitle, _PhotoSource value) => Material(
          color: c.surfaceSecondary,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => Navigator.of(context).pop(value),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                    child: AppSvgIcon(icon, size: 20, color: c.primary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(subtitle, style: TextStyle(fontSize: 12, color: c.textSecondary)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  AppSvgIcon(context.appSvgs.arrowRight, size: 18, color: c.hint),
                ],
              ),
            ),
          ),
        );

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.addPhotoTitle,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.textPrimary),
            ),
            const SizedBox(height: 4),
            Text(
              s.addPhotoLeft(left, max),
              style: TextStyle(fontSize: 13, color: c.textSecondary),
            ),
            const SizedBox(height: 14),
            option(context.appSvgs.camera, s.takePhoto, s.takePhotoOfWork, _PhotoSource.camera),
            const SizedBox(height: 14),
            option(context.appSvgs.image, s.pickFromGallery, s.pickSeveralHint,
                _PhotoSource.gallery),
            const SizedBox(height: 14),
            AppButton.outline(
              label: s.cancel,
              expand: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHead extends StatelessWidget {
  final String title;
  final String hint;

  const _SectionHead({required this.title, required this.hint});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.textPrimary),
          ),
        ),
        Text(
          hint,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.textSecondary),
        ),
      ],
    );
  }
}

/// Usta: avatar, ism ✓, "Santexnik · Xizmat nomi", "#JB-… · Bajarildi".
class _MasterHeader extends StatelessWidget {
  final MyOrderEntity order;

  const _MasterHeader({required this.order});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final master = order.master;
    final subtitle = [
      if (master != null && master.specialty.isNotEmpty) master.specialty,
      order.serviceTitle,
    ].join(' · ');
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: c.primaryLight, shape: BoxShape.circle),
          child: Text(
            master?.initial ?? '?',
            style: TextStyle(fontSize: 29, fontWeight: FontWeight.w700, color: c.primary),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                master?.name ?? order.serviceTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c.textPrimary),
              ),
            ),
            if (master?.verified ?? false) ...[
              const SizedBox(width: 4),
              AppSvgIcon(context.appSvgs.verified, size: 16, tint: false),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.textSecondary),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: c.success.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppSvgIcon(context.appSvgs.check, size: 12, color: c.success),
              const SizedBox(width: 4),
              Text(
                s.orderDoneBadge(order.number),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.success),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LikedOption extends StatelessWidget {
  final String icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LikedOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? c.primary.withValues(alpha: 0.08) : c.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? c.primary : c.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? c.primary.withValues(alpha: 0.14) : c.surfaceSecondary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: AppSvgIcon(
                icon,
                size: 18,
                color: selected ? c.primary : c.textPrimary,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  height: 15 / 12,
                  letterSpacing: -0.12,
                  fontWeight: FontWeight.w600,
                  color: selected ? c.primary : c.textPrimary,
                ),
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              Container(
                width: 18,
                height: 18,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
                child: AppSvgIcon(context.appSvgs.check, size: 11, color: Colors.white),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "Rahmat! Bahoingiz qabul qilindi" (dizayn 5.7).
class _SuccessView extends StatelessWidget {
  final MyOrderEntity order;
  final int stars;

  const _SuccessView({required this.order, required this.stars});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.myOrders);
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          centerTitle: true,
          title: Text(s.rateServiceTitle),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Container(
                  width: 120,
                  height: 120,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.warning.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Container(
                    width: 84,
                    height: 84,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.warning.withValues(alpha: 0.22),
                      shape: BoxShape.circle,
                    ),
                    child: AppSvgIcon(context.appSvgs.starBold, size: 40, color: c.warning),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  s.ratingAccepted,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: c.textPrimary),
                ),
                const SizedBox(height: 14),
                Text(
                  s.ratingAcceptedHint,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, height: 20 / 14, color: c.textSecondary),
                ),
                const SizedBox(height: 14),
                OrderRatingStars(value: stars, size: 24, spacing: 6),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppButton(
                  label: s.backToHome,
                  onPressed: () => context.go(AppRoutes.home),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
