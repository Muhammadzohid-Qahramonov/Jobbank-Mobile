import '../../../../../src.dart';

part 'assistant_visibility_event.dart';
part 'assistant_visibility_state.dart';

/// AI yordamchi tugmasi ko'rinadimi (X ga tashlab yashirilgan bo'lishi
/// mumkin; profil sahifasidan qayta yoqiladi). main.dart'da beriladi.
@injectable
class AssistantVisibilityBloc
    extends Bloc<AssistantVisibilityEvent, AssistantVisibilityState> {
  final GetAssistantVisibleUseCase _get;
  final SaveAssistantVisibleUseCase _save;

  AssistantVisibilityBloc(this._get, this._save)
      : super(const AssistantVisibilityState()) {
    on<AssistantVisibilityStarted>(_onStarted);
    on<AssistantVisibilityChanged>(_onChanged);
  }

  Future<void> _onStarted(
    AssistantVisibilityStarted event,
    Emitter<AssistantVisibilityState> emit,
  ) async {
    final result = await _get(const NoParams());
    emit(AssistantVisibilityState(
      visible: result.fold((_) => true, (v) => v),
      loaded: true,
    ));
  }

  Future<void> _onChanged(
    AssistantVisibilityChanged event,
    Emitter<AssistantVisibilityState> emit,
  ) async {
    emit(AssistantVisibilityState(visible: event.visible, loaded: true));
    await _save(event.visible);
  }
}
