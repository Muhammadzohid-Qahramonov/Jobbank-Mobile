import 'dart:async';

import '../../../../../src.dart';

part 'chats_event.dart';
part 'chats_state.dart';

/// Ilova darajasida: "Xabarlar" ro'yxati va Buyurtmalarim'dagi 💬 badge'i.
@injectable
class ChatsBloc extends Bloc<ChatsEvent, ChatsState> {
  final GetChatThreadsUseCase _getThreads;
  final WatchChatThreadsUseCase _watchThreads;

  /// `private-user.{id}` → `chat.updated` obunasi.
  StreamSubscription<void>? _live;

  ChatsBloc(this._getThreads, this._watchThreads) : super(const ChatsState()) {
    on<ChatsStarted>(_onStarted);
    on<_ChatsLiveUpdated>(_onLive);
  }

  /// Kirish / chiqishda (`session`) obuna yangi token bilan qayta ochiladi.
  Future<void> _onStarted(ChatsStarted event, Emitter<ChatsState> emit) async {
    if (event.session || _live == null) {
      await _live?.cancel();
      _live = _watchThreads().listen((_) => add(const _ChatsLiveUpdated()));
    }
    try {
      await _load(emit);
    } finally {
      event.done.finish();
    }
  }

  /// Yangi xabar / o'qildi — ro'yxat va 💬 badge serverdan yangilanadi.
  Future<void> _onLive(_ChatsLiveUpdated event, Emitter<ChatsState> emit) => _load(emit);

  @override
  Future<void> close() async {
    await _live?.cancel();
    return super.close();
  }

  Future<void> _load(Emitter<ChatsState> emit) async {
    if (state.threads.isEmpty) emit(state.copyWith(status: RequestStatus.loading));
    final result = await _getThreads(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(status: RequestStatus.failure, error: failure.message)),
      (threads) => emit(state.copyWith(status: RequestStatus.success, threads: threads)),
    );
  }
}
