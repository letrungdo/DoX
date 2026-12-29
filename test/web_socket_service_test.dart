import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:do_x/services/web_socket/web_socket_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web_socket_channel/io.dart';

void main() {
  late HttpServer server;
  late StreamController<WebSocket> connections;
  late List<WebSocket> open;
  late WebSocketService service;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    connections = StreamController.broadcast();
    open = [];
    server.transform(WebSocketTransformer()).listen((socket) {
      open.add(socket);
      socket.listen((_) {}, onDone: () => open.remove(socket));
      connections.add(socket);
    });
    service = WebSocketService(
      open: () => IOWebSocketChannel.connect('ws://127.0.0.1:${server.port}'),
    );
  });

  tearDown(() => server.close(force: true));

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 100));

  test('a page leaving does not close the feed another still shows', () async {
    final connected = connections.stream.first;
    service.acquire('news');
    final socket = await connected;
    await settle();

    // A market opened over the list, which then finds out it is covered.
    service.acquire('detail');
    service.release('news');
    await settle();
    expect(open, hasLength(1));

    final rate = service.rateStream.first;
    socket.add(
      jsonEncode({
        'event': 'on_model_overviewCrypto',
        'payload': {
          'area': 'x',
          'code': 'XAUUSD',
          'dayChange': 1,
          'dayChangePercent': 1,
          'highPrice': 1,
          'highWeek52Price': 1,
          'index': 1,
          'lowPrice': 1,
          'lowWeek52Price': 1,
          'marketStatus': 'x',
          'name': 'x',
          'nameEn': 'x',
          'openPrice': 1,
          'price': 1,
          'referPrice': 1,
          'time': '2026-12-29T10:00:00Z',
          'year1ChangePercent': 1,
        },
      }),
    );
    await rate.timeout(const Duration(seconds: 2));

    service.release('detail');
    await settle();
    expect(open, isEmpty);
  });

  test('coming back in either order leaves the feed open', () async {
    service.acquire('detail');
    await settle();
    service.acquire('news');
    service.release('detail');
    await settle();
    expect(open, hasLength(1));
    service.release('news');
  });

  test('overlapping connects end up with one connection', () async {
    service.acquire('news');
    service.connect();
    service.connect();
    await settle();
    expect(open, hasLength(1));
    service.release('news');
  });
}
