import '../../../../../src.dart';

/// "Nima yoqdi?" — barcha xizmatlar uchun umumiy teglar (dizayn 5.5), serverga `tags[]`.
enum RateLiked {
  master('master'),
  polite('polite'),
  quality('quality'),
  fast('fast'),
  price('cheap'),
  recommend('recommend');

  final String tag;

  const RateLiked(this.tag);
}

/// Baholash sahifasi: yulduzlar, teglar, rasmlar, izoh uzunligi va
/// yuborish holati. [error] — yuborib bo'lmadi ([errorSeq] oshadi);
/// [updated] — muvaffaqiyatli baholangan buyurtma ([done]).
class RateOrderState extends Equatable {
  static const int maxPhotos = 5;

  final int stars;
  final Set<RateLiked> liked;

  /// Ish natijasi rasmlari — qurilmadagi fayl yo'llari.
  final List<String> photos;
  final int commentLength;
  final bool sending;
  final bool done;
  final MyOrderEntity? updated;
  final String? error;
  final int errorSeq;

  const RateOrderState({
    this.stars = 0,
    this.liked = const {},
    this.photos = const [],
    this.commentLength = 0,
    this.sending = false,
    this.done = false,
    this.updated,
    this.error,
    this.errorSeq = 0,
  });

  RateOrderState copyWith({
    int? stars,
    Set<RateLiked>? liked,
    List<String>? photos,
    int? commentLength,
    bool? sending,
    bool? done,
    MyOrderEntity? updated,
    String? error,
    int? errorSeq,
  }) {
    return RateOrderState(
      stars: stars ?? this.stars,
      liked: liked ?? this.liked,
      photos: photos ?? this.photos,
      commentLength: commentLength ?? this.commentLength,
      sending: sending ?? this.sending,
      done: done ?? this.done,
      updated: updated ?? this.updated,
      error: error ?? this.error,
      errorSeq: errorSeq ?? this.errorSeq,
    );
  }

  @override
  List<Object?> get props =>
      [stars, liked, photos, commentLength, sending, done, updated, error, errorSeq];
}

class RateOrderCubit extends Cubit<RateOrderState> {
  final RateMyOrderUseCase _rate;

  RateOrderCubit(this._rate, {int initialStars = 0})
      : super(RateOrderState(stars: initialStars));

  void stars(int value) => emit(state.copyWith(stars: value));

  void toggleLiked(RateLiked value) {
    final liked = {...state.liked};
    if (!liked.remove(value)) liked.add(value);
    emit(state.copyWith(liked: liked));
  }

  void addPhotos(List<String> paths) => emit(state.copyWith(
        photos: [...state.photos, ...paths.take(RateOrderState.maxPhotos - state.photos.length)],
      ));

  void removePhoto(int index) => emit(state.copyWith(photos: [...state.photos]..removeAt(index)));

  void commentChanged(String text) => emit(state.copyWith(commentLength: text.length));

  /// Baho va izoh serverga (`POST /user/reviews`).
  Future<void> submit({required String number, required String comment}) async {
    if (state.sending) return;
    emit(state.copyWith(sending: true));
    final result = await _rate(RateMyOrderParams(
      number: number,
      rating: state.stars,
      comment: comment,
      photos: List.of(state.photos),
      tags: [for (final l in state.liked) l.tag],
    ));
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(
        sending: false,
        error: failure.message,
        errorSeq: state.errorSeq + 1,
      )),
      (updated) => emit(state.copyWith(sending: false, done: true, updated: updated)),
    );
  }
}
