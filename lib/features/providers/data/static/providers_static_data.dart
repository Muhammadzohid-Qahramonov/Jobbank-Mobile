import '../../../../src.dart';

/// Statik rejim uchun ustalar profili va sharhlar.
/// Ustalar va xizmatlar [CatalogStaticData] dan olinadi — ma'lumotlar mos keladi.
abstract class ProvidersStaticData {
  // (muallif, baho, matn)
  static const List<(String, int, String)> _reviewPool = [
    ('Dilshod A.', 5, "Juda tez keldi va hammasini sifatli qilib berdi. Rahmat!"),
    ('Nodira K.', 5, "Narx oldindan kelishildi, ortiqcha pul so'ramadi. Tavsiya qilaman."),
    ('Jasur T.', 4, "Ish yaxshi bajarildi, faqat biroz kechikib keldi."),
    ('Malika R.', 5, "Xushmuomala va o'z ishining mutaxassisi. Yana chaqiramiz."),
    ('Bekzod S.', 5, "Muammoni 20 daqiqada topib, tuzatib ketdi."),
    ('Sevara M.', 4, "Hammasi joyida, ishdan keyin tozalab ketdi."),
    ('Otabek Y.', 3, "Ish bajarildi, lekin vaqtni oldindan aniq aytmadi."),
    ('Gulnora X.', 5, "Kafolat ham berdi. Juda mamnunmiz!"),
    ('Sardor N.', 5, "Ikkinchi marta chaqiryapman — har safar a'lo."),
    ('Kamola B.', 4, "Yaxshi mutaxassis, narxi ham hamyonbop."),
  ];

  static List<ProviderModel> get _providers =>
      CatalogStaticData.providersJson.map(ProviderModel.fromJson).toList();

  /// Dizayndagi aniq ko'rsatkichlar (2.4 / 2.5, qidiruv 1.4b):
  /// (reyting, sharhlar soni, yulduzlar bo'yicha taqsimot).
  static const Map<int, (double, int, Map<int, int>)> _stats = {
    361: (4.9, 128, {5: 112, 4: 11, 3: 3, 2: 1, 1: 1}),
    640: (4.5, 8, {5: 5, 4: 2, 3: 0, 2: 1, 1: 0}),
    412: (4.7, 56, {5: 44, 4: 8, 3: 3, 2: 1, 1: 0}),
    655: (4.8, 34, {5: 27, 4: 5, 3: 1, 2: 1, 1: 0}),
  };

  static const _ph = 'assets/images/services/photos';

  /// Sharh rasmlari (dizayn 2.10 — 6 ta, 2.8 — 2 ta).
  static const List<String> _sixPhotos = [
    '$_ph/water_heater_install.jpg',
    '$_ph/shower_cabin.jpg',
    '$_ph/water_heater_repair.jpg',
    '$_ph/tap_replace.jpg',
    '$_ph/pipe_repair.jpg',
    '$_ph/boiler_descaling.jpg',
  ];
  static const List<String> _twoPhotos = [
    '$_ph/water_heater_install.jpg',
    '$_ph/shower_cabin.jpg',
  ];

  /// Akmal Karimov uchun dizayndagi sharhlar (2.5).
  static List<ReviewModel> _designReviews(DateTime now) => [
        ReviewModel(
          id: 36101,
          authorName: 'Nodira K.',
          rating: 5,
          text: "Narx oldindan kelishildi, ortiqcha pul so'ramadi. Tavsiya qilaman.",
          serviceTitle: "Ariston suv isitgichini o'rnatish",
          createdAt: now.subtract(const Duration(days: 2)),
          photos: _sixPhotos,
        ),
        ReviewModel(
          id: 36102,
          authorName: 'Jasur T.',
          rating: 5,
          text: 'Ish yaxshi bajarildi, faqat biroz kechikib keldi.',
          serviceTitle: 'Santexnik chaqiruvi',
          createdAt: now.subtract(const Duration(days: 11)),
        ),
        ReviewModel(
          id: 36103,
          authorName: 'Dilshod A.',
          rating: 5,
          text: 'Juda tez keldi va hammasini sifatli qilib berdi. Rahmat!',
          serviceTitle: 'Kran almashtirish',
          createdAt: now.subtract(const Duration(days: 16)),
        ),
        ReviewModel(
          id: 36104,
          authorName: 'Malika R.',
          rating: 5,
          text: "Xushmuomala va o'z ishining mutaxassisi. Yana chaqiramiz.",
          serviceTitle: "Unitaz o'rnatish",
          createdAt: now.subtract(const Duration(days: 24)),
        ),
        // "Ariston suv isitgichini o'rnatish" xizmati sahifasidagi sharhlar (2.8).
        ReviewModel(
          id: 36105,
          authorName: 'Nodira K.',
          rating: 5,
          text: "Mutaxassis o'z vaqtida keldi, suv isitgichni 1 soatda o'rnatib, barcha ulanishlarni tekshirib berdi.",
          serviceTitle: "Ariston suv isitgichini o'rnatish",
          serviceId: 1184,
          createdAt: now.subtract(const Duration(days: 2)),
          photos: _sixPhotos,
        ),
        ReviewModel(
          id: 36106,
          authorName: 'Jasur T.',
          rating: 5,
          text: "Narx oldindan kelishilgandek bo'ldi. Ishdan keyin joyni toza qoldirdi.",
          serviceTitle: "Ariston suv isitgichini o'rnatish",
          serviceId: 1184,
          createdAt: now.subtract(const Duration(days: 7)),
          photos: _twoPhotos,
        ),
        ReviewModel(
          id: 36107,
          authorName: 'Malika S.',
          rating: 5,
          text: 'Juda xushmuomala va tajribali mutaxassis. Tavsiya qilaman!',
          serviceTitle: "Ariston suv isitgichini o'rnatish",
          serviceId: 1184,
          createdAt: now.subtract(const Duration(days: 14)),
        ),
        ReviewModel(
          id: 36108,
          authorName: 'Bekzod R.',
          rating: 5,
          text: 'Hammasi yaxshi, faqat biroz kechikib keldi.',
          serviceTitle: "Ariston suv isitgichini o'rnatish",
          serviceId: 1184,
          createdAt: now.subtract(const Duration(days: 30)),
        ),
      ];

  static List<ReviewModel> _reviewsOf(int providerId, List<ServiceEntity> services) {
    final now = DateTime.now();
    if (providerId == 361) return _designReviews(now);
    final count = _stats[providerId]?.$2 ?? 3 + providerId % 5;
    return [
      for (var i = 0; i < count && i < 6; i++)
        () {
          final (author, rating, text) =
              _reviewPool[(providerId + i * 3) % _reviewPool.length];
          return ReviewModel(
            id: providerId * 100 + i,
            authorName: author,
            rating: rating,
            text: text,
            serviceTitle: services.isEmpty
                ? null
                : services[i % services.length].titleUz,
            createdAt: now.subtract(Duration(days: 2 + i * 9 + providerId % 7)),
          );
        }(),
    ];
  }

  static List<CategoryEntity> _specialtiesOf(List<ServiceEntity> services) {
    final seen = <int>{};
    return [
      for (final s in services)
        if (s.category != null && seen.add(s.category!.id)) s.category!,
    ];
  }

  static ProviderProfileModel? profile(int providerId) {
    final provider = _providers.where((p) => p.id == providerId).toList();
    if (provider.isEmpty) return null;
    final services = CatalogStaticData.servicesOfProvider(providerId);
    final reviews = _reviewsOf(providerId, services);
    final fixed = _stats[providerId];
    final breakdown = <int, int>{for (var i = 1; i <= 5; i++) i: 0};
    for (final r in reviews) {
      breakdown[r.rating] = breakdown[r.rating]! + 1;
    }
    final rating = reviews.isEmpty
        ? 0.0
        : reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;
    return ProviderProfileModel(
      provider: provider.first,
      rating: fixed?.$1 ?? double.parse(rating.toStringAsFixed(1)),
      reviewsCount: fixed?.$2 ?? reviews.length,
      ratingBreakdown: fixed?.$3 ?? breakdown,
      specialties: _specialtiesOf(services),
      services: services,
      reviews: reviews,
    );
  }

  /// Ism, yo'nalish (kategoriya) yoki xizmat nomi bo'yicha qidiruv.
  static List<ProviderPreviewModel> search(String keywords) {
    final q = keywords.trim().toLowerCase();
    final result = <ProviderPreviewModel>[];
    for (final p in _providers) {
      final profile = ProvidersStaticData.profile(p.id)!;
      final haystack = <String>[
        p.fullName,
        for (final c in profile.specialties) ...[c.titleUz, c.titleRu, c.titleEn, c.slug],
        for (final s in profile.services) ...[s.titleUz, s.titleRu, s.titleEn],
      ].join(' ').toLowerCase();
      if (q.isNotEmpty && !_matches(haystack, q)) continue;
      result.add(ProviderPreviewModel(
        provider: p,
        rating: profile.rating,
        reviewsCount: profile.reviewsCount,
        specialty: profile.specialties.isEmpty ? null : profile.specialties.first,
        servicesCount: profile.services.length,
      ));
    }
    result.sort((a, b) => b.rating.compareTo(a.rating));
    return result;
  }

  /// "santexnik" → "santexnika" kabi qo'shimchalarni ham topish uchun
  /// so'zning boshi bo'yicha (kamida 4 harf) ham tekshiriladi.
  static bool _matches(String haystack, String q) {
    if (haystack.contains(q)) return true;
    if (q.length >= 5 && haystack.contains(q.substring(0, q.length - 1))) return true;
    return false;
  }
}
