import '../../../../../src.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

/// Ilova darajasida: 🔔 badge'i va bildirishnomalar sahifasi.
///
/// Ro'yxat `GET /user/notifications` dan: sessiya aniqlanganda (main.dart),
/// sahifa ochilganda va pull-to-refresh da. Mehmonda — bo'sh.
@injectable
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final GetNotificationsUseCase _get;
  final MarkNotificationsReadUseCase _markAll;
  final MarkNotificationReadUseCase _markOne;

  NotificationsBloc(this._get, this._markAll, this._markOne)
      : super(const NotificationsState()) {
    on<NotificationsStarted>(_onStarted);
    on<NotificationsAllRead>(_onAllRead);
    on<NotificationRead>(_onRead);
  }

  Future<void> _onStarted(
    NotificationsStarted event,
    Emitter<NotificationsState> emit,
  ) async {
    if (state.status == RequestStatus.loading) return;
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await _get(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(status: RequestStatus.failure, error: failure.message)),
      (page) => emit(state.copyWith(
        status: RequestStatus.success,
        items: page.items,
        unread: page.unreadCount,
      )),
    );
  }

  /// Optimistik: darhol o'qilgan, so'ng serverga. Xatoda keyingi
  /// yuklanishda server holati qaytadi.
  Future<void> _onAllRead(
    NotificationsAllRead event,
    Emitter<NotificationsState> emit,
  ) async {
    if (state.unreadCount == 0) return;
    emit(state.copyWith(
      items: [for (final n in state.items) n.isRead ? n : n.copyWith(isRead: true)],
      unread: 0,
    ));
    await _markAll(const NoParams());
  }

  Future<void> _onRead(NotificationRead event, Emitter<NotificationsState> emit) async {
    final index = state.items.indexWhere((n) => n.id == event.id);
    if (index < 0 || state.items[index].isRead) return;
    final items = List.of(state.items)..[index] = state.items[index].copyWith(isRead: true);
    emit(state.copyWith(items: items, unread: (state.unreadCount - 1).clamp(0, 1 << 30)));
    await _markOne(event.id);
  }
}
