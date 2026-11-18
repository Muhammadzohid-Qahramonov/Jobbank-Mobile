part of 'assistant_visibility_bloc.dart';

class AssistantVisibilityState extends Equatable {
  final bool visible;
  final bool loaded;

  const AssistantVisibilityState({this.visible = true, this.loaded = false});

  @override
  List<Object?> get props => [visible, loaded];
}
