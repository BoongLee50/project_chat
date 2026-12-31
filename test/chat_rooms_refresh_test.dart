import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/core/network/packet.dart';
import 'package:project_chat/core/network/socket_client.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/core/util/paged_list.dart';
import 'package:project_chat/features/chat/data/datasources/chat_api.dart';
import 'package:project_chat/features/chat/data/models/chat_models.dart';
import 'package:project_chat/features/chat/presentation/providers/chat_provider.dart';

class _Socket extends Fake implements SocketClient {
  final ops = <String>[];
  final controller = StreamController<Packet>.broadcast();

  @override
  Stream<Packet> get packets => controller.stream;

  @override
  int? send(String op, Map<String, dynamic> data) {
    ops.add(op);
    if (op == Op.chatSend) {
      Timer.run(
        () => controller.add(
          Packet(
            op: Op.chatSentAck,
            seq: 7,
            data: const {
              'messageId': 'm9',
              'roomId': 'r1',
              'type': 'TEXT',
              'createdAt': '2026-12-24T21:00:00',
            },
          ),
        ),
      );
    }
    return 7;
  }
}

class _Api extends Fake implements ChatApi {
  String at = '2026-12-24T20:00:00';
  int unread = 1;

  @override
  Future<PagedList<ChatRoomSummary>> rooms({
    required int offset,
    required int limit,
  }) async => PagedList(
    items: [
      ChatRoomSummary.fromJson({
        'roomId': 'r1',
        'type': 'MATCH',
        'partnerId': 'p1',
        'partnerNickname': '하윤',
        'unreadText': unread > 0 ? '안녕' : null,
        'lastMessageAt': at,
        'unreadCount': unread,
      }),
    ],
    total: 1,
    newIds: [if (unread > 0) 'r1'],
  );

  @override
  Future<List<ChatMessage>> messages(String roomId, {String? cursor}) async =>
      const [];
}

/// 채팅방에서 보내거나 읽으면 [대화 목록]도 바로 맞는다(전체 확인에서 찾음, 2026-12-24).
void main() {
  late _Socket socket;
  late _Api api;
  late ProviderContainer container;

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));
  PagedList<ChatRoomSummary> page() => container.read(chatRoomsProvider).value!;
  ChatRoomSummary room() => page().items.single;

  void incoming(String id) => socket.controller.add(
    Packet(
      op: Op.chatRecv,
      data: {
        'messageId': id,
        'roomId': 'r1',
        'senderId': 'p1',
        'type': 'TEXT',
        'body': '안녕',
        'createdAt': '2026-12-24T21:01:00',
      },
    ),
  );

  setUp(() async {
    socket = _Socket();
    api = _Api();
    container = ProviderContainer(
      overrides: [
        socketClientProvider.overrideWithValue(socket),
        socketPacketProvider.overrideWith((_) => socket.packets),
        chatApiProvider.overrideWithValue(api),
      ],
    );
    addTearDown(container.dispose);
    container.listen(chatRoomsProvider, (_, _) {});
    await container.read(chatRoomsProvider.future);
  });

  test('방에 들어가면 목록의 N이 꺼진다 — 읽는 동안 새 메시지가 와도', () async {
    expect(room().unreadCount, 1);
    expect(page().newIds, ['r1']);
    container.listen(chatMessagesProvider('r1'), (_, _) {});
    await settle();
    expect(room().unreadCount, 0);
    expect(room().unreadText, isNull); // 읽은 글은 카드에서도 사라진다
    expect(page().newIds, isEmpty); // 탭 숫자도

    // 서버가 읽음을 적기 전에 목록이 먼저 읽혀 1이 와도, 보고 있는 방이라 켜지 않는다.
    incoming('m1');
    await settle();
    expect(room().unreadCount, 0);
  });

  test('방에서 나오면 순서를 다시 받는다 — 읽은 방은 위에서 내려가야 한다', () async {
    final view = container.listen(chatMessagesProvider('r1'), (_, _) {});
    await settle();
    api
      ..unread = 0
      ..at = '2026-12-24T22:00:00';
    view.close();
    await settle();
    expect(room().unreadCount, 0);
    expect(room().lastMessageAt!.toString(), contains('22:00'));
  });

  test('내가 보내면 목록의 시간이 바뀐다', () async {
    container.listen(chatMessagesProvider('r1'), (_, _) {});
    await settle();
    api.at = '2026-12-24T21:00:00';
    await container.read(chatMessagesProvider('r1').notifier).send('방금 보낸 글', 'me');
    await settle();
    expect(room().lastMessageAt!.toString(), contains('21:00'));
  });

  test('방에서 나온 뒤 온 메시지는 읽음으로 치지 않는다 — N이 켜지고, 다시 들어가면 꺼진다', () async {
    final view = container.listen(chatMessagesProvider('r1'), (_, _) {});
    await settle();
    view.close();
    await settle();
    socket.ops.clear();

    incoming('m2');
    await settle();
    expect(socket.ops, isNot(contains(Op.chatRead)));
    expect(room().unreadCount, 1);

    container.listen(chatMessagesProvider('r1'), (_, _) {});
    await settle();
    expect(socket.ops, contains(Op.roomSubscribe));
    expect(room().unreadCount, 0);
  });

  test('보내는 중에 방에서 나와도 끝까지 보낸다', () async {
    final view = container.listen(chatMessagesProvider('r1'), (_, _) {});
    await settle();
    final sending = container
        .read(chatMessagesProvider('r1').notifier)
        .send('나가면서', 'me');
    view.close();
    expect(await sending, isNull);
    await settle();
    socket.ops.clear();
    incoming('m3');
    await settle();
    expect(socket.ops, isNot(contains(Op.chatRead)));
  });
}
