import '../../../../src.dart';

class ProviderEntity extends Equatable {
  final int id;
  final String fullName;
  final String phone;
  final String? avatar;

  /// Backend usta tumanini shu maydonda slug ko'rinishida saqlaydi
  /// (masalan `chilonzor`). [Districts.bySlug] bilan nomga aylantiring.
  final String? address;
  final String? description;
  final String? status;
  final bool isVerified;
  final int ordersCount;
  final DateTime? createdAt;

  /// Kasbiy tajriba (yil). Bo'lmasa — platformadagi yillar hisoblanadi.
  final int? experienceYears;

  const ProviderEntity({
    required this.id,
    required this.fullName,
    this.phone = '',
    this.avatar,
    this.address,
    this.description,
    this.status,
    this.isVerified = false,
    this.ordersCount = 0,
    this.createdAt,
    this.experienceYears,
  });

  String get avatarUrl => ApiConst.imageUrl(avatar);

  bool get hasAvatar => avatarUrl.isNotEmpty;

  int? get registeredYear => createdAt?.year;

  /// Tajriba (yil, kamida 1).
  int get experience {
    final value = experienceYears;
    if (value != null && value > 0) return value;
    final created = createdAt;
    if (created == null) return 1;
    final years = DateTime.now().difference(created).inDays ~/ 365;
    return years < 1 ? 1 : years;
  }

  District? get district => Districts.bySlug(address);

  @override
  List<Object?> get props => [
        id,
        fullName,
        phone,
        avatar,
        address,
        status,
        isVerified,
        ordersCount,
        createdAt,
        experienceYears,
      ];
}
