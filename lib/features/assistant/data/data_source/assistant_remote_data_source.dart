import '../../../../src.dart';

abstract interface class AssistantRemoteDataSource {
  Future<AssistantMessage> reply(AssistantQuery query);
}

/// Saytdagi "AI order assistant" (`/ai/order-assistant`).
/// STATIK REJIM: kalit so'zlar bo'yicha javob beradi.
@LazySingleton(as: AssistantRemoteDataSource)
class AssistantRemoteDataSourceImpl implements AssistantRemoteDataSource {
  // API ulanganda ishlatiladi (hozir statik rejim).
  // ignore: unused_field
  final Dio _dio;

  AssistantRemoteDataSourceImpl(this._dio);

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
    // API: backend ulanganda quyidagini yoqing va statik qismni olib tashlang.
    // return dioGuard(() async {
    //   final response = await _dio.post(
    //     '/ai/order-assistant',
    //     data: {'message': query.message},
    //     options: WebRequestOptions.json(),
    //   );
    //   final map = jsonMap(response.data);
    //   return AssistantMessage(
    //     text: jsonString(map['reply'] ?? map['message']),
    //     isUser: false,
    //   );
    // });

    // STATIK:
    await StaticMode.delay(900);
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
