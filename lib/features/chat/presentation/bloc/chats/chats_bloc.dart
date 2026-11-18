import '../../../../../src.dart';

part 'chats_event.dart';
part 'chats_state.dart';

/// Ilova darajasida: "Xabarlar" ro'yxati va Buyurtmalarim'dagi 💬 badge'i.
@injectable
class ChatsBloc extends Bloc<ChatsEvent, ChatsState> {
  final GetChatThreadsUseCase _getThreads;

  ChatsBloc(this._getThreads) : super(const ChatsState()) {
    on<ChatsStarted>(_onStarted);
  }

  Future<void> _onStarted(ChatsStarted event, Emitter<ChatsState> emit) async {
    if (state.threads.isEmpty) emit(state.copyWith(status: RequestStatus.loading));
    final result = await _getThreads(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(status: RequestStatus.failure, error: failure.message)),
      (threads) => emit(state.copyWith(status: RequestStatus.success, threads: threads)),
    );
  }
}
