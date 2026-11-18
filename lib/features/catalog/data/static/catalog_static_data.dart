import '../../../../src.dart';

/// Statik rejim uchun namuna ma'lumotlar (jobbank.uz dagi kategoriya va
/// xizmatlar asosida). Backend JSON formatida yozilgan — modellar
/// (`CategoryModel.fromJson`, `ServiceModel.fromJson`) orqali o'qiladi,
/// shuning uchun API ulanganda hech narsa o'zgarmaydi.
abstract class CatalogStaticData {
  static const int pageSize = 12;

  // ==================== KATEGORIYALAR ====================

  static List<CategoryModel> categories() =>
      _categories.map(CategoryModel.fromJson).toList();

  static final List<Map<String, dynamic>> _categories = [
    _category(2, 'santexnika-xizmati', 'Santexnik', 'Сантехник', 'Plumber',
        'uploads/categories/1748847998_w2.png', [
      // Yo'nalishlar — filtr (dizayn 2.2c) bilan bir xil.
      _sub(10, 2, 'Kran va smesitel', 'Краны и смесители', 'Taps and mixers', 150000),
      _sub(12, 2, 'Unitaz va rakovina', 'Унитазы и раковины', 'Toilets and sinks', 150000),
      _sub(11, 2, 'Quvur almashtirish', 'Замена труб', 'Pipe replacement', 200000),
      _sub(13, 2, 'Kanalizatsiya tozalash', 'Чистка канализации', 'Sewer cleaning', 180000),
      _sub(14, 2, "Suv isitgich o'rnatish", 'Установка водонагревателя',
          'Water heater installation', 325000),
      _sub(15, 2, 'Radiator va isitish', 'Радиаторы и отопление', 'Radiators and heating',
          250000),
    ]),
    _category(3, 'elektrika-xizmati', 'Elektrik', 'Электрик', 'Electrician',
        'uploads/categories/1748848129_ww.png', [
      _sub(20, 3, "Rozetka va kalit o'rnatish",
          'Установка розеток и выключателей', 'Sockets and switches', 60000),
      _sub(21, 3, "Lyustra o'rnatish", 'Установка люстры',
          'Chandelier installation', 200000),
      _sub(22, 3, 'Elektr simlarini almashtirish', 'Замена электропроводки',
          'Rewiring', 500000),
    ]),
    _category(4, 'maishiy-texnika-xizmati', 'Maishiy texnika', 'Бытовая техника',
        'Appliances', 'uploads/categories/1748848229_w3.png', [
      _sub(30, 4, "Kir yuvish mashinasi", 'Стиральная машина',
          'Washing machine', 250000),
      _sub(32, 4, 'Muzlatgich', 'Холодильник', 'Refrigerator', 300000),
    ]),
    _category(5, 'tozalash-xizmati', 'Tozalash', 'Уборка', 'Cleaning',
        'uploads/categories/1748848338_w4.png', [
      _sub(40, 5, 'Kvartira tozalash', 'Уборка квартиры', 'Apartment cleaning', 12000),
      _sub(41, 5, "Ta'mirdan keyingi tozalash", 'Уборка после ремонта',
          'Post-renovation cleaning', 400000),
    ]),
    _category(7, 'uy-tamirlash-xizmati', "Ta'mirlash", 'Ремонт', 'Repair',
        'uploads/categories/1748848625_w5.png', [
      _sub(60, 7, 'Duradgorlik', 'Столярные работы', 'Carpentry', 80000),
      _sub(61, 7, 'Kafel yotqizish', 'Укладка плитки', 'Tiling', 90000),
      _sub(62, 7, "Bo'yoq ishlari", 'Малярные работы', 'Painting', 25000),
    ]),
    _category(8, 'konditsioner-xizmati', 'Konditsioner', 'Кондиционер',
        'Air conditioner', 'uploads/categories/konditsioner.png', [
      _sub(70, 8, "Konditsioner o'rnatish", 'Установка кондиционера',
          'AC installation', 450000),
      _sub(71, 8, 'Konditsioner tozalash', 'Чистка кондиционера', 'AC cleaning',
          250000),
    ]),
    _category(6, 'dezinfeksiya-xizmati', 'Dezinfeksiya', 'Дезинфекция',
        'Disinfection', 'uploads/categories/1748848511_w6.png', [
      _sub(50, 6, 'Hasharotlarga qarshi ishlov', 'Дезинсекция', 'Pest control',
          300000),
      _sub(51, 6, 'Kemiruvchilarga qarshi ishlov', 'Дератизация',
          'Rodent control', 350000),
    ]),
    _category(9, 'mebel-yigish-xizmati', "Mebel yig'ish", 'Сборка мебели',
        'Furniture assembly', 'uploads/categories/mebel.png', [
      _sub(80, 9, "Shkaf yig'ish", 'Сборка шкафа', 'Wardrobe assembly', 150000),
      _sub(81, 9, 'Oshxona mebeli', 'Кухонная мебель', 'Kitchen furniture', 400000),
    ]),
  ];

  // ==================== USTALAR ====================

  static final Map<String, dynamic> _p1 = _provider(
      361, 'Akmal Karimov', '+998958893696', 'shayxontohur', '2025-02-10', 342,
      verified: true,
      experience: 8,
      description: "8 yillik tajribaga ega santexnikman. Suv isitgich, kran, unitaz va "
          "quvurlarni o'rnatish hamda ta'mirlash bilan shug'ullanaman. Ishni toza va "
          "o'z vaqtida bajaraman, kerakli asboblar o'zimda.");
  static final Map<String, dynamic> _p2 = _provider(
      412, 'Bobur Aliyev', '+998901112233', 'chilonzor', '2024-06-17', 128,
      verified: true, experience: 6);
  static final Map<String, dynamic> _p3 = _provider(
      455, 'Jamshid Rahimov', '+998935556677', 'yunusobod', '2024-08-02', 96,
      verified: true, experience: 5);
  static final Map<String, dynamic> _p4 = _provider(
      503, 'Dilnoza Ergasheva', '+998977778899', 'mirzo-ulugbek', '2025-01-10', 210,
      verified: true, experience: 4);
  static final Map<String, dynamic> _p5 = _provider(
      590, 'Sherzod Nazarov', '+998991234567', 'yakkasaroy', '2024-07-20', 64,
      verified: true, experience: 7);
  static final Map<String, dynamic> _p6 = _provider(
      620, "Ulug'bek Toshmatov", '+998944443322', 'yashnobod', '2023-10-05', 154,
      verified: true, experience: 10);
  static final Map<String, dynamic> _p7 = _provider(
      640, 'Sardor Yusupov', '+998909998877', 'yashnobod', '2025-04-14', 41,
      verified: true, experience: 3);
  static final Map<String, dynamic> _p9 = _provider(
      700, 'Rustam Qodirov', '+998935554433', 'yakkasaroy', '2024-09-03', 88,
      verified: true, experience: 7);
  static final Map<String, dynamic> _p8 = _provider(
      655, 'Jasur Toshmatov', '+998916667788', 'yunusobod', '2024-11-20', 57,
      verified: true, experience: 6);

  /// Ustalar reytingi (xizmat kartasi va filtr uchun).
  static const Map<int, double> _ratings = {
    361: 4.9,
    412: 4.8,
    455: 4.7,
    503: 4.9,
    590: 4.6,
    620: 4.7,
    640: 4.5,
    655: 4.8,
    700: 4.7,
  };

  /// Xizmat fotosuratlari (dizayn 1.1 / 2.x / 6.6) — `assets/images/services/photos/`.
  static const Map<int, String> _photos = {
    3301: 'sewer_pipe',
    1386: 'socket_switch',
    1959: 'ac_install',
    1957: 'washer_repair',
    526: 'apartment_cleaning',
    6101: 'wall_tiling',
    6102: 'room_painting',
    5101: 'pest_control',
    837: 'door_lock',
    712: 'toilet_install',
    1184: 'water_heater_install',
    4128: 'tap_replace',
    4129: 'pipe_repair',
    1961: 'washer_connect',
    2271: 'sewer_pipe',
    713: 'toilet_install',
    2788: 'chandelier_install',
    1955: 'ac_cleaning',
    2410: 'post_renovation_cleaning',
    1185: 'water_heater_repair',
    1186: 'gas_heater_install',
    1187: 'boiler_descaling',
    1188: 'radiator_install',
  };

  /// Galereya (dizayn 2.3 / 2.9): asosiy rasm + shu yo'nalishdagi boshqa
  /// rasmlar (5 tagacha). "Ariston suv isitgichini o'rnatish" — dizayndagidek.
  static const Map<int, List<String>> _galleryOverrides = {
    1184: [
      'water_heater_install',
      'tap_replace',
      'toilet_install',
      'pipe_repair',
      'water_heater_repair',
    ],
  };

  static const List<List<String>> _galleryGroups = [
    [
      'water_heater_install',
      'tap_replace',
      'toilet_install',
      'pipe_repair',
      'water_heater_repair',
      'shower_cabin',
      'sewer_pipe',
      'gas_heater_install',
      'boiler_descaling',
      'radiator_install',
    ],
    ['socket_switch', 'chandelier_install'],
    ['washer_repair', 'washer_connect', 'ac_install', 'ac_cleaning'],
    ['apartment_cleaning', 'post_renovation_cleaning'],
    ['wall_tiling', 'room_painting', 'door_lock'],
  ];

  static List<String> _galleryOf(int id) {
    const dir = 'assets/images/services/photos';
    final override = _galleryOverrides[id];
    if (override != null) return [for (final p in override) '$dir/$p.jpg'];
    final main = _photos[id];
    if (main == null) return const [];
    final group = _galleryGroups.firstWhere((g) => g.contains(main), orElse: () => [main]);
    return [
      '$dir/$main.jpg',
      for (final p in group.where((p) => p != main).take(4)) '$dir/$p.jpg',
    ];
  }

  // ==================== XIZMATLAR ====================

  /// Tartib — "Xizmatlar" tabidagi tartib (dizayn 2.1 / 2.6). Birinchi 10 tasi
  /// `top` — bosh sahifadagi "Ommabop xizmatlar" ham shu tartibda.
  /// [label] — kartadagi kategoriya belgisi ("Santexnik xizmati" va h.k.).
  static final List<Map<String, dynamic>> _services = [
    _service(3301, 2, 13, _p1, "Kanalizatsiya quvurini ta'mirlash",
        'Ремонт канализационной трубы', 'Sewer pipe repair', 'belgilangan', 180000, 300,
        label: _label('Santexnik xizmati', 'Сантехник', 'Plumbing'), top: true),
    _service(1386, 3, 20, _p2, "Rozetka va kalit o'rnatish",
        'Установка розеток и выключателей', 'Socket and switch installation', 'dona',
        60000, 288,
        label: _label('Elektrik xizmati', 'Электрик', 'Electrician'), top: true),
    _service(1957, 4, 30, _p3, "Kir yuvish mashinasini ta'mirlash",
        'Ремонт стиральной машины', 'Washing machine repair', 'belgilangan', 250000, 220,
        label: _label('Maishiy texnika mutaxassisi', 'Мастер бытовой техники',
            'Appliance technician'),
        top: true),
    _service(526, 5, 40, _p4, 'Kvartirani umumiy tozalash', 'Генеральная уборка квартиры',
        'General apartment cleaning', 'm2', 12000, 210,
        label: _label('Tozalash xizmati', 'Уборка', 'Cleaning'), top: true),
    _service(6101, 7, 61, _p6, 'Devorga kafel yotqizish', 'Укладка плитки на стену',
        'Wall tiling', 'm2', 90000, 115,
        label: _label('Kafelchi xizmati', 'Плиточник', 'Tiler'),
        hasProvider: false),
    _service(6102, 7, 62, _p6, "Xonani bo'yash", 'Покраска комнаты', 'Room painting',
        'm2', 25000, 160,
        label: _label("Bo'yoqchi xizmati", 'Маляр', 'Painter'), top: true),
    _service(1959, 8, 70, _p9, "Konditsioner o'rnatish", 'Установка кондиционера',
        'Air conditioner installation', 'dona', 450000, 236,
        label: _label('Konditsioner xizmati', 'Кондиционеры', 'Air conditioning',
            slug: 'konditsioner-maishiy'),
        top: true),
    _service(5101, 6, 50, _p5, "Tarakan va hasharotlarni yo'qotish",
        'Уничтожение тараканов и насекомых', 'Cockroach and pest control',
        'belgilangan', 300000, 140,
        label: _label('Dezinfeksiya xizmati', 'Дезинфекция', 'Disinfection'), top: true),
    _service(837, 7, 60, _p7, 'Eshik qulfini almashtirish', 'Замена дверного замка',
        'Door lock replacement', 'dona', 80000, 154,
        label: _label('Duradgor xizmati', 'Столяр', 'Carpenter', slug: 'duradgor'),
        top: true),
    _service(712, 2, 12, _p1, "Unitaz o'rnatish", 'Установка унитаза',
        'Toilet installation', 'dona', 150000, 365,
        label: _label('Santexnik xizmati', 'Сантехник', 'Plumbing'), top: true),
    // Usta profilidagi qolgan xizmatlar (dizayn 2.3 / 2.4).
    _service(1184, 2, 14, _p1, "Ariston suv isitgichini o'rnatish",
        'Установка водонагревателя Ariston', 'Ariston water heater installation',
        'dona', 325000, 359,
        label: _label('Santexnik xizmati', 'Сантехник', 'Plumbing')),
    _service(4128, 2, 10, _p1, 'Kran almashtirish', 'Замена крана', 'Tap replacement',
        'dona', 150000, 410,
        label: _label('Santexnik xizmati', 'Сантехник', 'Plumbing')),
    _service(4129, 2, 11, _p1, "Quvur ta'mirlash", 'Ремонт труб', 'Pipe repair',
        'belgilangan', 200000, 380,
        label: _label('Santexnik xizmati', 'Сантехник', 'Plumbing')),
    _service(1961, 4, 30, _p7, 'Kir yuvish mashinasini ulash',
        'Подключение стиральной машины', 'Washing machine connection', 'dona',
        180000, 362,
        label: _label('Maishiy texnika', 'Бытовая техника', 'Appliances')),
    _service(2271, 2, 10, _p1, 'Santexnik chaqiruvi', 'Вызов сантехника',
        'Plumber call-out', 'belgilangan', 350000, 177,
        label: _label('Santexnik xizmati', 'Сантехник', 'Plumbing')),
    _service(713, 2, 12, _p7, "Unitaz o'rnatish", 'Установка унитаза',
        'Toilet installation', 'belgilangan', 100000, 500,
        label: _label('Santexnik xizmati', 'Сантехник', 'Plumbing')),
    _service(2788, 3, 21, _p2, "Lyustra o'rnatish", 'Установка люстры',
        'Chandelier installation', 'belgilangan', 200000, 133,
        label: _label('Elektrik xizmati', 'Электрик', 'Electrician')),
    _service(1955, 8, 71, _p3, 'Konditsionerni tozalash', 'Чистка кондиционера',
        'Air conditioner cleaning', 'dona', 250000, 190,
        label: _label('Konditsioner mutaxassisi', 'Мастер кондиционеров', 'AC technician',
            slug: 'konditsioner-maishiy')),
    _service(2410, 5, 41, _p4, "Ta'mirdan keyingi tozalash", 'Уборка после ремонта',
        'Post-renovation cleaning', 'belgilangan', 400000, 120,
        label: _label('Tozalash xizmati', 'Уборка', 'Cleaning')),
    // "O'xshash xizmatlar" (dizayn 2.3) — boshqa ustalarning santexnika xizmatlari.
    _service(1185, 2, 14, _p7, "Suv isitgich ta'miri", 'Ремонт водонагревателя',
        'Water heater repair', 'belgilangan', 200000, 96,
        label: _label('Santexnik xizmati', 'Сантехник', 'Plumbing')),
    _service(1186, 2, 14, _p8, "Gaz kolonka o'rnatish", 'Установка газовой колонки',
        'Gas water heater installation', 'dona', 350000, 88,
        label: _label('Santexnik xizmati', 'Сантехник', 'Plumbing')),
    _service(1187, 2, 14, _p2, 'Boylerni tozalash (kalsiy)', 'Чистка бойлера от накипи',
        'Boiler descaling', 'belgilangan', 180000, 74,
        label: _label('Santexnik xizmati', 'Сантехник', 'Plumbing')),
    _service(1188, 2, 15, _p7, "Radiator o'rnatish", 'Установка радиатора',
        'Radiator installation', 'dona', 250000, 69,
        label: _label('Santexnik xizmati', 'Сантехник', 'Plumbing')),
  ];

  // ==================== USTALAR (providers feature uchun) ====================

  /// Barcha ustalar (backend JSON formatida).
  static List<Map<String, dynamic>> get providersJson =>
      [_p1, _p2, _p3, _p4, _p5, _p6, _p7, _p8, _p9];

  /// Berilgan id'lardagi xizmatlar (shu tartibda).
  static List<ServiceModel> servicesByIds(List<int> ids) => [
        for (final id in ids)
          for (final s in _services)
            if (s['id'] == id) ServiceModel.fromJson(s),
      ];

  /// Ustaning barcha xizmatlari (ko'p chaqirilganlari birinchi).
  static List<ServiceModel> servicesOfProvider(int providerId) {
    final items = _services.where((s) => s['provider_id'] == providerId).toList()
      ..sort((a, b) => (b['views'] as int).compareTo(a['views'] as int));
    return items.map(ServiceModel.fromJson).toList();
  }

  // ==================== BANNERLAR (bosh sahifa) ====================

  static List<BannerModel> banners() => [
        {
          'id': 1,
          'image': AppConstants.bannerImage,
          'action': 'none',
        },
        {
          'id': 2,
          'title_uz': 'Santexnik 1 soatda eshigingizda',
          'title_ru': 'Сантехник у вас за 1 час',
          'title_en': 'A plumber at your door in 1 hour',
          'subtitle_uz': "Tekshirilgan mutaxassislar, narx oldindan kelishiladi",
          'subtitle_ru': 'Проверенные мастера, цена заранее',
          'subtitle_en': 'Verified specialists, price agreed upfront',
          'icon': AppPngs.plumbing,
          'colors': ['#2563EB', '#1E40AF'],
          'action': 'category',
          'action_value': '2',
        },
        {
          'id': 3,
          'title_uz': 'Uy tozalashga 15% chegirma',
          'title_ru': 'Скидка 15% на уборку',
          'title_en': '15% off home cleaning',
          'subtitle_uz': 'Aksiya hafta oxirigacha amal qiladi',
          'subtitle_ru': 'Акция действует до конца недели',
          'subtitle_en': 'Offer valid until the end of the week',
          'icon': AppPngs.cleaning,
          'colors': ['#059669', '#047857'],
          'action': 'category',
          'action_value': '5',
        },
        {
          'id': 4,
          'title_uz': 'Muammoni yozing — AI mutaxassis topadi',
          'title_ru': 'Опишите проблему — AI найдёт мастера',
          'title_en': 'Describe the problem — AI finds a pro',
          'subtitle_uz': 'Jobbank AI yordamchisi 24/7 onlayn',
          'subtitle_ru': 'AI-помощник Jobbank онлайн 24/7',
          'subtitle_en': 'Jobbank AI assistant is online 24/7',
          'icon': AppPngs.robot,
          'colors': ['#7C3AED', '#5B21B6'],
          'action': 'assistant',
        },
        {
          'id': 5,
          'title_uz': 'Tezkor ariza qoldiring',
          'title_ru': 'Оставьте быструю заявку',
          'title_en': 'Leave a quick request',
          'subtitle_uz': "Operator 5 daqiqada qo'ng'iroq qiladi",
          'subtitle_ru': 'Оператор перезвонит за 5 минут',
          'subtitle_en': 'An operator will call you in 5 minutes',
          'icon': AppPngs.electrical,
          'colors': ['#EA580C', '#C2410C'],
          'action': 'quick_order',
        },
      ].map(BannerModel.fromJson).toList();

  // ==================== ENG KO'P CHAQIRILGANLAR (bosh sahifa) ====================

  /// Eng ko'p chaqirilgan (ko'rilgan) xizmatlar — kamayish tartibida.
  static List<ServiceModel> topServices({
    int? categoryId,
    int? subCategoryId,
    int limit = 5,
  }) {
    final filtered = _services.where((s) {
      // Ustasiz xizmatlar ro'yxatlarda ko'rsatilmaydi (dizayn 2.1 / 2.6).
      if (s['provider'] == null) return false;
      if (categoryId != null && s['category_id'] != categoryId) return false;
      if (subCategoryId != null && s['sub_category_id'] != subCategoryId) {
        return false;
      }
      return true;
    }).toList();
    // "Ommabop": avval `top` xizmatlar (ro'yxat tartibida), keyin ko'rishlar soni.
    final top = filtered.where((s) => s['is_top'] == 1).toList();
    final rest = filtered.where((s) => s['is_top'] != 1).toList()
      ..sort((a, b) => (b['views'] as int).compareTo(a['views'] as int));
    return [...top, ...rest].take(limit).map(ServiceModel.fromJson).toList();
  }

  /// `/api/services` kabi: filtr + 12 tadan sahifalash.
  static ServicesResultModel services({
    int? categoryId,
    String? keywords,
    int page = 1,
    ServiceFilter filter = ServiceFilter.empty,
  }) {
    final query = keywords?.trim().toLowerCase() ?? '';
    final filtered = _services.where((s) {
      if (s['provider'] == null) return false;
      if (categoryId != null && s['category_id'] != categoryId) return false;
      if (filter.categoryIds.isNotEmpty && !filter.categoryIds.contains(s['category_id'])) {
        return false;
      }
      if (filter.subCategoryId != null && s['sub_category_id'] != filter.subCategoryId) {
        return false;
      }
      final price = double.parse(s['price'] as String);
      if (filter.minPrice != null && price < filter.minPrice!) return false;
      if (filter.maxPrice != null && price > filter.maxPrice!) return false;
      final rating = s['rating'] as double?;
      if (filter.minRating != null && (rating == null || rating < filter.minRating!)) {
        return false;
      }
      if (query.isEmpty) return true;
      return [s['title_uz'], s['title_ru'], s['title_en']]
          .any((t) => t.toString().toLowerCase().contains(query));
    }).toList();

    final start = (page - 1) * pageSize;
    final items = start >= filtered.length
        ? <Map<String, dynamic>>[]
        : filtered.skip(start).take(pageSize).toList();

    return ServicesResultModel.fromJson({
      'services': items,
      'total_count': filtered.length,
      'has_more': start + items.length < filtered.length,
    });
  }

  // ==================== YORDAMCHILAR ====================

  static Map<String, dynamic> _category(
    int id,
    String slug,
    String uz,
    String ru,
    String en,
    String image,
    List<Map<String, dynamic>> children,
  ) {
    return {
      'id': id,
      'parent_id': null,
      'title_uz': uz,
      'title_ru': ru,
      'title_en': en,
      'slug': slug,
      'description_uz': "$uz — tez va ishonchli, tajribali mutaxassislar tomonidan.",
      'description_ru': '$ru — быстро и надёжно, опытными мастерами.',
      'description_en': '$en — fast and reliable, by experienced specialists.',
      'image': image,
      'price': null,
      'is_featured': 1,
      'children': children,
    };
  }

  static Map<String, dynamic> _sub(
    int id,
    int parentId,
    String uz,
    String ru,
    String en,
    int price,
  ) {
    return {
      'id': id,
      'parent_id': parentId,
      'title_uz': uz,
      'title_ru': ru,
      'title_en': en,
      'slug': 'sub-$id',
      'description_uz': "$uz. Chaqiruv narxi standart, qo'shimcha ishlar alohida kelishiladi.",
      'description_ru': '$ru. Стоимость вызова стандартная, доп. работы оговариваются отдельно.',
      'description_en': '$en. Standard call-out price, extra work is agreed separately.',
      'image': null,
      'price': '$price.00',
      'is_featured': 1,
    };
  }

  static Map<String, dynamic> _provider(
    int id,
    String name,
    String phone,
    String district,
    String createdAt,
    int orders, {
    bool verified = false,
    int? experience,
    String? description,
  }) {
    return {
      'id': id,
      'full_name': name,
      'phone': phone,
      'avatar': null,
      'address': district,
      // Dizayn 2.4 / 2.5: "Mutaxassis haqida".
      'description': description ??
          (experience == null
              ? null
              : "$experience yillik tajribaga ega mutaxassisman. Ishni toza va o'z vaqtida "
                  "bajaraman, kerakli asboblar o'zimda."),
      'status': 'Aktiv',
      'is_verified': verified,
      'orders_count': orders,
      'created_at': '${createdAt}T09:00:00.000000Z',
      'experience_years': experience,
      'rating': _ratings[id],
    };
  }

  /// Kartadagi kategoriya belgisi (xizmat ichidagi `category` obyekti).
  static Map<String, String> _label(String uz, String ru, String en, {String? slug}) {
    return {
      'uz': uz,
      'ru': ru,
      'en': en,
      if (slug != null) 'slug': slug,
    };
  }

  static Map<String, dynamic> _service(
    int id,
    int categoryId,
    int subCategoryId,
    Map<String, dynamic> provider,
    String uz,
    String ru,
    String en,
    String typePrice,
    int price,
    int views, {
    String? image,
    bool hasProvider = true,
    bool top = false,
    Map<String, String>? label,
  }) {
    final category = _categories.firstWhere((c) => c['id'] == categoryId);
    final children = category['children'] as List<Map<String, dynamic>>;
    final sub = children.firstWhere((c) => c['id'] == subCategoryId);
    final categoryWithoutChildren = Map<String, dynamic>.from(category)
      ..remove('children');
    if (label != null) {
      categoryWithoutChildren
        ..['title_uz'] = label['uz']
        ..['title_ru'] = label['ru']
        ..['title_en'] = label['en'];
      if (label['slug'] != null) categoryWithoutChildren['slug'] = label['slug'];
    }

    return {
      'id': id,
      'category_id': categoryId,
      'sub_category_id': subCategoryId,
      'provider_id': hasProvider ? provider['id'] : null,
      'title_uz': uz,
      'title_ru': ru,
      'title_en': en,
      'slug': 'service-$id',
      'description_uz':
          "$uz xizmati. Tajribali mutaxassislarimiz joyida diagnostika qilib, ishni sifatli va o'z vaqtida bajarishadi. Narx oldindan kelishiladi, yashirin to'lovlar yo'q.",
      'description_ru':
          '$ru. Наши опытные мастера проведут диагностику на месте и выполнят работу качественно и в срок. Цена согласовывается заранее, без скрытых платежей.',
      'description_en':
          '$en. Our experienced specialists diagnose on site and complete the job with quality and on time. The price is agreed in advance, no hidden fees.',
      // Statik rejimda — ilovadagi foto; rasm bo'lmasa kartada kategoriyaning
      // 3D ikonkasi ko'rsatiladi.
      'image': image ??
          (_photos[id] == null ? null : 'assets/images/services/photos/${_photos[id]}.jpg'),
      'images': image == null ? _galleryOf(id) : const <String>[],
      'type_price': typePrice,
      'price': '$price.00',
      'is_top': top ? 1 : 0,
      'duration_hours': null,
      'is_active': 1,
      'views': views,
      'rating': hasProvider ? _ratings[provider['id']] : null,
      'category': categoryWithoutChildren,
      'sub_category': sub,
      // Usta yo'q xizmat — "Hozircha mavjud emas" holati.
      'provider': hasProvider ? provider : null,
    };
  }
}
