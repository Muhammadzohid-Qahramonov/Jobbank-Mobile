import '../../../../../src.dart';

/// Chatga rasm/video tanlash oynasi: sessiyada olingan barcha media va
/// tanlanganlari (tanlash tartibida, ko'pi bilan [kChatMediaLimit] ta).
class MediaPickerState extends Equatable {
  final List<ChatAttachment> items;
  final List<ChatAttachment> selected;

  const MediaPickerState({this.items = const [], this.selected = const []});

  bool get full => selected.length >= kChatMediaLimit;

  @override
  List<Object?> get props => [items, selected];
}

class MediaPickerCubit extends Cubit<MediaPickerState> {
  MediaPickerCubit(List<ChatAttachment> initial)
      : super(MediaPickerState(items: List.unmodifiable(initial), selected: List.unmodifiable(initial)));

  /// Yangi olingan media — ro'yxatga va (joy bo'lsa) tanlanganlarga.
  void add(List<ChatAttachment> picked) {
    final items = [...state.items];
    final selected = [...state.selected];
    for (final a in picked) {
      if (!items.contains(a)) items.add(a);
      if (!selected.contains(a) && selected.length < kChatMediaLimit) selected.add(a);
    }
    emit(MediaPickerState(items: items, selected: selected));
  }

  void toggle(ChatAttachment a) {
    final selected = [...state.selected];
    if (selected.contains(a)) {
      selected.remove(a);
    } else if (!state.full) {
      selected.add(a);
    } else {
      return;
    }
    emit(MediaPickerState(items: state.items, selected: selected));
  }
}
