import '../../../../../src.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

/// Ilova darajasida: AppBar'dagi 🔔 badge'i va bildirishnomalar sahifasi.
@injectable
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final GetNotificationsUseCase _getNotifications;
  final MarkNotificationsReadUseCase _markAllRead;

  NotificationsBloc(this._getNotifications, this._markAllRead)
      : super(const NotificationsState()) {
    on<NotificationsStarted>(_onStarted);
    on<NotificationsAllRead>(_onAllRead);
  }

  Future<void> _onStarted(
    NotificationsStarted event,
    Emitter<NotificationsState> emit,
  ) async {
    if (state.items.isEmpty) emit(state.copyWith(status: RequestStatus.loading));
    final result = await _getNotifications(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(
        status: RequestStatus.failure,
        error: failure.message,
      )),
      (items) => emit(state.copyWith(status: RequestStatus.success, items: items)),
    );
  }

  Future<void> _onAllRead(
    NotificationsAllRead event,
    Emitter<NotificationsState> emit,
  ) async {
    if (state.unreadCount == 0) return;
    final result = await _markAllRead(const NoParams());
    if (result.isRight()) {
      emit(state.copyWith(
        items: [for (final n in state.items) n.copyWith(isRead: true)],
      ));
    }
  }
}
