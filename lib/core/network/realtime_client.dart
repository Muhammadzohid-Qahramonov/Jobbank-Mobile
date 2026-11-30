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
@lazySingleton
class RealtimeClient {
  final Dio _dio;
  final AuthTokenStore _tokens;

  RealtimeClient(this._dio, this._tokens);

  PusherChannelsClient? _client;
  int _listeners = 0;

  /// `channelName` (masalan `private-order.45`) dagi `eventNames` hodisalari.
  /// Sozlama yoki token bo'lmasa — oqim darhol yopiladi.
  Stream<RealtimeEvent> privateEvents(String channelName, List<String> eventNames) {
    StreamSubscription<void>? connectionSub;
    final eventSubs = <StreamSubscription<ChannelReadEvent>>[];
    PrivateChannel? channel;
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
        // Har obunaga yangi nusxa: avval `unsubscribe` qilingan (keshdagi)
        // kanal `subscribeIfNotUnsubscribed` da qayta obuna bo'lmaydi.
        final ch = client.privateChannel(
          channelName,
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
        channel = ch;
        for (final name in eventNames) {
          eventSubs.add(ch.bind(name).listen((event) {
            final data = _decode(event.data);
            if (data != null && !controller.isClosed) {
              controller.add((event: name, data: data));
            }
          }));
        }
        // Qayta ulanganda ham obuna tiklanadi.
        connectionSub = client.onConnectionEstablished.listen((_) {
          ch.subscribeIfNotUnsubscribed();
        });
        ch.subscribeIfNotUnsubscribed();
      },
      onCancel: () async {
        cancelled = true;
        for (final sub in eventSubs) {
          await sub.cancel();
        }
        await connectionSub?.cancel();
        channel?.unsubscribe();
        if (acquired) _release();
      },
    );
    return controller.stream;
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
        // Internet yo'qolsa — 3 soniyadan keyin qayta urinadi.
        Future<void>.delayed(const Duration(seconds: 3), () {
          if (identical(_client, client)) refresh();
        });
      },
    );
    _client = client;
    unawaited(client.connect());
    return client;
  }

  void _release() {
    _listeners--;
    if (_listeners > 0) return;
    _listeners = 0;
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
