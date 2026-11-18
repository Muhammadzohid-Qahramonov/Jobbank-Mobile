part of 'assistant_visibility_bloc.dart';

sealed class AssistantVisibilityEvent extends Equatable {
  const AssistantVisibilityEvent();

  @override
  List<Object?> get props => [];
}

class AssistantVisibilityStarted extends AssistantVisibilityEvent {
  const AssistantVisibilityStarted();
}

class AssistantVisibilityChanged extends AssistantVisibilityEvent {
  final bool visible;

  const AssistantVisibilityChanged(this.visible);

  @override
  List<Object?> get props => [visible];
}
