import '../../../../../src.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

/// Ilova darajasida: 🔔 badge'i va bildirishnomalar sahifasi.
///
/// Bildirishnomalar mijoz buyurtmalaridan tuziladi: main.dart'dagi listener
/// [MyOrdersBloc] holati o'zgarganda [NotificationsOrdersChanged] yuboradi —
/// alohida server so'rovi yo'q.
@injectable
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final BuildOrderNotificationsUseCase _build;
  final MarkNotificationsReadUseCase _markRead;

  NotificationsBloc(this._build, this._markRead) : super(const NotificationsState()) {
    on<NotificationsOrdersChanged>(_onOrdersChanged);
    on<NotificationsAllRead>(_onAllRead);
  }

  void _onOrdersChanged(
    NotificationsOrdersChanged event,
    Emitter<NotificationsState> emit,
  ) {
    emit(state.copyWith(
      status: event.status,
      items: _build(event.orders),
      error: event.error,
    ));
  }

  /// Optimistik: darhol o'qilgan, so'ng qurilmada saqlanadi.
  Future<void> _onAllRead(
    NotificationsAllRead event,
    Emitter<NotificationsState> emit,
  ) async {
    final unread = state.items.where((n) => !n.isRead).toList();
    if (unread.isEmpty) return;
    emit(state.copyWith(
      items: [for (final n in state.items) n.isRead ? n : n.copyWith(isRead: true)],
    ));
    await _markRead(unread);
  }
}
