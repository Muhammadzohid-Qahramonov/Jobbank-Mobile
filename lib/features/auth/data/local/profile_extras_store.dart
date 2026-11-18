import 'dart:convert';

import '../../../../src.dart';

/// Profilning qo'shimcha maydonlari (email, tug'ilgan sana, jins, shahar,
/// mahalliy rasm). API: backendda profil tahrirlash endpointi ulanganda
/// shu ma'lumotlar serverga yuboriladi; hozir qurilmada saqlanadi.
class ProfileExtras extends Equatable {
  final String email;
  final DateTime? birthDate;

  /// `male` / `female` / `null`.
  final String? gender;
  final String city;

  /// Tanlangan rasmning qurilmadagi yo'li.
  final String? avatarPath;

  const ProfileExtras({
    this.email = '',
    this.birthDate,
    this.gender,
    this.city = 'tashkent',
    this.avatarPath,
  });

  ProfileExtras copyWith({
    String? email,
    DateTime? birthDate,
    String? gender,
    String? city,
    String? avatarPath,
    bool clearAvatar = false,
  }) {
    return ProfileExtras(
      email: email ?? this.email,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      city: city ?? this.city,
      avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
    );
  }

  Map<String, dynamic> toJson() => {
        'email': email,
        'birth_date': birthDate?.toIso8601String(),
        'gender': gender,
        'city': city,
        'avatar_path': avatarPath,
      };

  factory ProfileExtras.fromJson(Map<String, dynamic> json) => ProfileExtras(
        email: jsonString(json['email']),
        birthDate: jsonDate(json['birth_date']),
        gender: jsonStringOrNull(json['gender']),
        city: jsonStringOrNull(json['city']) ?? 'tashkent',
        avatarPath: jsonStringOrNull(json['avatar_path']),
      );

  @override
  List<Object?> get props => [email, birthDate, gender, city, avatarPath];
}

@lazySingleton
class ProfileExtrasStore {
  static const String _key = 'profile_extras';

  final SharedPreferencesService _prefs;

  ProfileExtrasStore(this._prefs);

  ProfileExtras read() {
    final raw = _prefs.getString(key: _key);
    if (raw == null) return const ProfileExtras();
    try {
      return ProfileExtras.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
    } catch (_) {
      return const ProfileExtras();
    }
  }

  Future<void> save(ProfileExtras extras) =>
      _prefs.setString(key: _key, value: jsonEncode(extras.toJson()));
}
