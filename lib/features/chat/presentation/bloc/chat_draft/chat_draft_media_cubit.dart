import '../../../../../src.dart';

/// Yuborishdan oldin tanlangan rasm/videolar (dizayn 5.9c).
class ChatDraftMediaCubit extends Cubit<List<ChatAttachment>> {
  ChatDraftMediaCubit() : super(const []);

  void set(List<ChatAttachment> items) => emit(List.unmodifiable(items));

  void removeAt(int index) => emit([...state]..removeAt(index));

  void clear() {
    if (state.isNotEmpty) emit(const []);
  }
}
