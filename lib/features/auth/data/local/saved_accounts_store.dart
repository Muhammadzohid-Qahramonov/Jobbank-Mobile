import '../../../../src.dart';

/// Qurilmada saqlangan akkaunt ("Akkauntni almashtirish" ro'yxati uchun).
class SavedAccount extends Equatable {
  final int id;
  final String fullName;
  final String phone;
  final String? avatar;
  final DateTime lastUsedAt;

  const SavedAccount({
    required this.id,
    required this.fullName,
    this.phone = '',
    this.avatar,
    required this.lastUsedAt,
  });

  /// Ro'yxatda ko'rsatish uchun ([UserEntity.initials], avatar URL'i).
  UserEntity get asUser => UserEntity(id: id, fullName: fullName, phone: phone, avatar: avatar);

  Map<String, dynamic> toMap() => {
        'id': id,
        'full_name': fullName,
        'phone': phone,
        'avatar': avatar,
        'last_used_at': lastUsedAt.toIso8601String(),
      };

  static SavedAccount? fromMap(dynamic value) {
    if (value is! Map) return null;
    final map = Map<String, dynamic>.from(value);
    final id = jsonIntOrNull(map['id']);
    if (id == null) return null;
    return SavedAccount(
      id: id,
      fullName: jsonString(map['full_name']),
      phone: jsonString(map['phone']),
      avatar: jsonStringOrNull(map['avatar']),
      lastUsedAt: jsonDate(map['last_used_at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  @override
  List<Object?> get props => [id, fullName, phone, avatar, lastUsedAt];
}

/// Shu qurilmada kirilgan akkauntlar:
/// * profil ma'lumotlari — Hive (`saved_accounts` box, kalit — user ID);
/// * har birining tokeni — xavfsiz xotira (Keychain / EncryptedSharedPreferences),
///   chunki Hive shifrlanmagan.
///
/// Kirganda va profil o'zgarganda yangilanadi ([AuthBloc]); chiqishda yoki
/// token yaroqsiz bo'lsa o'chiriladi.
@lazySingleton
class SavedAccountsStore {
  static const String _boxName = 'saved_accounts';
  static String _tokenKey(int id) => 'account_token_$id';

  final SecureStorageService _secure;
  final AuthTokenStore _tokens;

  SavedAccountsStore(this._secure, this._tokens);

  Box<dynamic>? _box;

  Future<Box<dynamic>> _open() async => _box ??= await Hive.openBox<dynamic>(_boxName);

  /// Oxirgi ishlatilgani birinchi.
  Future<List<SavedAccount>> all() async {
    try {
      final box = await _open();
      return [
        for (final value in box.values)
          if (SavedAccount.fromMap(value) case final account?) account,
      ]..sort((a, b) => b.lastUsedAt.compareTo(a.lastUsedAt));
    } catch (_) {
      return const [];
    }
  }

  /// Joriy foydalanuvchini (va hozirgi tokenni) saqlaydi / yangilaydi.
  Future<void> upsert(UserEntity user) async {
    try {
      final box = await _open();
      await box.put(
        '${user.id}',
        SavedAccount(
          id: user.id,
          fullName: user.fullName,
          phone: user.phone,
          avatar: user.avatar,
          lastUsedAt: DateTime.now(),
        ).toMap(),
      );
      final token = await _tokens.read();
      if (token != null && token.isNotEmpty) {
        await _secure.write(key: _tokenKey(user.id), value: token);
      }
    } catch (_) {}
  }

  Future<String?> tokenOf(int id) async {
    try {
      return await _secure.read(_tokenKey(id));
    } catch (_) {
      return null;
    }
  }

  Future<void> remove(int id) async {
    try {
      final box = await _open();
      await box.delete('$id');
      await _secure.delete(_tokenKey(id));
    } catch (_) {}
  }
}
