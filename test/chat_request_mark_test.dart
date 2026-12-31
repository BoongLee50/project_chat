import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/app/chat_request_mark.dart';
import 'package:project_chat/app/main_shell.dart';
import 'package:project_chat/core/network/packet.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/core/util/paged_list.dart';
import 'package:project_chat/features/chat/data/models/chat_models.dart';
import 'package:project_chat/features/chat/presentation/providers/chat_provider.dart';

class _Store extends SeenRequestStore {
  _Store(this.saved);
  Set<String> saved;
  @override
  Future<Set<String>> read() async => saved;
  @override
  Future<void> write(Set<String> ids) async => saved = ids;
}

class _Requests extends ReceivedRequestsController {
  _Requests(this.server);
  final List<ChatRequest> Function() server;

  @override
  Future<PagedList<ChatRequest>> build() async => PagedList(
    items: const [], // 목록에 아직 안 읽어 온 신청이어도 N은 켜진다
    total: server().length,
    newIds: [
      for (final r in server())
        if (!r.viewed) r.id,
    ],
  );
}

ChatRequest _req(String id, {bool viewed = false}) => ChatRequest(
      id: id,
      fromUserId: 'a',
      toUserId: 'me',
      message: '',
      status: 'PENDING',
      partnerNickname: 'a',
      viewed: viewed,
    );

/// 주메뉴 [대화방] N마크 — 신청이 오면 켜지고 대화방에 들어가면 꺼진다(기획서 261215 4-3).
void main() {
  late List<ChatRequest> server;

  Future<ProviderContainer> start(_Store store) async {
    final c = ProviderContainer(overrides: [
      seenRequestStoreProvider.overrideWithValue(store),
      receivedRequestsProvider.overrideWith(() => _Requests(() => server)),
      socketPacketProvider.overrideWith((ref) => const Stream<Packet>.empty()),
    ]);
    addTearDown(c.dispose);
    c.listen(chatRequestMarkProvider, (_, _) {});
    await pumpEventQueue();
    return c;
  }

  Future<void> arrive(ProviderContainer c, String id) async {
    server = [...server, _req(id)];
    c.invalidate(receivedRequestsProvider);
    await pumpEventQueue();
  }

  test('신청이 오면 켜지고, 대화방에 들어가면 꺼지고, 나와도 꺼진 채다', () async {
    server = [];
    final store = _Store({});
    final c = await start(store);
    expect(c.read(chatRequestMarkProvider), isFalse);
    await arrive(c, 'r1');
    expect(c.read(chatRequestMarkProvider), isTrue);
    c.read(selectedTabProvider.notifier).state = MainTab.chat;
    await pumpEventQueue();
    expect(c.read(chatRequestMarkProvider), isFalse);
    c.read(selectedTabProvider.notifier).state = MainTab.post;
    await pumpEventQueue();
    expect(c.read(chatRequestMarkProvider), isFalse);
    expect(store.saved, {'r1'});
    await arrive(c, 'r2');
    expect(c.read(chatRequestMarkProvider), isTrue);
  });

  test('껐다 켜도 본 신청은 안 켜지고, 꺼져 있을 때 온 것은 켜진다', () async {
    server = [_req('r1')];
    expect((await start(_Store({'r1'}))).read(chatRequestMarkProvider), isFalse);
    server = [_req('r1'), _req('r2')];
    expect((await start(_Store({'r1'}))).read(chatRequestMarkProvider), isTrue);
  });

  test('이미 열어 본 신청으로는 켜지지 않는다', () async {
    server = [_req('r1', viewed: true)];
    expect((await start(_Store({}))).read(chatRequestMarkProvider), isFalse);
  });

  test('대화방을 보고 있을 때 온 신청은 본 것으로 친다', () async {
    server = [];
    final c = await start(_Store({}));
    c.read(selectedTabProvider.notifier).state = MainTab.chat;
    await arrive(c, 'r1');
    c.read(selectedTabProvider.notifier).state = MainTab.garden;
    await pumpEventQueue();
    expect(c.read(chatRequestMarkProvider), isFalse);
  });
}
