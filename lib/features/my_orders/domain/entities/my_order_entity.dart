import '../../../../src.dart';

/// Buyurtma holati (dizayn 5.1–5.3): Qabul qilindi → Mutaxassis biriktirildi →
/// Ish boshlandi → Bajarildi. Kun/vaqt tanlanmaydi — buyurtma darhol
/// xizmat egasi (ustaga) yuboriladi.
enum MyOrderStatus {
  /// Qabul qilindi, usta tasdiqlashi kutilmoqda — sariq.
  accepted,

  /// Mutaxassis biriktirildi (usta tasdiqladi) — ko'k.
  assigned,

  /// Ish boshlandi — sariq.
  inProgress,

  /// Bajarildi — yashil.
  completed,

  /// Bekor qilingan — qizil.
  cancelled;

  bool get isActive => this == accepted || this == assigned || this == inProgress;

  /// Usta biriktirilgan va ish hali tugamagan — chat va qo'ng'iroq ochiq.
  bool get hasMaster => this == assigned || this == inProgress;

  /// Mutaxassis buyurtmani tasdiqlagan — qo'ng'iroq va chat mumkin
  /// ("Qabul qilindi" va "Bekor qilindi" holatlarida yo'q).
  bool get canContactMaster => this == assigned || this == inProgress || this == completed;

  /// Kartadagi progress (0..1).
  double get progress => switch (this) {
        accepted => 0.1,
        assigned => 0.4,
        inProgress => 0.7,
        completed => 1,
        cancelled => 0,
      };

  /// Holat bosqichi (0 — Qabul qilindi, 1 — Mutaxassis biriktirildi,
  /// 2 — Ish boshlandi, 3 — Bajarildi).
  int get step => switch (this) {
        accepted => 0,
        assigned => 1,
        inProgress => 2,
        completed => 3,
        cancelled => 0,
      };
}

/// Mijoz tanlaydigan bekor qilish sabablari (dizayn 5.12).
enum MyOrderCancelReason { masterLate, foundAnother, wrongOrder, plansChanged, other }

/// Buyurtma kim tomonidan, qachon va nima sababdan bekor qilingani
/// (dizayn 5.10, 5.11, 5.13).
class MyOrderCancellation extends Equatable {
  /// `true` — mutaxassis bekor qildi, `false` — mijozning o'zi.
  final bool byMaster;

  /// Mijoz tanlagan sabab (mutaxassis bekor qilganda — `null`).
  final MyOrderCancelReason? reason;

  /// Izoh (mutaxassis yozgan sabab yoki mijoz izohi).
  final String comment;
  final DateTime at;

  const MyOrderCancellation({
    required this.byMaster,
    this.reason,
    this.comment = '',
    required this.at,
  });

  @override
  List<Object?> get props => [byMaster, reason, comment, at];
}

/// Buyurtmani bajarayotgan usta.
class MyOrderMaster extends Equatable {
  final int? id;
  final String name;
  final double rating;
  final String specialty;
  final String phone;
  final bool verified;

  const MyOrderMaster({
    this.id,
    required this.name,
    this.rating = 0,
    this.specialty = '',
    this.phone = '',
    this.verified = true,
  });

  String get initial => name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

  @override
  List<Object?> get props => [id, name, rating, specialty, phone, verified];
}

/// "Buyurtmalarim" bo'limidagi bitta buyurtma.
class MyOrderEntity extends Equatable {
  /// Buyurtma raqami, masalan `JB-20482`.
  final String number;
  final MyOrderStatus status;
  final String serviceTitle;

  /// Kartadagi ikkinchi qator: "Santexnik xizmati".
  final String categoryTitle;
  final CategoryEntity? category;
  final int? serviceId;

  /// Tezkor ariza orqali berilgan buyurtma.
  final bool isQuick;

  /// Buyurtma berilgan (yakunlanganlarda — bajarilgan) vaqt.
  final DateTime? date;

  /// Davomiyligi, masalan "3 soat".
  final String? duration;

  /// Ish boshlangan vaqt ("ish 09:20 da boshlandi").
  final DateTime? startedAt;

  /// Manzil nomi ("Uy", "Ish") — kartada "Uy — Chilonzor, ..." ko'rinishida.
  final String addressTitle;

  /// Qisqa manzil (kartada).
  final String address;

  /// To'liq manzil (tafsilotda).
  final String fullAddress;
  final String phone;
  final String comment;
  final int price;
  final int callFee;
  final MyOrderMaster? master;

  /// Mijoz qo'ygan baho (1..5), baholanmagan bo'lsa `null`.
  final int? myRating;

  /// Bekor qilingan buyurtma tafsilotlari.
  final MyOrderCancellation? cancellation;

  const MyOrderEntity({
    required this.number,
    required this.status,
    required this.serviceTitle,
    this.categoryTitle = '',
    this.category,
    this.serviceId,
    this.isQuick = false,
    this.date,
    this.duration,
    this.startedAt,
    this.addressTitle = '',
    this.address = '',
    this.fullAddress = '',
    this.phone = '',
    this.comment = '',
    this.price = 0,
    this.callFee = 0,
    this.master,
    this.myRating,
    this.cancellation,
  });

  int get total => price + callFee;

  /// "Uy — Chilonzor, Bunyodkor ko'chasi, 12-uy".
  String get addressLine =>
      addressTitle.isEmpty ? address : '$addressTitle — $address';

  MyOrderEntity copyWith({
    MyOrderStatus? status,
    int? myRating,
    MyOrderCancellation? cancellation,
  }) {
    return MyOrderEntity(
      number: number,
      status: status ?? this.status,
      serviceTitle: serviceTitle,
      categoryTitle: categoryTitle,
      category: category,
      serviceId: serviceId,
      isQuick: isQuick,
      date: date,
      duration: duration,
      startedAt: startedAt,
      addressTitle: addressTitle,
      address: address,
      fullAddress: fullAddress,
      phone: phone,
      comment: comment,
      price: price,
      callFee: callFee,
      master: master,
      myRating: myRating ?? this.myRating,
      cancellation: cancellation ?? this.cancellation,
    );
  }

  @override
  List<Object?> get props => [
        number,
        status,
        serviceTitle,
        categoryTitle,
        category,
        serviceId,
        isQuick,
        date,
        duration,
        startedAt,
        addressTitle,
        address,
        fullAddress,
        phone,
        comment,
        price,
        callFee,
        master,
        myRating,
        cancellation,
      ];
}
