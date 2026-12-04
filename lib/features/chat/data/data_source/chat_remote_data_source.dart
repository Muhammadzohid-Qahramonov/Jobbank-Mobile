import '../../../../src.dart';

abstract interface class ChatRemoteDataSource {
  Future<List<ChatThreadEntity>> getThreads();

  Future<ChatMessagesPage> getMessages(String orderNumber);

  /// Eskiroq xabarlar: `?before_id=` (eskidan yangiga tartiblangan).
  Future<ChatMessagesPage> getOlderMessages(String orderNumber, int beforeId);

  Future<ChatMessageEntity> sendMessage(SendChatMessageParams params);

  /// Real vaqt: `private-order.{id}` → `message.sent`, `messages.read`.
  Stream<ChatLiveEvent> watchMessages(String orderNumber);

  /// Suhbatlar ro'yxati o'zgardi: `private-user.{id}` → `chat.updated`.
  Stream<void> watchThreads();

  /// Usta suhbatni o'qidi: `private-order.{id}` → `messages.read` —
  /// `last_read_message_id`. Xabarlarni o'qilgan qilmaydi (ro'yxat uchun).
  Stream<int> watchReads(String orderNumber);
}

/// Usta bilan chat (dizayn 5.8 / 5.9) — mobil API (🔒):
///
/// * Suhbatlar: `GET /user/chats` (`last_message`, `unread_count`, `peer`).
/// * Xabarlar: `GET /user/orders/{id}/messages` (yangidan eskiga, sahifalab);
///   ochilganda `POST .../messages/read`.
/// * Yuborish: `POST /user/orders/{id}/messages` — `{text, client_id}` yoki
///   multipart `text` + `files[]` (rasm / video, ≤ 5 ta) + `client_id`. Boshqa tomonga push va
///   Pusher `private-order.{id}` / `message.sent` ketadi.
///
/// Mehmonda — suhbat yo'q.
@LazySingleton(as: ChatRemoteDataSource)
class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  static const int _perPage = 50;

  /// Eskiroq xabarlar sahifasi.
  static const int olderPageSize = 30;

  final Dio _dio;
  final AuthTokenStore _tokens;
  final RealtimeClient _realtime;

  ChatRemoteDataSourceImpl(this._dio, this._tokens, this._realtime);

  @override
  Stream<ChatLiveEvent> watchMessages(String orderNumber) async* {
    final id = MyOrderApiMapper.idOf(orderNumber);
    if (id == null || !await _tokens.hasToken()) return;
    // Hodisadagi `is_mine` yuboruvchiga nisbatan hisoblanadi — o'zimizni
    // `sender_id` bo'yicha aniqlaymiz.
    final me = await _myId();
    await for (final event in _realtime.privateEvents(
      'private-order.$id',
      const ['message.sent', 'messages.read'],
    )) {
      final payload = event.data;
      if (event.event == 'messages.read') {
        // `{order_id, reader_id, read_at, last_read_message_id}`.
        final reader = jsonIntOrNull(payload['reader_id']);
        final last = jsonIntOrNull(payload['last_read_message_id']);
        if (last != null && (me == null || reader != me)) yield ChatLiveRead(last);
        continue;
      }
      final raw = payload['message'] is Map ? jsonMap(payload['message']) : payload;
      if (raw.isEmpty) continue;
      final sender = jsonIntOrNull(raw['sender_id']);
      final type = jsonStringOrNull(raw['sender_type']);
      // `is_mine` yuboruvchiga nisbatan — `sender_id` / `sender_type` ishlatiladi.
      final mine = me != null && sender != null ? sender == me : type == 'client';
      // Suhbat ochiq — kelgan xabar o'qilgan.
      if (!mine) _dio.post(ApiConst.orderMessagesRead(id)).ignore();
      yield ChatLiveMessage(_message(raw, mine: mine));
    }
  }

  @override
  Stream<void> watchThreads() async* {
    if (!await _tokens.hasToken()) return;
    final me = await _myId();
    if (me == null) return;
    await for (final _ in _realtime.privateEvents('private-user.$me', const ['chat.updated'])) {
      yield null;
    }
  }

  @override
  Stream<int> watchReads(String orderNumber) async* {
    final id = MyOrderApiMapper.idOf(orderNumber);
    if (id == null || !await _tokens.hasToken()) return;
    final me = await _myId();
    await for (final event in _realtime.privateEvents('private-order.$id', const ['messages.read'])) {
      final reader = jsonIntOrNull(event.data['reader_id']);
      final last = jsonIntOrNull(event.data['last_read_message_id']);
      if (last != null && (me == null || reader != me)) yield last;
    }
  }

  Future<int?> _myId() async {
    try {
      return jsonIntOrNull((await ProfileCache.user(_dio))['id']);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<ChatMessagesPage> getOlderMessages(String orderNumber, int beforeId) async {
    final id = MyOrderApiMapper.idOf(orderNumber);
    if (id == null || !await _tokens.hasToken()) {
      return const ChatMessagesPage(messages: [], hasMore: false);
    }
    return dioGuard(() async {
      final response = await _dio.get(
        ApiConst.orderMessages(id),
        queryParameters: {'before_id': beforeId, 'per_page': olderPageSize},
      );
      return _page(response.data, olderPageSize);
    });
  }

  /// Server xabarlarni YANGIDAN ESKIGA qaytaradi (`before_id` kursori);
  /// ilovada eskidan yangiga tartiblanadi. `has_more` bo'lmasa (eski
  /// server) — sahifa to'lganiga qarab taxmin qilinadi.
  ChatMessagesPage _page(dynamic body, int perPage) {
    final data = jsonMap(_data(body));
    final messages = [
      for (final item in jsonList(data['messages'])) _message(jsonMap(item)),
    ]..sort((a, b) => a.sentAt.compareTo(b.sentAt));
    final hasMore = data['has_more'];
    return ChatMessagesPage(
      messages: messages,
      hasMore: hasMore is bool ? hasMore : messages.length >= perPage,
    );
  }

  @override
  Future<List<ChatThreadEntity>> getThreads() async {
    if (!await _tokens.hasToken()) return const [];
    return dioGuard(() async {
      final response = await _dio.get(ApiConst.userChats);
      final data = _data(response.data);
      final list = data is List
          ? data
          : jsonList(jsonMap(data)['chats'] ?? jsonMap(data)['threads'] ?? jsonMap(data)['items']);
      final items = [for (final item in list) _thread(jsonMap(item))]
        ..sort((a, b) => b.lastAt.compareTo(a.lastAt));
      return items;
    });
  }

  @override
  Future<ChatMessagesPage> getMessages(String orderNumber) async {
    final id = MyOrderApiMapper.idOf(orderNumber);
    if (id == null || !await _tokens.hasToken()) {
      return const ChatMessagesPage(messages: [], hasMore: false);
    }
    return dioGuard(() async {
      // Eng yangi [_perPage] ta xabar (`page` yuborilmaydi — kursor rejimi).
      final response = await _dio.get(
        ApiConst.orderMessages(id),
        queryParameters: {'per_page': _perPage},
      );
      final page = _page(response.data, _perPage);
      // Ochilgan suhbat — o'qilgan (xato bo'lsa ham ro'yxat ko'rsatiladi).
      _dio.post(ApiConst.orderMessagesRead(id)).ignore();
      return page;
    });
  }

  @override
  Future<ChatMessageEntity> sendMessage(SendChatMessageParams params) {
    final id = MyOrderApiMapper.idOf(params.orderNumber);
    if (id == null) {
      return Future.error(ServerException(AppErrors.orderNotFound, statusCode: 404));
    }
    return dioGuard(() async {
      final files = params.attachments.where((a) => !a.isAsset && !a.isNetwork).toList();
      final Object body;
      final clientId = params.clientId;
      if (files.isEmpty) {
        body = {'text': params.text, if (clientId != null) 'client_id': clientId};
      } else {
        body = FormData.fromMap({
          if (params.text.trim().isNotEmpty) 'text': params.text.trim(),
          if (clientId != null) 'client_id': clientId,
          'files': [
            for (final f in files.take(5))
              await MultipartFile.fromFile(f.path, filename: f.path.split('/').last),
          ],
        }, ListFormat.multiCompatible);
      }
      final response = await _dio.post(ApiConst.orderMessages(id), data: body);
      // Javob xabarning o'zi yoki `{message: {...}}` bo'lishi mumkin; o'zimiz
      // yuborgan xabar — doim bizniki (`is_mine` bo'lmasa ham).
      final data = jsonMap(_data(response.data));
      final json = data['message'] is Map ? jsonMap(data['message']) : data;
      return _message(json, mine: true);
    });
  }

  // ==================== MAPPING ====================

  static String? _thumb(dynamic value) {
    final raw = jsonStringOrNull(value)?.trim();
    return raw == null || raw.isEmpty ? null : ApiConst.imageUrl(raw);
  }

  static ChatMessageEntity _message(Map<String, dynamic> json, {bool? mine}) {
    final isMine = mine ?? jsonBool(json['is_mine']);
    final sender = jsonIntOrNull(json['sender_id']);
    final system = !isMine &&
        (json['sender_type'] == 'system' || (sender == null && json['type'] == 'system'));
    return ChatMessageEntity(
      id: '${json['id'] ?? DateTime.now().microsecondsSinceEpoch}',
      kind: system
          ? ChatMessageKind.system
          : (isMine ? ChatMessageKind.me : ChatMessageKind.master),
      text: jsonString(json['text']),
      isRead: jsonBool(json['is_read']),
      clientId: jsonStringOrNull(json['client_id']),
      sentAt: jsonDate(json['created_at'])?.toLocal() ?? DateTime.now(),
      attachments: _attachments(json),
    );
  }

  /// Xabardagi rasm/videolar. Asosiy shakl — `files[] {url, type, thumbnail_url,
  /// duration}`; boshqa manbalar (veb panel, eski xabarlar) uchun
  /// `attachments` / `media` / `images`, satr ko'rinishidagi havolalar va
  /// bitta faylli maydonlar (`file_url`, `image_url`) ham qabul qilinadi.
  static List<ChatAttachment> _attachments(Map<String, dynamic> json) {
    final type = jsonString(json['type']);
    final raw = [
      ...jsonList(json['files']),
      ...jsonList(json['attachments']),
      ...jsonList(json['media']),
      ...jsonList(json['images']),
      if (json['file_url'] != null) json['file_url'],
      if (json['image_url'] != null) json['image_url'],
      if (json['file'] is String) json['file'],
    ];
    final result = <ChatAttachment>[];
    for (final f in raw) {
      final map = f is Map ? jsonMap(f) : <String, dynamic>{};
      final url = (f is String
              ? f
              : jsonString(map['url'] ?? map['path'] ?? map['file_url'] ?? map['file'] ?? map['src']))
          .trim();
      if (url.isEmpty) continue;
      final fileType = jsonString(map['type'] ?? map['mime'] ?? (raw.length == 1 ? type : ''));
      final isVideo = fileType == 'video' ||
          fileType.startsWith('video/') ||
          RegExp(r'\.(mp4|mov|m4v|webm)(\?|$)', caseSensitive: false).hasMatch(url);
      result.add(ChatAttachment(
        path: url.startsWith('http') ? url : ApiConst.imageUrl(url),
        isVideo: isVideo,
        // Video: `thumbnail_url` (480 px JPEG) va `duration` (soniya).
        thumbnail: _thumb(map['thumbnail_url'] ?? map['thumb_url']),
        duration: switch (jsonDoubleOrNull(map['duration'])) {
          final sec? when sec > 0 => Duration(milliseconds: (sec * 1000).round()),
          _ => null,
        },
      ));
    }
    // Rasm turidagi xabar, lekin fayl topilmadi — server shaklini ko'rish uchun.
    if (kDebugMode && result.isEmpty && (raw.isNotEmpty || type == 'image' || type == 'video')) {
      debugPrint('[chat-media] fayl o\'qilmadi, id=${json['id']}: $json');
    }
    return result;
  }

  static ChatThreadEntity _thread(Map<String, dynamic> json) {
    final order = jsonMap(json['order']);
    final orderId = jsonInt(json['order_id'] ?? order['id']);
    final peer = jsonMap(json['peer'] ?? json['provider']);
    final last = jsonMap(json['last_message']);
    final service = jsonMap(json['service'] ?? order['service']);
    final files = jsonList(last['files']).map(jsonMap).toList();
    final phone = jsonString(peer['phone']);
    return ChatThreadEntity(
      orderNumber: MyOrderApiMapper.numberOf(orderId),
      serviceTitle: jsonString(service['title'] ?? service['title_uz'] ?? json['title']),
      status: MyOrderApiMapper.statusOf(jsonString(json['status'] ?? order['status'], 'accepted')),
      masterName: jsonString(peer['full_name'] ?? peer['name']),
      masterId: jsonIntOrNull(peer['id']),
      masterAvatar: _thumb(peer['avatar'] ?? peer['avatar_url'] ?? peer['photo']),
      masterPhone: phone.contains('*') ? '' : phone,
      specialty: jsonString(peer['profession'] ?? jsonMap(json['category'])['title']),
      verified: jsonBool(peer['is_verified'], true),
      lastMessage: jsonString(last['text']),
      lastFromMe: jsonBool(last['is_mine']),
      lastMessageId: jsonIntOrNull(last['id']),
      lastRead: jsonBool(last['is_read']) || jsonStringOrNull(last['read_at']) != null,
      lastPhotos: files.where((f) => jsonString(f['type']) != 'video').length,
      lastVideos: files.where((f) => jsonString(f['type']) == 'video').length,
      lastAt: jsonDate(last['created_at'] ?? json['updated_at'])?.toLocal() ?? DateTime.now(),
      unread: jsonInt(json['unread_count']),
    );
  }

  dynamic _data(dynamic body) {
    final map = jsonMap(body);
    if (map['success'] == false) {
      throw ServerException(jsonStringOrNull(map['message']) ?? AppErrors.server);
    }
    return map['data'];
  }
}
