import '../../../../src.dart';

class AddressModel extends AddressEntity {
  const AddressModel({
    required super.id,
    required super.title,
    required super.address,
    required super.point,
    super.apartment,
    super.entrance,
    super.floor,
    super.comment,
    super.isDefault,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: jsonString(json['id']),
      title: jsonString(json['title']),
      address: jsonString(json['address']),
      point: GeoPoint(jsonDouble(json['lat']), jsonDouble(json['lng'])),
      apartment: jsonStringOrNull(json['apartment']),
      entrance: jsonStringOrNull(json['entrance']),
      floor: jsonStringOrNull(json['floor']),
      comment: jsonStringOrNull(json['comment']),
      isDefault: jsonBool(json['is_default']),
    );
  }

  factory AddressModel.fromEntity(AddressEntity e) {
    if (e is AddressModel) return e;
    return AddressModel(
      id: e.id,
      title: e.title,
      address: e.address,
      point: e.point,
      apartment: e.apartment,
      entrance: e.entrance,
      floor: e.floor,
      comment: e.comment,
      isDefault: e.isDefault,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'address': address,
        'lat': point.latitude,
        'lng': point.longitude,
        'apartment': apartment,
        'entrance': entrance,
        'floor': floor,
        'comment': comment,
        'is_default': isDefault,
      };
}
