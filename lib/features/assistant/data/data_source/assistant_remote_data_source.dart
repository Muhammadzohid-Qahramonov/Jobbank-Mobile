import '../../../../src.dart';

abstract interface class AssistantRemoteDataSource {
  Future<AssistantMessage> reply(AssistantQuery query);
}

/// AI yordamchi.
///
/// * Kirgan foydalanuvchi — mobil API (`POST /user/assistant`): avval
///   `stage=phone` (profildagi telefon ishlatiladi), so'ng `stage=issue` —
///   server muammoni tahlil qiladi va kategoriyani (`analysis.category_id`)
///   qaytaradi. `confirm` (buyurtma yaratish) avtomatik chaqirilmaydi —
///   foydalanuvchi mos xizmatlarni ochadi yoki tezkor ariza beradi.
/// * Mehmon — `POST /public/assistant` (tokensiz, faqat kategoriyani aniqlaydi).
/// * Qisqa matn (< 10 belgi) yoki server xatosi — kalit so'zlar bo'yicha
///   lokal javob.
@LazySingleton(as: AssistantRemoteDataSource)
class AssistantRemoteDataSourceImpl implements AssistantRemoteDataSource {
  final Dio _dio;
  final AuthTokenStore _tokens;

  AssistantRemoteDataSourceImpl(this._dio, this._tokens);

  /// Server `issue` uchun kamida 10 belgi talab qiladi.
  static const int _minIssueLength = 10;

  /// Shu sessiyada telefon bosqichi o'tganmi.
  bool _phoneReady = false;

  /// Kalit so'z → kategoriya id (jobbank.uz kategoriyalari).
  static const Map<int, List<String>> _keywords = {
    2: ['santex', 'kran', 'quvur', 'unitaz', 'vanna', 'suv', 'сантех', 'кран', 'труб', 'унитаз', 'plumb', 'pipe', 'toilet', 'water'],
    3: ['elektr', 'rozetka', 'lyustra', 'sim', 'svet', 'электр', 'розет', 'люстр', 'свет', 'electric', 'socket', 'light'],
    8: ['konditsioner', 'кондиц', 'conditioner'],
    4: ['kir yuv', 'muzlatgich', 'texnika', 'стирал', 'холодил', 'техник', 'washing', 'fridge', 'appliance'],
    5: ['tozala', 'uborka', 'убор', 'чист', 'clean'],
    6: ['dezinfek', 'tarakan', 'hashar', 'sichqon', 'дезинф', 'таракан', 'насеком', 'крыс', 'pest', 'cockroach', 'insect'],
    9: ['mebel', 'shkaf', 'мебел', 'шкаф', 'furniture'],
    7: ["ta'mir", 'tamir', 'kafel', "bo'yoq", 'eshik', 'deraza', 'ремонт', 'плитк', 'покрас', 'двер', 'окн', 'repair', 'tile', 'paint', 'door', 'window'],
  };

  @override
  Future<AssistantMessage> reply(AssistantQuery query) async {
    if (query.message.trim().length >= _minIssueLength) {
      try {
        final reply = await _tokens.hasToken()
            ? await _serverReply(query)
            : await _publicReply(query);
        if (reply != null) return reply;
      } catch (_) {
        // Server javob bermasa (yoki limit — 429) — lokal javob.
      }
    }
    return _localReply(query);
  }

  /// Mehmon: `POST /public/assistant {message}` — tokensiz, faqat
  /// kategoriyani aniqlaydi (buyurtma yaratmaydi). Limit: 10/daqiqa.
  Future<AssistantMessage?> _publicReply(AssistantQuery query) async {
    final Map<String, dynamic> result;
    try {
      final response = await _dio.post(
        ApiConst.publicAssistant,
        data: {'message': query.message.trim()},
      );
      result = jsonMap(response.data);
    } on DioException catch (e) {
      final body = jsonMap(e.response?.data);
      if (body.isEmpty) rethrow;
      return null;
    }
    if (result['success'] == false) return null;
    return _fromAnalysis(query, result);
  }

  /// `analysis.category_id` bo'lsa — mos xizmatlar; aks holda server matni
  /// va tezkor ariza taklifi.
  AssistantMessage? _fromAnalysis(AssistantQuery query, Map<String, dynamic> result) {
    final message = jsonString(result['message']).trim();
    final analysis = jsonMap(result['analysis']);
    final categoryId = jsonIntOrNull(analysis['category_id']);
    if (categoryId != null) {
      return AssistantMessage(
        text: _found(query.lang, categoryId),
        isUser: false,
        categoryId: categoryId,
      );
    }
    if (message.isEmpty) return null;
    return AssistantMessage(text: message, isUser: false, suggestQuickOrder: true);
  }

  Future<AssistantMessage?> _serverReply(AssistantQuery query) async {
    if (!_phoneReady) {
      final phone = await _stage('phone');
      final stage = jsonString(phone['stage']);
      if (phone['success'] == false || stage == 'need_phone') return null;
      _phoneReady = true;
    }
    final result = await _stage('issue', value: query.message.trim());
    if (jsonString(result['stage']) == 'need_phone') {
      // Server holati tozalangan (yoki boshqa akkaunt) — keyingi safar qaytadan.
      _phoneReady = false;
      return null;
    }
    if (result['success'] == false) return null;
    // Server tasdiqlashni so'raydi — ilovada mos xizmatlar ko'rsatiladi.
    return _fromAnalysis(query, result);
  }

  Future<Map<String, dynamic>> _stage(String stage, {String? value}) async {
    try {
      final response = await _dio.post(
        ApiConst.assistant,
        data: {'stage': stage, if (value != null) 'value': value},
      );
      return jsonMap(response.data);
    } on DioException catch (e) {
      // 422 ham `{success:false, message}` ko'rinishida keladi.
      final body = jsonMap(e.response?.data);
      if (body.isNotEmpty) return body;
      rethrow;
    }
  }

  Future<AssistantMessage> _localReply(AssistantQuery query) async {
    await StaticMode.delay(400);
    final text = query.message.toLowerCase();
    for (final entry in _keywords.entries) {
      if (entry.value.any(text.contains)) {
        return AssistantMessage(
          text: _found(query.lang, entry.key),
          isUser: false,
          categoryId: entry.key,
        );
      }
    }
    return AssistantMessage(
      text: _notFound(query.lang),
      isUser: false,
      suggestQuickOrder: true,
    );
  }

  /// Kategoriya bo'yicha javob (dizayn 1.7).
  static const Map<int, String> _foundUz = {
    2: "Bu santexnika muammosiga o'xshaydi. Tekshirilgan santexniklarimizdan birini chaqirishingiz mumkin 👇",
    3: "Bu elektrika muammosiga o'xshaydi. Tekshirilgan elektriklarimizdan birini chaqirishingiz mumkin 👇",
    4: "Bu maishiy texnika muammosiga o'xshaydi. Tajribali mutaxassislarimizdan birini chaqirishingiz mumkin 👇",
    5: "Tozalash xizmatlarimizdan birini tanlashingiz mumkin 👇",
    6: "Dezinfeksiya xizmatlarimizdan birini tanlashingiz mumkin 👇",
    7: "Bu ta'mirlash ishiga o'xshaydi. Tekshirilgan mutaxassislarimizdan birini chaqirishingiz mumkin 👇",
    8: "Bu konditsioner muammosiga o'xshaydi. Konditsioner mutaxassislarimizdan birini chaqirishingiz mumkin 👇",
    9: "Mebel yig'ish mutaxassislarimizdan birini chaqirishingiz mumkin 👇",
  };

  String _found(String lang, int categoryId) {
    switch (lang) {
      case 'ru':
        return 'Похоже, вам подойдут эти услуги. Нажмите кнопку ниже, чтобы посмотреть мастеров и цены.';
      case 'en':
        return 'Looks like these services fit your request. Tap the button below to see specialists and prices.';
      default:
        final uz = _foundUz[categoryId] ??
            "Sizga quyidagi xizmatlar mos keladi. Mutaxassislar va narxlarni ko'rish uchun pastdagi tugmani bosing.";
        return lang == AppLocale.uzCyrl ? UzCyrillic.convert(uz) : uz;
    }
  }

  String _notFound(String lang) {
    switch (lang) {
      case 'ru':
        return 'Опишите проблему подробнее (например: «течёт кран»). Или оставьте быструю заявку — мастер сам вам перезвонит.';
      case 'en':
        return 'Please describe the problem in more detail (e.g. "leaking tap"). Or leave a quick request — a specialist will call you back.';
      default:
        const uz =
            "Muammoni batafsilroq yozing (masalan: «kran oqyapti»). Yoki tezkor ariza qoldiring — mutaxassis o'zi qo'ng'iroq qiladi.";
        return lang == AppLocale.uzCyrl ? UzCyrillic.convert(uz) : uz;
    }
  }
}
