import 'dart:async';
import 'dart:convert';

import 'package:dart_pusher_channels/dart_pusher_channels.dart';

import '../../src.dart';

/// Kanal hodisasi: nomi va ma'lumoti.
typedef RealtimeEvent = ({String event, Map<String, dynamic> data});

/// Real vaqt ulanishi (Pusher) — sozlamalar `GET /public/app-config` →
/// `realtime {key, cluster, auth_endpoint}`.
///
/// Bitta umumiy ulanish: birinchi tinglovchi ulaydi, oxirgisi uzadi.
/// Private kanallar `auth_endpoint` (`POST /broadcasting/auth`) orqali
/// Bearer token bilan avtorizatsiya qilinadi.
///
/// Bir kanalni bir nechta joy tinglashi mumkin (masalan "Xabarlar"
/// ro'yxati va ochiq suhbat — ikkalasi `private-order.{id}`). Pusher'da
/// bitta ulanishda kanal bitta: kimdir `unsubscribe` qilsa, boshqalari ham
/// hodisa olmay qoladi. Shuning uchun kanal tinglovchilar orasida
/// bo'lishiladi va oxirgi tinglovchi ketgandagina yopiladi.
@lazySingleton
class RealtimeClient {
  final Dio _dio;
  final AuthTokenStore _tokens;

  RealtimeClient(this._dio, this._tokens);

  PusherChannelsClient? _client;
  int _listeners = 0;

  /// Ketma-ket ulanish xatolari — qayta urinish oralig'i shunga qarab o'sadi.
  int _failures = 0;
  StreamSubscription<void>? _connectedSub;

  /// Ochiq kanallar (nomi bo'yicha).
  final Map<String, _SharedChannel> _channels = {};

  /// `channelName` (masalan `private-order.45`) dagi `eventNames` hodisalari.
  /// Sozlama yoki token bo'lmasa — oqim darhol yopiladi.
  Stream<RealtimeEvent> privateEvents(String channelName, List<String> eventNames) {
    _SharedChannel? shared;
    StreamSubscription<RealtimeEvent>? sub;
    var acquired = false;
    var cancelled = false;

    late final StreamController<RealtimeEvent> controller;
    controller = StreamController<RealtimeEvent>(
      onListen: () async {
        final client = await _acquire();
        if (client == null) {
          await controller.close();
          return;
        }
        if (cancelled) {
          _release();
          return;
        }
        acquired = true;
        final token = await _tokens.read();
        if (cancelled) return; // onCancel allaqachon bo'shatgan
        if (token == null || token.isEmpty) {
          acquired = false;
          _release();
          await controller.close();
          return;
        }
        final channel = _channel(client, channelName, token);
        channel.refs++;
        shared = channel;
        for (final name in eventNames) {
          channel.bind(name);
        }
        sub = channel.events.stream
            .where((e) => eventNames.contains(e.event))
            .listen((e) {
          if (!controller.isClosed) controller.add(e);
        });
      },
      onCancel: () async {
        cancelled = true;
        await sub?.cancel();
        final channel = shared;
        shared = null;
        if (channel != null && --channel.refs <= 0) {
          await _drop(channelName, channel);
        }
        if (acquired) _release();
      },
    );
    return controller.stream;
  }

  /// Kanal — bor bo'lsa o'sha, bo'lmasa yangisi (obuna bilan).
  _SharedChannel _channel(PusherChannelsClient client, String name, String token) {
    final existing = _channels[name];
    if (existing != null && identical(existing.client, client)) return existing;
    // Har yangi kanalga yangi nusxa: avval `unsubscribe` qilingan (keshdagi)
    // kanal `subscribeIfNotUnsubscribed` da qayta obuna bo'lmaydi.
    final channel = client.privateChannel(
      name,
      forceCreateNewInstance: true,
      authorizationDelegate:
          EndpointAuthorizableChannelTokenAuthorizationDelegate.forPrivateChannel(
        authorizationEndpoint: Uri.parse(AppConfig.realtimeAuthEndpoint!),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      ),
    );
    final shared = _SharedChannel(client, channel);
    // Qayta ulanganda ham obuna tiklanadi.
    shared.connectionSub = client.onConnectionEstablished.listen((_) {
      channel.subscribeIfNotUnsubscribed();
    });
    channel.subscribeIfNotUnsubscribed();
    _channels[name] = shared;
    return shared;
  }

  Future<void> _drop(String name, _SharedChannel channel) async {
    if (identical(_channels[name], channel)) _channels.remove(name);
    await channel.close();
  }

  Future<PusherChannelsClient?> _acquire() async {
    if (!AppConfig.hasRealtime) {
      try {
        await AppConfig.load(_dio);
      } catch (_) {}
      if (!AppConfig.hasRealtime) return null;
    }
    _listeners++;
    final existing = _client;
    if (existing != null) return existing;

    final options = PusherChannelsOptions.fromCluster(
      scheme: AppConfig.realtimeForceTls ? 'wss' : 'ws',
      cluster: AppConfig.realtimeCluster!,
      key: AppConfig.realtimeKey!,
      host: 'pusher.com',
      shouldSupplyMetadataQueries: true,
      metadata: PusherChannelsOptionsMetadata.byDefault(),
      port: AppConfig.realtimeForceTls ? 443 : 80,
    );
    late final PusherChannelsClient client;
    client = PusherChannelsClient.websocket(
      options: options,
      connectionErrorHandler: (exception, trace, refresh) {
        // Internet yo'qolsa — qayta urinadi: 3, 6, 12, 24 s ... ko'pi bilan
        // 60 s. Doimiy 3 soniyalik urinish (ulanib bo'lmayotgan paytda)
        // radio va protsessorni tinimsiz ishlatib, telefonni qizdirardi.
        final delay = 3 << (_failures < 5 ? _failures : 5);
        final seconds = delay > 60 ? 60 : delay;
        _failures++;
        Future<void>.delayed(Duration(seconds: seconds), () {
          if (identical(_client, client)) refresh();
        });
      },
    );
    _client = client;
    // Ulandi — keyingi uzilishda yana 3 soniyadan boshlanadi.
    _connectedSub = client.onConnectionEstablished.listen((_) => _failures = 0);
    unawaited(client.connect());
    return client;
  }

  void _release() {
    _listeners--;
    if (_listeners > 0) return;
    _listeners = 0;
    for (final channel in _channels.values) {
      unawaited(channel.close());
    }
    _channels.clear();
    unawaited(_connectedSub?.cancel());
    _connectedSub = null;
    _failures = 0;
    _client?.dispose();
    _client = null;
  }

  static Map<String, dynamic>? _decode(dynamic data) {
    try {
      final value = data is String ? jsonDecode(data) : data;
      return value is Map ? Map<String, dynamic>.from(value) : null;
    } catch (_) {
      return null;
    }
  }
}

/// Tinglovchilar bo'lishadigan bitta kanal.
class _SharedChannel {
  final PusherChannelsClient client;
  final PrivateChannel channel;

  /// Kanaldagi barcha bog'langan hodisalar.
  final StreamController<RealtimeEvent> events = StreamController.broadcast();
  final Map<String, StreamSubscription<ChannelReadEvent>> _binds = {};
  StreamSubscription<void>? connectionSub;

  /// Nechta tinglovchi.
  int refs = 0;
  bool _closed = false;

  _SharedChannel(this.client, this.channel);

  /// `name` hodisasini [events] ga ulaydi (bir marta).
  void bind(String name) {
    if (_closed || _binds.containsKey(name)) return;
    _binds[name] = channel.bind(name).listen((event) {
      final data = RealtimeClient._decode(event.data);
      if (data != null && !events.isClosed) events.add((event: name, data: data));
    });
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    for (final sub in _binds.values) {
      await sub.cancel();
    }
    _binds.clear();
    await connectionSub?.cancel();
    channel.unsubscribe();
    await events.close();
  }
}
