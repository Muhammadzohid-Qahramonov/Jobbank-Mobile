import '../../../../src.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.fullName,
    super.phone,
    super.avatar,
    super.role,
    super.status,
    super.isVerified,
    super.email,
    super.birthDate,
    super.gender,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: jsonInt(json['id']),
      fullName: jsonString(json['full_name'] ?? json['name']),
      phone: jsonString(json['phone']),
      avatar: jsonStringOrNull(json['avatar']),
      role: jsonStringOrNull(json['role']),
      status: jsonStringOrNull(json['status']),
      isVerified: jsonBool(json['is_verified']),
      email: jsonStringOrNull(json['email']),
      birthDate: jsonDate(json['birth_date']),
      gender: jsonStringOrNull(json['gender']),
    );
  }
}
