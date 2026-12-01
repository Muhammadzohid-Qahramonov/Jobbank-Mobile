part of 'chats_bloc.dart';

sealed class ChatsEvent extends Equatable {
  const ChatsEvent();

  @override
  List<Object?> get props => [];
}

/// Ro'yxatni (qayta) yuklash — chat yopilganda ham chaqiriladi.
class ChatsStarted extends ChatsEvent {
  /// Kirish / chiqish (yangi token) — real vaqt obunasi qayta ochiladi.
  final bool session;

  /// Pastga tortib yangilash tugaganini bildiradi ([refreshAndWait]).
  final Completer<void>? done;

  const ChatsStarted({this.session = false, this.done});

  @override
  List<Object?> get props => [session];
}

/// Suhbat ochildi (`orderNumber`) yoki yopildi (`null`). Ochiq suhbatdagi
/// xabarlar o'qilgan hisoblanadi — uning o'qilmaganlar soni 0 ko'rsatiladi;
/// yopilganda ro'yxat serverdan yangilanadi.
class ChatsThreadFocused extends ChatsEvent {
  final String? orderNumber;

  const ChatsThreadFocused(this.orderNumber);

  @override
  List<Object?> get props => [orderNumber];
}

/// Real vaqtda `chat.updated` keldi.
class _ChatsLiveUpdated extends ChatsEvent {
  const _ChatsLiveUpdated();
}

/// `chat.updated` obunasi tugadi — keyingi [ChatsStarted] qayta ochadi.
class _ChatsLiveEnded extends ChatsEvent {
  /// Qaysi obuna tugadi (eskisi yangisini o'chirib yubormasin).
  final int gen;

  const _ChatsLiveEnded(this.gen);

  @override
  List<Object?> get props => [gen];
}

/// Usta suhbatni `lastReadId` gacha o'qidi (`messages.read`).
class _ChatsPeerRead extends ChatsEvent {
  final String orderNumber;
  final int lastReadId;

  const _ChatsPeerRead(this.orderNumber, this.lastReadId);

  @override
  List<Object?> get props => [orderNumber, lastReadId];
}
