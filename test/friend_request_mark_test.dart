import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/app/chat_request_mark.dart';
import 'package:project_chat/app/friend_request_mark.dart';
import 'package:project_chat/app/main_shell.dart';
import 'package:project_chat/features/chat/presentation/widgets/request_popup.dart';
import 'package:project_chat/features/chat/presentation/widgets/talk_art.dart';
import 'package:project_chat/features/friend/data/models/friend_models.dart';
import 'package:project_chat/features/friend/presentation/providers/friend_provider.dart';

class _Store extends SeenRequestStore {
  _Store(this.saved);
  Set<String> saved;
  @override
  Future<Set<String>> read() async => saved;
  @override
  Future<void> write(Set<String> ids) async => saved = ids;
}

FriendRequest _req(String id, {bool viewed = false}) => FriendRequest(
  id: id,
  requesterId: 'a',
  addresseeId: 'me',
  status: 'PENDING',
  partnerNickname: 'a',
  viewed: viewed,
);

/// 주메뉴 [친구] N마크 · 같은 나라 `[원문보기]` 미노출(수정사항 2026-12-24).
void main() {
  late List<FriendRequest> server;

  Future<ProviderContainer> start(_Store store) async {
    final c = ProviderContainer(
      overrides: [
        seenFriendRequestStoreProvider.overrideWithValue(store),
        friendRequestsProvider.overrideWith((ref) async => server),
      ],
    );
    addTearDown(c.dispose);
    c.listen(friendRequestMarkProvider, (_, _) {});
    await pumpEventQueue();
    return c;
  }

  Future<void> go(ProviderContainer c, int tab) async {
    c.read(selectedTabProvider.notifier).state = tab;
    await pumpEventQueue();
  }

  Future<void> arrive(ProviderContainer c, String id) async {
    server = [...server, _req(id)];
    c.invalidate(friendRequestsProvider);
    await pumpEventQueue();
  }

  test('신청이 오면 켜지고, 친구 화면에 들어가면 꺼지고, 나와도 꺼진 채다', () async {
    server = [];
    final store = _Store({});
    final c = await start(store);
    expect(c.read(friendRequestMarkProvider), isFalse);
    await arrive(c, 'f1');
    expect(c.read(friendRequestMarkProvider), isTrue);
    await go(c, MainTab.chat); // 다른 탭으로는 안 꺼진다
    expect(c.read(friendRequestMarkProvider), isTrue);
    await go(c, MainTab.friend);
    expect(c.read(friendRequestMarkProvider), isFalse);
    await go(c, MainTab.post);
    expect(c.read(friendRequestMarkProvider), isFalse);
    expect(store.saved, {'f1'});
    await arrive(c, 'f2');
    expect(c.read(friendRequestMarkProvider), isTrue);
  });

  test('껐다 켜도 본 신청은 안 켜지고, 이미 열어 본 신청도 안 켜진다', () async {
    server = [_req('f1'), _req('f2', viewed: true)];
    expect(
      (await start(_Store({'f1'}))).read(friendRequestMarkProvider),
      isFalse,
    );
    server = [_req('f1'), _req('f3')];
    expect(
      (await start(_Store({'f1'}))).read(friendRequestMarkProvider),
      isTrue,
    );
  });

  test('친구 화면을 보고 있을 때 온 신청은 본 것으로 친다', () async {
    server = [];
    final c = await start(_Store({}));
    await go(c, MainTab.friend);
    await arrive(c, 'f1');
    await go(c, MainTab.garden);
    expect(c.read(friendRequestMarkProvider), isFalse);
  });

  testWidgets('[원문보기]는 나라가 다를 때만 보인다', (tester) async {
    Finder original() => find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == TalkArt.viewOriginal,
    );
    Future<void> pump(bool can) => tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ko'),
        home: Scaffold(
          body: PopupPanel(
            leading: const PanelItem(
              asset: TalkArt.message,
              size: TalkArt.messageSize,
              left: TalkArt.messageLeft,
            ),
            trailing: const PanelItem(
              asset: TalkArt.profile,
              size: TalkArt.profileSize,
              left: TalkArt.profileLeft,
            ),
            original: '안녕',
            translated: 'こんにちは',
            canViewOriginal: can,
            showOriginal: false,
            onToggleOriginal: () {},
          ),
        ),
      ),
    );
    await pump(true);
    expect(original(), findsOneWidget);
    await pump(false);
    expect(original(), findsNothing);
  });
}
