import '../../../../src.dart';

class UserEntity extends Equatable {
  final int id;
  final String fullName;
  final String phone;
  final String? avatar;
  final String? role;
  final String? status;
  final bool isVerified;

  const UserEntity({
    required this.id,
    required this.fullName,
    this.phone = '',
    this.avatar,
    this.role,
    this.status,
    this.isVerified = false,
  });

  String get avatarUrl => ApiConst.imageUrl(avatar);

  bool get hasAvatar => avatarUrl.isNotEmpty;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  List<Object?> get props => [id, fullName, phone, avatar, role, status, isVerified];
}
