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

  const ChatsStarted({this.session = false});

  @override
  List<Object?> get props => [session];
}

/// Real vaqtda `chat.updated` keldi.
class _ChatsLiveUpdated extends ChatsEvent {
  const _ChatsLiveUpdated();
}
