
import '../../src.dart';
@lazySingleton
class ImagePickerService{
  late final ImagePicker _picker;

  ImagePickerService({required ImagePicker picker}) : _picker = picker;

  // ==================== IMAGE PICKERS ====================

  /// [maxSize] / [quality] berilsa rasm kichraytiriladi (masalan, avatar
  /// uchun — server 2 MB gacha qabul qiladi).
  Future<XFile?> pickImageFromGallery({double? maxSize, int? quality}) async {
    return await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: maxSize,
      maxHeight: maxSize,
      imageQuality: quality,
    );
  }

  Future<XFile?> pickImageFromCamera({double? maxSize, int? quality}) async {
    return await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: maxSize,
      maxHeight: maxSize,
      imageQuality: quality,
    );
  }

  /// Galereyadan bir nechta rasm (baholash, dizayn 5.5b). [limit] — ko'pi bilan.
  Future<List<XFile>> pickMultipleImages({int? limit}) async {
    if (limit != null && limit < 1) return const [];
    if (limit == 1) {
      final file = await _picker.pickImage(source: ImageSource.gallery);
      return file == null ? const [] : [file];
    }
    return await _picker.pickMultiImage(limit: limit);
  }

  /// Galereyadan bir nechta rasm/video (chat, dizayn 5.9b). [limit] — ko'pi bilan.
  Future<List<XFile>> pickMultipleMedia({int? limit}) async {
    if (limit != null && limit < 1) return const [];
    if (limit == 1) {
      final file = await _picker.pickMedia();
      return file == null ? const [] : [file];
    }
    return await _picker.pickMultipleMedia(limit: limit);
  }

  // ==================== VIDEO PICKERS ====================

  Future<XFile?> pickVideoFromGallery() async {
    return await _picker.pickVideo(source: ImageSource.gallery);
  }

  Future<XFile?> pickVideoFromCamera() async {
    return await _picker.pickVideo(source: ImageSource.camera);
  }

  // ==================== LOST DATA (ANDROID) ====================

  Future<LostDataResponse> retrieveLostData() async {
    return await _picker.retrieveLostData();
  }


}