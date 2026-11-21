import '../../../../src.dart';

class ProviderModel extends ProviderEntity {
  const ProviderModel({
    required super.id,
    required super.fullName,
    super.phone,
    super.avatar,
    super.address,
    super.description,
    super.status,
    super.isVerified,
    super.ordersCount,
    super.createdAt,
    super.experienceYears,
  });

  factory ProviderModel.fromJson(Map<String, dynamic> json) {
    return ProviderModel(
      id: jsonInt(json['id']),
      fullName: jsonString(json['full_name']),
      phone: jsonString(json['phone']),
      avatar: jsonStringOrNull(json['avatar']),
      address: jsonStringOrNull(json['address']),
      description: jsonStringOrNull(json['description']),
      status: jsonStringOrNull(json['status']),
      isVerified: jsonBool(json['is_verified']),
      ordersCount: jsonInt(json['orders_count'] ?? jsonMap(json['statistics'])['orders_count']),
      // Mobil API: `registered_at` (ro'yxatdan o'tgan sana).
      createdAt: jsonDate(json['created_at'] ?? json['registered_at']),
      experienceYears: json['experience_years'] == null
          ? null
          : jsonInt(json['experience_years']),
    );
  }

  factory ProviderModel.fromEntity(ProviderEntity entity) {
    if (entity is ProviderModel) return entity;
    return ProviderModel(
      id: entity.id,
      fullName: entity.fullName,
      phone: entity.phone,
      avatar: entity.avatar,
      address: entity.address,
      description: entity.description,
      status: entity.status,
      isVerified: entity.isVerified,
      ordersCount: entity.ordersCount,
      createdAt: entity.createdAt,
      experienceYears: entity.experienceYears,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'full_name': fullName,
        'phone': phone,
        'avatar': avatar,
        'address': address,
        'description': description,
        'status': status,
        'is_verified': isVerified,
        'orders_count': ordersCount,
        'created_at': createdAt?.toIso8601String(),
        'experience_years': experienceYears,
      };
}
