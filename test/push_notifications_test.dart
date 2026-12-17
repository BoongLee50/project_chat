import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/app/push_notifications.dart';
import 'package:project_chat/core/network/dio_client.dart';
import 'package:project_chat/core/network/packet.dart';
import 'package:project_chat/core/network/socket_client.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/features/auth/presentation/providers/session_provider.dart';

class _Messaging implements PushMessaging {
  _Messaging({this.launch});

  final Map<String, dynamic>? launch;
  final tokenChanges = StreamController<String>.broadcast();
  final taps = StreamController<Map<String, dynamic>>.broadcast();
  int forgotten = 0;

  @override
  Future<String?> requestToken() async => 'T1';
  @override
  Stream<String> get tokens => tokenChanges.stream;
  @override
  Stream<Map<String, dynamic>> get opened => taps.stream;
  @override
  Future<Map<String, dynamic>?> openedFromPush() async => launch;
  @override
  Future<void> forget() async => forgotten++;
}

class _Dio implements DioClient {
  final puts = <Object?>[];

  @override
  Future<dynamic> put(String path, {Object? body, bool noAuth = false}) async {
    puts.add((path, (body as Map)['token']));
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Socket implements SocketClient {
  final sent = <Object?>[];

  @override
  int? send(String op, Map<String, dynamic> data) {
    sent.add((op, data['active']));
    return 1;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Session extends SessionController {
  @override
  SessionState build() => const SessionState(status: SessionStatus.loading);

  void become(SessionStatus status) => state = SessionState(status: status);
}

/// 대화 요청 푸시 — 토큰 등록 · 앱이 떠 있는지 알리기 · 누르고 들어오기(기획서 261215 4-3).
void main() {
  late _Messaging messaging;
  late _Dio dio;
  late _Socket socket;
  late StreamController<Packet> packets;
  late ProviderContainer container;

  Future<void> start({Map<String, dynamic>? launch}) async {
    messaging = _Messaging(launch: launch);
    dio = _Dio();
    socket = _Socket();
    packets = StreamController<Packet>.broadcast();
    container = ProviderContainer(
      overrides: [
        pushMessagingProvider.overrideWithValue(messaging),
        dioClientProvider.overrideWithValue(dio),
        socketClientProvider.overrideWithValue(socket),
        socketPacketProvider.overrideWith((ref) => packets.stream),
        sessionProvider.overrideWith(_Session.new),
      ],
    );
    addTearDown(container.dispose);
    container.listen(pushNotificationsProvider, (_, _) {});
    await pumpEventQueue();
  }

  Future<void> become(SessionStatus status) async {
    (container.read(sessionProvider.notifier) as _Session).become(status);
    await pumpEventQueue();
  }

  testWidgets('로그인하면 토큰을 올리고, 바뀌면 다시, 로그아웃하면 버린다', (t) async {
    await t.runAsync(() async {
      await start();
      messaging.tokenChanges.add('T0');
      await pumpEventQueue();
      expect(dio.puts, isEmpty, reason: '로그인 전에는 올리지 않는다');
      await become(SessionStatus.authenticated);
      expect(dio.puts, [('/me/push-token', 'T1')]);
      messaging.tokenChanges.add('T2');
      await pumpEventQueue();
      expect(dio.puts.last, ('/me/push-token', 'T2'));
      await become(SessionStatus.unauthenticated);
      expect(messaging.forgotten, 1);
    });
  });

  testWidgets('앱을 내리고 올린 것을 서버에 알린다 — 내려간 채 소켓이 다시 붙으면 또', (t) async {
    await t.runAsync(() async {
      await start();
      final binding = WidgetsBinding.instance;
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        binding.handleAppLifecycleStateChanged(s);
      }
      expect(socket.sent, [(Op.appState, false)]);
      packets.add(const Packet(op: Op.authOk));
      await pumpEventQueue();
      expect(socket.sent, [(Op.appState, false), (Op.appState, false)]);
      for (final s in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        binding.handleAppLifecycleStateChanged(s);
      }
      expect(socket.sent.last, (Op.appState, true));
      packets.add(const Packet(op: Op.authOk));
      await pumpEventQueue();
      expect(socket.sent.length, 3, reason: '떠 있을 땐 기본값이라 안 보낸다');
    });
  });

  testWidgets('푸시로 켜지거나 돌아오면 신청 id를 넘긴다', (t) async {
    await t.runAsync(() async {
      await start(launch: {'type': 'CHAT_REQUEST', 'requestId': 'r1'});
      expect(container.read(pushedChatRequestProvider), 'r1');
      messaging.taps.add({'type': 'CHAT_REQUEST', 'requestId': 'r2'});
      await pumpEventQueue();
      expect(container.read(pushedChatRequestProvider), 'r2');
      messaging.taps.add({'type': '모르는 것', 'requestId': 'r3'});
      await pumpEventQueue();
      expect(container.read(pushedChatRequestProvider), 'r2');
    });
  });
}
