import '../../../../src.dart';

abstract interface class ChatRemoteDataSource {
  Future<List<ChatThreadEntity>> getThreads();

  Future<List<ChatMessageEntity>> getMessages(String orderNumber);

  Future<ChatMessageEntity> sendMessage(SendChatMessageParams params);
}

/// Usta bilan chat (dizayn 5.8 / 5.9).
///
/// STATIK REJIM: suhbatlar va xabarlar xotirada saqlanadi (ilova qayta
/// ochilganda boshlang'ich holatga qaytadi).
@LazySingleton(as: ChatRemoteDataSource)
class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  // API ulanganda ishlatiladi (hozir statik rejim).
  // ignore: unused_field
  final Dio _dio;

  ChatRemoteDataSourceImpl(this._dio);

  List<ChatThreadEntity>? _threads;
  final Map<String, List<ChatMessageEntity>> _messages = {};

  static DateTime _at(int daysAgo, int hour, int minute) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - daysAgo, hour, minute);
  }

  static String _hm(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  List<ChatThreadEntity> get _threadsOrInit => _threads ??= [
        ChatThreadEntity(
          orderNumber: 'JB-20482',
          serviceTitle: "Suv isitgich o'rnatish",
          status: MyOrderStatus.assigned,
          masterName: 'Akmal Karimov',
          masterId: 361,
          masterPhone: '+998958893696',
          specialty: 'Santexnik',
          lastMessage: '',
          lastFromMe: true,
          lastPhotos: 2,
          lastVideos: 1,
          lastAt: _at(0, 15, 1),
        ),
        ChatThreadEntity(
          orderNumber: 'JB-20471',
          serviceTitle: 'Kir yuvish mashinasini ulash',
          status: MyOrderStatus.inProgress,
          masterName: 'Jamshid Rahimov',
          masterId: 455,
          masterPhone: '+998935556677',
          specialty: 'Maishiy texnika',
          lastMessage: 'Ishni boshladim, taxminan 1 soatda tugataman.',
          lastAt: _at(0, 14, 20),
          unread: 2,
        ),
        ChatThreadEntity(
          orderNumber: 'JB-20476',
          serviceTitle: "Rozetka va kalit o'rnatish",
          status: MyOrderStatus.assigned,
          masterName: 'Bobur Aliyev',
          masterId: 412,
          masterPhone: '+998901112233',
          specialty: 'Elektrik',
          lastMessage: 'Ertaga soat 10:00 da yetib boraman.',
          lastAt: _at(1, 18, 12),
          unread: 1,
        ),
        ChatThreadEntity(
          orderNumber: 'JB-20410',
          serviceTitle: 'Kvartirani umumiy tozalash',
          status: MyOrderStatus.completed,
          masterName: 'Dilshod Nazarov',
          masterPhone: '+998977778899',
          specialty: 'Tozalash',
          lastMessage: 'Rahmat, yana murojaat qiling!',
          lastAt: _at(3, 13, 5),
        ),
      ];

  List<ChatMessageEntity> _seed(String number) {
    ChatMessageEntity m(
      ChatMessageKind kind,
      String text,
      DateTime at, [
      List<ChatAttachment> attachments = const [],
    ]) =>
        ChatMessageEntity(
          id: '$number-${at.millisecondsSinceEpoch}-${kind.name}-${text.length}',
          kind: kind,
          text: text,
          sentAt: at,
          attachments: attachments,
        );
    const photos = 'assets/images/services/photos';
    switch (number) {
      case 'JB-20482':
        return [
          m(ChatMessageKind.system, 'Bugun · Akmal Karimov biriktirildi · ${_hm(_at(0, 14, 55))}',
              _at(0, 14, 55)),
          m(ChatMessageKind.me,
              'Assalomu alaykum! Suv isitgich 80 litrli, eski kranlar ham almashtirilsin.',
              _at(0, 14, 56)),
          m(ChatMessageKind.master,
              'Va alaykum assalom! Kranlar va suv isitgich turgan joyning rasmini yubora olasizmi?',
              _at(0, 14, 58)),
          m(ChatMessageKind.me, 'Mana, eski kranlar va suv isitgich joyi', _at(0, 15, 1), const [
            ChatAttachment(path: '$photos/water_heater_install.jpg'),
            ChatAttachment(path: '$photos/shower_cabin.jpg'),
            ChatAttachment(
              path: '$photos/water_heater_repair.jpg',
              isVideo: true,
              duration: Duration(seconds: 24),
            ),
          ]),
          m(ChatMessageKind.master,
              "Rahmat, ko'rdim. Kerakli kranlarni olib, 15:30 da yetib boraman.", _at(0, 15, 3)),
          m(ChatMessageKind.system, 'Ish boshlandi · 15:35', _at(0, 15, 35)),
        ];
      case 'JB-20471':
        return [
          m(ChatMessageKind.system, 'Bugun · Jamshid Rahimov biriktirildi · 08:52', _at(0, 8, 52)),
          m(ChatMessageKind.master, "Assalomu alaykum! 09:20 da yetib boraman.", _at(0, 8, 55)),
          m(ChatMessageKind.me, 'Yaxshi, kutaman.', _at(0, 8, 57)),
          m(ChatMessageKind.system, 'Ish boshlandi · 09:20', _at(0, 9, 20)),
          m(ChatMessageKind.master, 'Shlanglarni ham almashtirib qo\'yaman.', _at(0, 14, 18)),
          m(ChatMessageKind.master, 'Ishni boshladim, taxminan 1 soatda tugataman.',
              _at(0, 14, 20)),
        ];
      case 'JB-20476':
        return [
          m(ChatMessageKind.system, 'Kecha · Bobur Aliyev biriktirildi · 17:40', _at(1, 17, 40)),
          m(ChatMessageKind.me, 'Assalomu alaykum! Qachon kela olasiz?', _at(1, 18, 2)),
          m(ChatMessageKind.master, 'Ertaga soat 10:00 da yetib boraman.', _at(1, 18, 12)),
        ];
      case 'JB-20410':
        return [
          m(ChatMessageKind.system, 'Ish yakunlandi', _at(3, 13, 0)),
          m(ChatMessageKind.me, 'Hammasi juda yaxshi, rahmat!', _at(3, 13, 3)),
          m(ChatMessageKind.master, 'Rahmat, yana murojaat qiling!', _at(3, 13, 5)),
        ];
    }
    return [];
  }

  @override
  Future<List<ChatThreadEntity>> getThreads() async {
    // API: backend ulanganda quyidagini yoqing va statik qismni olib tashlang.
    // return dioGuard(() async {
    //   final response = await _dio.get(ApiConst.chats);
    //   return jsonList(response.data).map(ChatThreadModel.fromJson).toList();
    // });

    // STATIK:
    await StaticMode.delay(300);
    final items = [..._threadsOrInit]..sort((a, b) => b.lastAt.compareTo(a.lastAt));
    return items;
  }

  @override
  Future<List<ChatMessageEntity>> getMessages(String orderNumber) async {
    // API: backend ulanganda quyidagini yoqing va statik qismni olib tashlang.
    // return dioGuard(() async {
    //   final response = await _dio.get(ApiConst.chatMessages(orderNumber));
    //   return jsonList(response.data).map(ChatMessageModel.fromJson).toList();
    // });

    // STATIK:
    await StaticMode.delay(300);
    final messages = _messages.putIfAbsent(orderNumber, () => _seed(orderNumber));
    // Ochilgan suhbat o'qilgan hisoblanadi.
    _threads = [
      for (final t in _threadsOrInit)
        t.orderNumber == orderNumber ? t.copyWith(unread: 0) : t,
    ];
    return List.unmodifiable(messages);
  }

  @override
  Future<ChatMessageEntity> sendMessage(SendChatMessageParams params) async {
    // API: backend ulanganda quyidagini yoqing va statik qismni olib tashlang.
    // return dioGuard(() async {
    //   final response = await _dio.post(
    //     ApiConst.chatMessages(params.orderNumber),
    //     data: {'text': params.text},
    //   );
    //   return ChatMessageModel.fromJson(jsonMap(response.data));
    // });

    // STATIK:
    await StaticMode.delay(150);
    final now = DateTime.now();
    final message = ChatMessageEntity(
      id: '${params.orderNumber}-${now.microsecondsSinceEpoch}',
      kind: ChatMessageKind.me,
      text: params.text,
      sentAt: now,
      // API: fayllar avval yuklanadi (multipart), keyin URL'lari yuboriladi.
      attachments: params.attachments,
    );
    _messages.putIfAbsent(params.orderNumber, () => _seed(params.orderNumber)).add(message);
    _threads = [
      for (final t in _threadsOrInit)
        t.orderNumber == params.orderNumber
            ? t.copyWith(
                lastMessage: params.text,
                lastFromMe: true,
                lastPhotos: params.attachments.where((a) => !a.isVideo).length,
                lastVideos: params.attachments.where((a) => a.isVideo).length,
                lastAt: now,
              )
            : t,
    ];
    return message;
  }
}
