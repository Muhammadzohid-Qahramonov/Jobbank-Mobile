part of 'chats_bloc.dart';

sealed class ChatsEvent extends Equatable {
  const ChatsEvent();

  @override
  List<Object?> get props => [];
}

/// Ro'yxatni (qayta) yuklash — chat yopilganda ham chaqiriladi.
class ChatsStarted extends ChatsEvent {
  const ChatsStarted();
}
