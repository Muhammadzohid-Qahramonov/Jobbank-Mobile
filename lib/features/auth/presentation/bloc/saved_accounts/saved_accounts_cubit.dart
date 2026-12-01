import '../../../../../src.dart';

/// Qurilmada saqlangan boshqa akkauntlar (joriy akkauntdan tashqari).
class SavedAccountsCubit extends Cubit<List<SavedAccount>> {
  final SavedAccountsStore _store;
  final int currentId;

  SavedAccountsCubit(this._store, {required this.currentId}) : super(const []);

  Future<void> load() async {
    final all = await _store.all();
    if (isClosed) return;
    emit([for (final a in all) if (a.id != currentId) a]);
  }

  /// Ro'yxatdan darhol olib tashlanadi, so'ng qurilmadan o'chiriladi.
  Future<void> remove(SavedAccount account) async {
    emit([for (final a in state) if (a.id != account.id) a]);
    await _store.remove(account.id);
  }
}
