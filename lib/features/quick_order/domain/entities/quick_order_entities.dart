import '../../../../src.dart';

/// Viloyat / shahar yoki tuman (`GET /public/regions/regions`,
/// `GET /public/regions/districts?region_id=`).
class QuickOrderPlace extends Equatable {
  final int id;
  final String nameUz;
  final String nameRu;
  final String nameEn;

  const QuickOrderPlace({
    required this.id,
    required this.nameUz,
    required this.nameRu,
    required this.nameEn,
  });

  String nameOf(String lang) => switch (lang) {
        'ru' => nameRu.isNotEmpty ? nameRu : nameUz,
        'en' => nameEn.isNotEmpty ? nameEn : nameUz,
        AppLocale.uzCyrl => UzCyrillic.convert(nameUz),
        _ => nameUz,
      };

  @override
  List<Object?> get props => [id, nameUz, nameRu, nameEn];
}

/// `POST /tezkor/orders` javobi.
class QuickOrderResult extends Equatable {
  /// `data.order_id` (`JB-{id}`).
  final int? orderId;

  /// `data.group_key` — ustalarga tarqatish guruhi (ilovada ko'rsatilmaydi).
  final String? groupKey;

  /// `data.duplicate = true` — shu kategoriyaga 10 daqiqa ichida ariza
  /// yuborilgan; yangisi yaratilmadi, avvalgisi qaytdi.
  final bool duplicate;

  /// Server xabari (`message`).
  final String message;

  const QuickOrderResult({
    this.orderId,
    this.groupKey,
    this.duplicate = false,
    this.message = '',
  });

  @override
  List<Object?> get props => [orderId, groupKey, duplicate, message];
}
