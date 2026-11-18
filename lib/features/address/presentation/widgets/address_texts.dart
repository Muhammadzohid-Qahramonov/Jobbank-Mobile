import '../../../../src.dart';

/// Manzil bilan bog'liq matnlarni yig'ish.
abstract class AddressTexts {
  /// "Xonadon 12, Podyezd 3, Qavat 5".
  static String details(BuildContext context, AddressEntity a) {
    final s = context.s;
    return [
      if (_has(a.apartment)) '${s.apartment} ${a.apartment}',
      if (_has(a.entrance)) '${s.entrance} ${a.entrance}',
      if (_has(a.floor)) '${s.floor} ${a.floor}',
    ].join(', ');
  }

  /// Buyurtmaga yuboriladigan to'liq manzil.
  static String full(BuildContext context, AddressEntity a) {
    final extra = details(context, a);
    final comment = _has(a.comment) ? ' (${a.comment})' : '';
    return extra.isEmpty ? '${a.address}$comment' : '${a.address}, $extra$comment';
  }

  /// Kartadagi qisqa ko'rinish: "Chilonzor tumani, ..., 12-uy, 45-xonadon".
  static String short(BuildContext context, AddressEntity a) {
    final s = context.s;
    final parts = [
      a.address,
      if (_has(a.apartment)) s.apartmentShort(a.apartment!.trim()),
    ];
    return parts.join(', ');
  }

  static String locationError(BuildContext context, LocationErrorReason reason) {
    final s = context.s;
    switch (reason) {
      case LocationErrorReason.serviceDisabled:
        return s.locationServiceDisabled;
      case LocationErrorReason.permissionDenied:
      case LocationErrorReason.permissionDeniedForever:
        return s.locationPermissionDenied;
      case LocationErrorReason.unknown:
        return s.locationUnknownError;
    }
  }

  static bool _has(String? v) => v != null && v.trim().isNotEmpty;
}
