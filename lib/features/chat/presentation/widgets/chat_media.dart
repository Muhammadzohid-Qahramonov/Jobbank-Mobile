import '../../../../src.dart';

/// Bitta xabarda yuborish mumkin bo'lgan rasm/video soni (dizayn 5.9b).
const int kChatMediaLimit = 3;

/// Bitta fayl hajmi chegarasi (server: ≤ 20 MB).
const int kChatMaxFileBytes = 20 * 1024 * 1024;

const _videoExtensions = {'mp4', 'mov', 'm4v', '3gp', 'webm', 'mkv', 'avi'};

/// Galereyadan tanlangan fayldan [ChatAttachment] yasaydi.
ChatAttachment chatAttachmentFromFile(XFile file) {
  final mime = file.mimeType ?? '';
  final ext = file.path.split('.').last.toLowerCase();
  final isVideo = mime.startsWith('video/') || _videoExtensions.contains(ext);
  // API: video davomiyligi va muqovasi serverdan (yoki video_thumbnail paketi bilan) olinadi.
  return ChatAttachment(path: file.path, isVideo: isVideo);
}

/// Rasm/video muqovasi: `assets/...`, URL yoki qurilmadagi fayl.
/// Qurilmadagi videoning muqovasi yo'q — to'q fon va 🎬 belgisi ko'rsatiladi.
class ChatMediaImage extends StatelessWidget {
  final ChatAttachment attachment;

  const ChatMediaImage({super.key, required this.attachment});

  @override
  Widget build(BuildContext context) {
    final a = attachment;
    Widget fallback() => ColoredBox(
          color: const Color(0xFF1F2937),
          child: Center(
            child: AppSvgIcon(
              a.isVideo ? context.appSvgs.video : context.appSvgs.image,
              size: 22,
              color: AppColors.cFFFFFF.withValues(alpha: 0.7),
            ),
          ),
        );
    final thumb = a.thumbnail;
    if (a.isVideo && thumb != null && thumb.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: thumb,
        fit: BoxFit.cover,
        memCacheWidth: 300,
        placeholder: (_, __) => const ColoredBox(color: Color(0xFF1F2937)),
        errorWidget: (_, __, ___) => fallback(),
      );
    }
    if (a.isVideo && a.isNetwork) return fallback();
    if (a.isAsset) {
      return Image.asset(a.path, fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback());
    }
    if (a.isNetwork) {
      // Suhbatdagi kichik rasm (74 px) — to'liq o'lchamda emas (ko'rish
      // oynasida asl rasm). Diskda keshlanadi: chat qayta ochilganda yana
      // yuklanmaydi.
      return CachedNetworkImage(
        imageUrl: a.path,
        fit: BoxFit.cover,
        memCacheWidth: 300,
        placeholder: (_, __) => const ColoredBox(color: Color(0xFF1F2937)),
        errorWidget: (_, __, ___) => fallback(),
      );
    }
    if (a.isVideo) return fallback();
    return Image.file(
      File(a.path),
      fit: BoxFit.cover,
      cacheWidth: 300,
      errorBuilder: (_, __, ___) => fallback(),
    );
  }
}

/// Video davomiyligi belgisi: 🎬 0:24 (qora 55% fon).
class ChatMediaDuration extends StatelessWidget {
  final String? label;
  final double iconSize;
  final double fontSize;
  final EdgeInsets padding;
  final double radius;

  const ChatMediaDuration({
    super.key,
    required this.label,
    this.iconSize = 10,
    this.fontSize = 9,
    this.padding = const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
    this.radius = 6,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSvgIcon(context.appSvgs.video, size: iconSize, color: AppColors.cFFFFFF),
          if (label != null) ...[
            SizedBox(width: iconSize < 10 ? 2 : 3),
            Text(
              label!,
              style: TextStyle(
                fontSize: fontSize,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: AppColors.cFFFFFF,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Xabar ichidagi rasm/video (74×74, r10). Videoda soya, ▶ va davomiylik.
class ChatMediaTile extends StatelessWidget {
  final ChatAttachment attachment;
  final double size;

  const ChatMediaTile({super.key, required this.attachment, this.size = 74});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ChatMediaImage(attachment: attachment),
            if (attachment.isVideo) ...[
              ColoredBox(color: Colors.black.withValues(alpha: 0.32)),
              Center(
                child: Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.cFFFFFF.withValues(alpha: 0.92),
                    shape: BoxShape.circle,
                  ),
                  child: AppSvgIcon(context.appSvgs.playBold, size: 16, color: c.primary),
                ),
              ),
              Positioned(
                left: 5,
                bottom: 5,
                child: ChatMediaDuration(label: attachment.durationLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Yuborishdan oldingi tanlangan media qatori (dizayn 5.9c): 68×68 muqovalar,
/// ✕ tugmasi, "3 / 3" va "2 rasm, 1 video".
class ChatMediaPreview extends StatelessWidget {
  final List<ChatAttachment> items;
  final ValueChanged<int> onRemove;

  const ChatMediaPreview({super.key, required this.items, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final videos = items.where((e) => e.isVideo).length;
    return SizedBox(
      height: 68,
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 68,
                height: 68,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ChatMediaImage(attachment: items[i]),
                    if (items[i].isVideo)
                      Positioned(
                        left: 4,
                        bottom: 4,
                        child: ChatMediaDuration(
                          label: items[i].durationLabel,
                          iconSize: 9,
                          fontSize: 8,
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                          radius: 5,
                        ),
                      ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => onRemove(i),
                        child: Container(
                          width: 20,
                          height: 20,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.6),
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
          ],
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${items.length} / $kChatMediaLimit',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.primary),
                ),
                const SizedBox(height: 2),
                Text(
                  s.mediaSummaryShort(items.length - videos, videos),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: c.textSecondary,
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

/// "Rasm va video" oynasi (dizayn 5.9b): kamera, galereya va tanlanganlar
/// (raqamli belgi bilan). Ko'pi bilan [kChatMediaLimit] ta.
///
/// Natija — yangi tanlangan media ro'yxati (bekor qilinsa `null`).
class ChatMediaPickerSheet extends StatefulWidget {
  /// Allaqachon tanlanganlar (oldindan ko'rish qatoridagi).
  final List<ChatAttachment> initial;

  const ChatMediaPickerSheet({super.key, this.initial = const []});

  static Future<List<ChatAttachment>?> show(
    BuildContext context, {
    List<ChatAttachment> initial = const [],
  }) {
    return showGlassSheet<List<ChatAttachment>>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ChatMediaPickerSheet(initial: initial),
    );
  }

  @override
  State<ChatMediaPickerSheet> createState() => _ChatMediaPickerSheetState();
}

class _ChatMediaPickerSheetState extends State<ChatMediaPickerSheet> {
  late final _picker = MediaPickerCubit(widget.initial);

  /// Sessiyada olingan barcha media (tanlanmaganlari ham).
  List<ChatAttachment> get _items => _picker.state.items;

  /// Tanlanganlar tartibi bo'yicha.
  List<ChatAttachment> get _selected => _picker.state.selected;

  bool get _full => _picker.state.full;

  @override
  void dispose() {
    _picker.close();
    super.dispose();
  }

  static int _sizeOf(ChatAttachment a) {
    if (a.isNetwork || a.isAsset) return 0;
    try {
      return File(a.path).lengthSync();
    } catch (_) {
      return 0;
    }
  }

  void _add(List<ChatAttachment> picked) {
    // Server: har bir fayl ≤ 20 MB.
    final fits = picked.where((a) => _sizeOf(a) <= kChatMaxFileBytes).toList();
    if (fits.length < picked.length) AppToast.warning(context, context.s.chatFileTooLarge);
    if (fits.isEmpty) return;
    _picker.add(fits);
  }

  Future<void> _camera() async {
    if (_full) return;
    final file = await sl<ImagePickerService>().pickImageFromCamera();
    if (file != null && mounted) _add([chatAttachmentFromFile(file)]);
  }

  Future<void> _gallery() async {
    if (_full) return;
    final files = await sl<ImagePickerService>().pickMultipleMedia(
      limit: kChatMediaLimit - _selected.length,
    );
    if (files.isNotEmpty && mounted) _add(files.map(chatAttachmentFromFile).toList());
  }

  void _toggle(ChatAttachment a) => _picker.toggle(a);

  @override
  Widget build(BuildContext context) => BlocBuilder<MediaPickerCubit, MediaPickerState>(
        bloc: _picker,
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final warning = context.color.warning;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.8;

    Widget actionTile(String icon, String label, VoidCallback onTap) => Opacity(
          opacity: _full ? 0.4 : 1,
          child: Material(
            color: c.surfaceSecondary,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: _full ? null : onTap,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppSvgIcon(icon, size: 26, color: c.primary),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      s.mediaTitle,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _selected.isEmpty ? c.primaryLight : c.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      s.mediaSelected(_selected.length, kChatMediaLimit),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _selected.isEmpty ? c.primary : AppColors.cFFFFFF,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: warning.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    AppSvgIcon(context.appSvgs.infoBold, size: 16, color: warning),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.mediaLimitHint(kChatMediaLimit),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 3,
                  mainAxisSpacing: 5,
                  crossAxisSpacing: 5,
                  children: [
                    actionTile(context.appSvgs.camera, s.cameraTile, _camera),
                    actionTile(context.appSvgs.image, s.galleryTile, _gallery),
                    for (final a in _items)
                      _PickerItem(
                        attachment: a,
                        index: _selected.indexOf(a),
                        disabled: _full && !_selected.contains(a),
                        onTap: () => _toggle(a),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  SizedBox(
                    width: 120,
                    child: AppButton(
                      label: s.cancel,
                      variant: AppButtonVariant.outline,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      label: s.chooseCount(_selected.length),
                      expand: true,
                      onPressed: _selected.isEmpty
                          ? null
                          : () => Navigator.of(context).pop(List.of(_selected)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerItem extends StatelessWidget {
  final ChatAttachment attachment;

  /// Tanlanish tartibi (0 dan), tanlanmagan bo'lsa -1.
  final int index;
  final bool disabled;
  final VoidCallback onTap;

  const _PickerItem({
    required this.attachment,
    required this.index,
    required this.disabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final selected = index >= 0;
    return GestureDetector(
      onTap: disabled ? null : onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ChatMediaImage(attachment: attachment),
            if (attachment.isVideo)
              Positioned(
                left: 6,
                bottom: 6,
                child: ChatMediaDuration(
                  label: attachment.durationLabel,
                  iconSize: 11,
                  fontSize: 10,
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                ),
              ),
            // Figma 5.9b: yorug' — oq 55%, tungi — #0A0F1F 60%.
            if (disabled)
              ColoredBox(
                color: context.isDarkMode
                    ? AppColors.c0A0F1F.withValues(alpha: 0.60)
                    : AppColors.cFFFFFF.withValues(alpha: 0.55),
              ),
            if (selected)
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: c.primary, width: 3),
                ),
              ),
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? c.primary : Colors.black.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.cFFFFFF, width: 2),
                ),
                child: selected
                    ? Text(
                        '${index + 1}',
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1,
                          fontWeight: FontWeight.w700,
                          color: AppColors.cFFFFFF,
                        ),
                      )
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
