import '../../../../../src.dart';

/// Qidiruv sahifasi: yuborilgan so'rov va oxirgi qidiruvlar.
class SearchQueryState extends Equatable {
  /// Yuborilgan (debounce'dan o'tgan) so'rov; bo'sh — takliflar ko'rinadi.
  final String query;
  final List<String> recent;

  const SearchQueryState({this.query = '', this.recent = const []});

  @override
  List<Object?> get props => [query, recent];
}

class SearchQueryCubit extends Cubit<SearchQueryState> {
  final RecentSearchesStore _store;

  SearchQueryCubit(this._store, {String initialQuery = ''})
      : super(SearchQueryState(query: initialQuery, recent: _store.read()));

  /// So'rov yuborildi. O'zgarmagan bo'lsa `false`.
  bool submit(String value) {
    final q = value.trim();
    if (q == state.query) return false;
    emit(SearchQueryState(query: q, recent: state.recent));
    if (q.isNotEmpty) {
      _store.add(q).then((items) {
        if (!isClosed) emit(SearchQueryState(query: state.query, recent: items));
      });
    }
    return true;
  }

  /// Oxirgi qidiruvdan bittasi o'chirildi: ro'yxat darhol, xotira orqada.
  void removeRecent(String q) {
    emit(SearchQueryState(query: state.query, recent: [for (final e in state.recent) if (e != q) e]));
    _store.remove(q).ignore();
  }

  void clearRecent() {
    emit(SearchQueryState(query: state.query));
    _store.clear().ignore();
  }
}

/// Oxirgi qidiruvlarda yig'ilayotgan (animatsiya bilan o'chayotgan) qatorlar.
class RecentRemovalState extends Equatable {
  final Set<String> removing;

  /// "Tozalash" bosildi — hammasi birga yig'iladi.
  final bool clearing;

  const RecentRemovalState({this.removing = const {}, this.clearing = false});

  @override
  List<Object?> get props => [removing, clearing];
}

class RecentRemovalCubit extends Cubit<RecentRemovalState> {
  RecentRemovalCubit() : super(const RecentRemovalState());

  void remove(String q) =>
      emit(RecentRemovalState(removing: {...state.removing, q}, clearing: state.clearing));

  void clear() => emit(RecentRemovalState(removing: state.removing, clearing: true));

  /// Qator yig'ilib bo'ldi.
  void collapsed(String q) => emit(RecentRemovalState(
        removing: {...state.removing}..remove(q),
        clearing: state.clearing,
      ));
}
