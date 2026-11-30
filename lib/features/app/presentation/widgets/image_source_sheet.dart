import '../../../../src.dart';

/// Rasm manbai (dizayn 6.9 — "Profil rasmi" oynasi).
enum ImageSourceChoice { camera, gallery, delete }

/// Kamera / galereya (va ixtiyoriy "Rasmni o'chirish") tanlash oynasi.
class ImageSourceSheet extends StatelessWidget {
  final String title;
  final bool showDelete;

  const ImageSourceSheet({super.key, required this.title, this.showDelete = false});

  static Future<ImageSourceChoice?> show(
    BuildContext context, {
    required String title,
    bool showDelete = false,
  }) {
    return showModalBottomSheet<ImageSourceChoice>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (_) => ImageSourceSheet(title: title, showDelete: showDelete),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: SheetHeader(title: title, showClose: true),
            ),
            const SizedBox(height: 8),
            _Option(
              icon: context.appSvgs.camera,
              color: c.primary,
              title: s.takePhoto,
              subtitle: s.takePhotoHint,
              onTap: () => Navigator.of(context).pop(ImageSourceChoice.camera),
            ),
            const SizedBox(height: 8),
            _Option(
              icon: context.appSvgs.image,
              color: c.success,
              title: s.pickFromGallery,
              subtitle: s.pickFromGalleryHint,
              onTap: () => Navigator.of(context).pop(ImageSourceChoice.gallery),
            ),
            if (showDelete) ...[
              const SizedBox(height: 8),
              _Option(
                icon: context.appSvgs.delete,
                color: c.danger,
                title: s.deletePhoto,
                titleColor: c.danger,
                onTap: () => Navigator.of(context).pop(ImageSourceChoice.delete),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  final String icon;
  final Color color;
  final String title;
  final String? subtitle;
  final Color? titleColor;
  final VoidCallback onTap;

  const _Option({
    required this.icon,
    required this.color,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Material(
      color: c.surfaceSecondary,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: AppSvgIcon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        height: 18 / 15,
                        fontWeight: FontWeight.w600,
                        color: titleColor ?? c.textPrimary,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 12,
                          height: 15 / 12,
                          fontWeight: FontWeight.w500,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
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

/// Tanlangan manbadan rasm olish (kamera yoki galereya).
Future<XFile?> pickImageFrom(ImageSourceChoice choice, {double? maxSize, int? quality}) {
  final picker = sl<ImagePickerService>();
  return switch (choice) {
    ImageSourceChoice.camera => picker.pickImageFromCamera(maxSize: maxSize, quality: quality),
    ImageSourceChoice.gallery => picker.pickImageFromGallery(maxSize: maxSize, quality: quality),
    ImageSourceChoice.delete => Future.value(null),
  };
}
