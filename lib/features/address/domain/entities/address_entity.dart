import '../../../../src.dart';

/// Foydalanuvchining saqlangan manzili.
class AddressEntity extends Equatable {
  final String id;

  /// Qisqa nom: "Uy", "Ish" va h.k.
  final String title;

  /// Xaritadan aniqlangan manzil matni.
  final String address;
  final GeoPoint point;
  final String? apartment;
  final String? entrance;
  final String? floor;
  final String? comment;
  final bool isDefault;

  const AddressEntity({
    required this.id,
    required this.title,
    required this.address,
    required this.point,
    this.apartment,
    this.entrance,
    this.floor,
    this.comment,
    this.isDefault = false,
  });

  AddressEntity copyWith({
    String? id,
    String? title,
    String? address,
    GeoPoint? point,
    String? apartment,
    String? entrance,
    String? floor,
    String? comment,
    bool? isDefault,
  }) {
    return AddressEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      address: address ?? this.address,
      point: point ?? this.point,
      apartment: apartment ?? this.apartment,
      entrance: entrance ?? this.entrance,
      floor: floor ?? this.floor,
      comment: comment ?? this.comment,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  List<Object?> get props =>
      [id, title, address, point, apartment, entrance, floor, comment, isDefault];
}
