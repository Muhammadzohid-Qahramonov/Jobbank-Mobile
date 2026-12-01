import '../../../../../src.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

/// Ilova darajasida: 🔔 badge'i va bildirishnomalar sahifasi.
///
/// Ro'yxat `GET /user/notifications` dan: sessiya aniqlanganda (main.dart),
/// sahifa ochilganda va pull-to-refresh da. Mehmonda — bo'sh.
///
/// Push kelganda so'rov yuborilmaydi: `notification_id` ro'yxatda bo'lmasa,
/// 🔔 dagi son 1 ga oshadi ([NotificationPushed]). Sahifa ochilganda
/// bor ro'yxat darhol ko'rinadi va shu zahoti serverdan yangisi olinadi —
/// javob kelgach ro'yxat va son server bo'yicha yangilanadi.
@injectable
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final GetNotificationsUseCase _get;
  final MarkNotificationsReadUseCase _markAll;
  final MarkNotificationReadUseCase _markOne;

  /// Push orqali kelgan, ro'yxatda hali yo'q bildirishnomalar (ID → qachon
  /// keldi). 🔔 soniga qo'shilgan — takroriy push ikki marta sanalmaydi.
  final Map<int, DateTime> _pushed = {};

  NotificationsBloc(this._get, this._markAll, this._markOne)
      : super(const NotificationsState()) {
    on<NotificationsStarted>(_onStarted);
    on<NotificationsAllRead>(_onAllRead);
    on<NotificationRead>(_onRead);
    on<NotificationPushed>(_onPushed);
  }

  Future<void> _onStarted(
    NotificationsStarted event,
    Emitter<NotificationsState> emit,
  ) async {
    if (state.status == RequestStatus.loading) return;
    final startedAt = DateTime.now();
    // Bor ro'yxat ko'rinib turadi (skelet faqat ro'yxat bo'sh bo'lsa).
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await _get(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(status: RequestStatus.failure, error: failure.message)),
      (page) {
        // So'rov ketgandan keyin kelgan va javobga ulgurmagan push'lar
        // sanalishda qoladi; qolganini server soni allaqachon hisobga olgan.
        final loaded = {for (final n in page.items) n.id};
        _pushed.removeWhere((id, at) => loaded.contains(id) || at.isBefore(startedAt));
        emit(state.copyWith(
          status: RequestStatus.success,
          items: page.items,
          unread: page.unreadCount + _pushed.length,
        ));
      },
    );
  }

  /// Push keldi: `id` li bildirishnoma ro'yxatda bo'lmasa — 🔔 soni +1
  /// (serverga so'rov yuborilmaydi).
  void _onPushed(NotificationPushed event, Emitter<NotificationsState> emit) {
    final id = event.id;
    if (state.items.any((n) => n.id == id) || _pushed.containsKey(id)) return;
    _pushed[id] = DateTime.now();
    emit(state.copyWith(status: state.status, unread: state.unreadCount + 1));
  }

  /// Optimistik: darhol o'qilgan, so'ng serverga. Xatoda keyingi
  /// yuklanishda server holati qaytadi.
  Future<void> _onAllRead(
    NotificationsAllRead event,
    Emitter<NotificationsState> emit,
  ) async {
    if (state.unreadCount == 0) return;
    _pushed.clear();
    emit(state.copyWith(
      status: state.status,
      items: [for (final n in state.items) n.isRead ? n : n.copyWith(isRead: true)],
      unread: 0,
    ));
    await _markAll(const NoParams());
  }

  Future<void> _onRead(NotificationRead event, Emitter<NotificationsState> emit) async {
    final index = state.items.indexWhere((n) => n.id == event.id);
    if (index < 0) {
      // Ro'yxatda hali yo'q (push bosildi) — push bilan qo'shilgan bo'lsa
      // son kamayadi; serverda baribir o'qilgan qilinadi.
      if (_pushed.remove(event.id) != null) {
        emit(state.copyWith(
          status: state.status,
          unread: (state.unreadCount - 1).clamp(0, 1 << 30),
        ));
      }
      await _markOne(event.id);
      return;
    }
    if (state.items[index].isRead) return;
    final items = List.of(state.items)..[index] = state.items[index].copyWith(isRead: true);
    emit(state.copyWith(
      status: state.status,
      items: items,
      unread: (state.unreadCount - 1).clamp(0, 1 << 30),
    ));
    await _markOne(event.id);
  }
}
