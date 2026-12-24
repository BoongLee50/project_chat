import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/core/network/packet.dart';
import 'package:project_chat/core/network/socket_client.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/features/chat/data/datasources/chat_api.dart';
import 'package:project_chat/features/chat/data/models/chat_models.dart';
import 'package:project_chat/features/chat/presentation/providers/chat_provider.dart';
import 'package:project_chat/features/chat/presentation/widgets/photo_message.dart';

class _Socket extends Fake implements SocketClient {
  final sent = <Map<String, dynamic>>[];
  final _controller = StreamController<Packet>.broadcast();

  /// 다음 전송에 서버가 돌려줄 것.
  Packet Function(int seq)? reply;

  @override
  Stream<Packet> get packets => _controller.stream;

  @override
  int? send(String op, Map<String, dynamic> data) {
    if (op != Op.chatSend) return 0;
    sent.add(data);
    final seq = sent.length;
    Timer.run(() => _controller.add(reply!(seq)));
    return seq;
  }
}

class _Api extends Fake implements ChatApi {
  @override
  Future<List<ChatMessage>> messages(String roomId, {String? cursor}) async =>
      const [];

  @override
  Future<String> uploadImage({
    required String roomId,
    required List<int> bytes,
  }) async => 'chat-images/me/a.jpg';
}

/// 대화방 사진 메시지(수정사항 2026-12-24).
void main() {
  late _Socket socket;
  late ProviderContainer container;
  final provider = chatMessagesProvider('r1');

  setUp(() async {
    socket = _Socket();
    container = ProviderContainer(
      overrides: [
        socketClientProvider.overrideWithValue(socket),
        socketPacketProvider.overrideWith((_) => socket.packets),
        chatApiProvider.overrideWithValue(_Api()),
      ],
    );
    addTearDown(container.dispose);
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
  });

  Future<Object?> sendPhoto() => container
      .read(provider.notifier)
      .sendImage(bytes: [1], width: 1200, height: 1600, myUserId: 'me');

  test('올린 key와 크기를 소켓으로 보내고, 답을 받으면 내 사진으로 붙는다', () async {
    socket.reply = (seq) => Packet(
      op: Op.chatSentAck,
      seq: seq,
      data: const {
        'messageId': 'm1',
        'roomId': 'r1',
        'type': 'IMAGE',
        'imageUrl': '/files?key=a',
        'imageWidth': 1200,
        'imageHeight': 1600,
        'createdAt': '2026-12-24T20:00:00',
      },
    );
    expect(await sendPhoto(), isNull);
    expect(socket.sent.single, {
      'roomId': 'r1',
      'type': 'IMAGE',
      'imageKey': 'chat-images/me/a.jpg',
      'imageWidth': 1200,
      'imageHeight': 1600,
    });
    final message = container.read(provider).requireValue.single;
    expect(message.isImage, isTrue);
    expect(message.senderId, 'me');
    expect(message.imageUrl, '/files?key=a');
  });

  test('서버가 거절하면 기다리지 않고 그 이유를 돌려준다', () async {
    socket.reply = (seq) => Packet(
      op: Op.error,
      seq: seq,
      data: const {'code': 'CHAT_ROOM_CLOSED', 'message': 'x'},
    );
    expect(
      await sendPhoto(),
      isA<Object>().having((e) => (e as dynamic).code, 'code', 'CHAT_ROOM_CLOSED'),
    );
    expect(container.read(provider).requireValue, isEmpty);
  });

  test('사진 자리 — 비율을 지키고, 길쭉하면 잘리고, 모르면 정사각', () {
    expect(ChatPhoto.sizeOf(1600, 1200), const Size(600, 450));
    expect(ChatPhoto.sizeOf(1200, 1600), const Size(585, 780));
    expect(ChatPhoto.sizeOf(3000, 300), const Size(600, 240));
    expect(ChatPhoto.sizeOf(null, null), const Size(600, 600));
  });
}
