import 'dart:async';
import 'dart:convert';

import 'package:do_x/constants/env.dart';
import 'package:do_x/model/rate_push_model.dart';
import 'package:do_x/utils/logger.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_sficon/flutter_sficon.dart';
import 'package:toastification/toastification.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// The one market feed, shared by every page that shows live prices.
///
/// Pages overlap — a market opens over the news list before the list knows it
/// is covered — so none of them may close the socket outright. Each one
/// [acquire]s it while on screen and [release]s it afterwards, and it stays
/// open for as long as anybody still holds it.
class WebSocketService {
  WebSocketService({@visibleForTesting WebSocketChannel Function()? open})
    : _open = open ?? _openMarketFeed;

  static const _maxRetries = 3;

  static WebSocketChannel _openMarketFeed() => IOWebSocketChannel.connect(
    Uri.parse(Envs.marketWsUrl),
    connectTimeout: const Duration(seconds: 10),
  );

  final WebSocketChannel Function() _open;

  /// Everyone holding the feed, with the context an error may be shown in.
  final Map<Object, BuildContext?> _owners = {};

  WebSocketChannel? _channel;

  final StreamController<RatePushModel> _rateController =
      StreamController.broadcast();
  Stream<RatePushModel> get rateStream => _rateController.stream;

  StreamSubscription<dynamic>? _streamSubscription;

  /// Connected, connecting, or waiting to retry.
  bool _isActive = false;

  /// Bumped by every connect and disconnect. A connection that finds it moved
  /// on is no longer the current one and drops itself.
  int _generation = 0;
  int _retryCount = 0;
  Timer? _retryTimer;

  void acquire(Object owner, [BuildContext? context]) {
    _owners[owner] = context;
    if (!_isActive) connect();
  }

  void release(Object owner) {
    _owners.remove(owner);
    if (_owners.isEmpty) _disconnect();
  }

  /// Drops whatever connection there is and opens a new one.
  void connect() {
    _retryCount = 0;
    _connect();
  }

  Future<void> _connect() async {
    final generation = ++_generation;
    _close();
    _isActive = true;
    try {
      final channel = _channel = _open();
      await channel.ready;
      if (generation != _generation) {
        unawaited(channel.sink.close());
        return;
      }
      _retryCount = 0;
      _streamSubscription = channel.stream.listen(
        onReceiveData,
        onError: (Object error) => _handleDisconnected(generation),
        onDone: () => _handleDisconnected(generation),
      );
      sendMessage({
        "type": "sub",
        "payload": {"event": "on_model_overviewCrypto"},
      });
      sendMessage({
        "type": "sub",
        "payload": {"event": "on_model_overviewCommodity"},
      });
    } catch (e) {
      debugPrint('Web Socket: connect exception $e');
      _handleDisconnected(generation);
    }
  }

  /// Silently retries up to [_maxRetries] times before surfacing the error.
  void _handleDisconnected(int generation) {
    if (generation != _generation) return;
    // An error is followed by a done; only the first of them counts.
    _generation++;
    _close();
    if (_retryCount < _maxRetries) {
      _retryCount++;
      debugPrint(
        '[PUSH] reconnecting silently, attempt $_retryCount/$_maxRetries',
      );
      _retryTimer = Timer(Duration(seconds: 2 * _retryCount), _connect);
      return;
    }
    _isActive = false;
    for (final context in _owners.values) {
      if (context != null && context.mounted) {
        onPushDisconnected(context);
        return;
      }
    }
  }

  void sendMessage(Map<String, dynamic> message) {
    _channel?.sink.add(jsonEncode(message));
  }

  void _disconnect() {
    _generation++;
    _isActive = false;
    _close();
  }

  void _close() {
    _retryTimer?.cancel();
    _retryTimer = null;
    unawaited(_streamSubscription?.cancel());
    _streamSubscription = null;
    unawaited(_channel?.sink.close());
    _channel = null;
  }

  void onPushDisconnected(BuildContext context) {
    toastification.show(
      context: context,
      closeButton: ToastCloseButton(showType: CloseButtonShowType.none),
      type: ToastificationType.error,
      alignment: Alignment.topCenter,
      backgroundColor: Colors.white.withAlpha(230),
      icon: SFIcon(SFIcons.sf_xmark_icloud_fill),
      title: Text('Push Disconnected. Please tap to retry!'),
      callbacks: ToastificationCallbacks(
        onTap: (toastItem) {
          toastification.dismiss(toastItem);
          connect();
        },
      ),
    );
  }

  void onReceiveData(dynamic message) {
    final rawData = jsonDecode(message) as Map<String, dynamic>;
    switch (rawData["event"]) {
      case "ping":
        sendMessage({"event": "pong2"});
        break;
      case "pong":
        sendMessage({"event": "ping"});
        break;
      case "on_model_overviewCommodity":
      case "on_model_overviewCrypto":
        try {
          final payload = RatePushModel.fromJson(rawData["payload"]);
          _rateController.add(payload);
        } catch (e) {
          logger.e(e.toString(), error: e);
        }
        break;
    }
    // debugPrint("onReceiveData $message");
  }
}

final webSocketService = WebSocketService();
