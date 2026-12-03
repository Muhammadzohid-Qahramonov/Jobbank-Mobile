import '../../../../src.dart';

enum NotificationType { order, promo, system }

/// Bildirishnomaning aniq turi — ikonka va rang shu bo'yicha tanlanadi.
enum AppNotificationKind {
  /// Buyurtma tasdiqlandi — 📅 ko'k.
  orderConfirmed,

  /// Usta yo'lda — 🛡 yashil.
  masterOnTheWay,

  /// Xizmatni baholang — ⭐ sariq.
  rateService,

  /// Aksiya/chegirma — ⚡ ko'k (info).
  promo,

  /// Ariza qabul qilindi — ✓ yashil.
  requestAccepted,

  /// Boshqa tizim xabarlari — ℹ️.
  system,

  /// Buyurtma bajarildi — ishni baholang (yulduzlar + "Baholash") — ⭐.
  rateRequest,

  /// Mutaxassis biriktirildi (usta kartasi + "Qo'ng'iroq") — 👤+ ko'k.
  masterAssigned,

  /// Buyurtma bajarildi (baho berilgan / rahmat) — ✓ yashil.
  orderCompleted,

  /// Mutaxassis buyurtmani bekor qildi ("Boshqa mutaxassis topish") — ✕ qizil.
  orderCancelled,

  /// "Xabar bering" obunasi: usta bo'shadi — bosilganda xizmat sahifasi.
  serviceAvailable,
}

/// Bildirishnomadagi usta (mutaxassis biriktirilganda).
class NotificationMaster extends Equatable {
  final String name;
  final double rating;
  final String specialty;
  final String phone;

  /// Usta avatari (to'liq URL) — bo'lmasa bosh harf.
  final String? avatar;

  const NotificationMaster({
    required this.name,
    this.rating = 0,
    this.specialty = '',
    this.phone = '',
    this.avatar,
  });

  String get initial => name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

  @override
  List<Object?> get props => [name, rating, specialty, phone, avatar];
}

class NotificationEntity extends Equatable {
  final int id;
  final NotificationType type;
  final AppNotificationKind kind;
  final String titleUz;
  final String titleRu;
  final String titleEn;
  final String bodyUz;
  final String bodyRu;
  final String bodyEn;
  final DateTime createdAt;
  final bool isRead;

  /// Bog'liq buyurtma raqami ("JB-20482").
  final String? orderNumber;

  /// Biriktirilgan usta (karta ko'rsatiladi).
  final NotificationMaster? master;

  /// Mijoz qo'ygan baho (1..5).
  final int? rating;

  /// Bog'liq xizmat (`service_available`).
  final int? serviceId;

  /// Kim bekor qildi (`order_cancelled`): `client` / `provider` / `admin`.
  final String? canceledBy;

  /// Bog'liq amal bajarilgan (`action_done`): baho berilgan, buyurtma bekor
  /// qilingan va h.k. — tugmalar ko'rsatilmaydi.
  final bool actionDone;

  /// Buyurtmaning HOZIRGI holati (`order_status`, `GET /user/orders` dagi
  /// `status` bilan bir xil).
  final String? orderStatus;

  /// Xizmat / aksiya rasmi (`data.image`).
  final String? image;

  const NotificationEntity({
    required this.id,
    required this.type,
    this.kind = AppNotificationKind.system,
    required this.titleUz,
    required this.titleRu,
    required this.titleEn,
    required this.bodyUz,
    required this.bodyRu,
    required this.bodyEn,
    required this.createdAt,
    this.isRead = false,
    this.orderNumber,
    this.master,
    this.rating,
    this.serviceId,
    this.canceledBy,
    this.actionDone = false,
    this.orderStatus,
    this.image,
  });

  String titleOf(String lang) => _pick(lang, titleUz, titleRu, titleEn);

  String bodyOf(String lang) => _pick(lang, bodyUz, bodyRu, bodyEn);

  static String _pick(String lang, String uz, String ru, String en) => switch (lang) {
        'ru' => ru.isNotEmpty ? ru : uz,
        'en' => en.isNotEmpty ? en : uz,
        AppLocale.uzCyrl => UzCyrillic.convert(uz),
        _ => uz,
      };

  NotificationEntity copyWith({bool? isRead}) => NotificationEntity(
        id: id,
        type: type,
        kind: kind,
        titleUz: titleUz,
        titleRu: titleRu,
        titleEn: titleEn,
        bodyUz: bodyUz,
        bodyRu: bodyRu,
        bodyEn: bodyEn,
        createdAt: createdAt,
        isRead: isRead ?? this.isRead,
        orderNumber: orderNumber,
        master: master,
        rating: rating,
        serviceId: serviceId,
        canceledBy: canceledBy,
        actionDone: actionDone,
        orderStatus: orderStatus,
        image: image,
      );

  @override
  List<Object?> get props =>
      [
        id, type, kind, titleUz, bodyUz, createdAt, isRead, orderNumber, master, rating,
        serviceId, canceledBy, actionDone, orderStatus, image,
      ];
}
