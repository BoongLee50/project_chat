import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/app/theme/app_theme.dart';
import 'package:project_chat/core/error/api_exception.dart';
import 'package:project_chat/core/network/packet.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/core/util/korean_wrap.dart';
import 'package:project_chat/core/util/paged_list.dart';
import 'package:project_chat/features/auth/presentation/providers/session_provider.dart';
import 'package:project_chat/features/chat/data/datasources/chat_api.dart';
import 'package:project_chat/features/chat/data/models/chat_models.dart';
import 'package:project_chat/features/chat/presentation/widgets/talk_art.dart';
import 'package:project_chat/features/chat/presentation/widgets/talk_cell.dart';
import 'package:project_chat/features/friend/data/datasources/friend_api.dart';
import 'package:project_chat/features/friend/data/models/friend_models.dart';
import 'package:project_chat/features/friend/presentation/screens/friend_post_screen.dart';
import 'package:project_chat/features/friend/presentation/screens/friend_request_screen.dart';
import 'package:project_chat/features/friend/presentation/screens/friends_screen.dart';
import 'package:project_chat/features/friend/presentation/widgets/friend_art.dart';
import 'package:project_chat/features/friend/presentation/widgets/friend_circle.dart';
import 'package:project_chat/features/friend/presentation/widgets/friend_request_flow.dart';
import 'package:project_chat/features/garden/data/datasources/garden_api.dart';
import 'package:project_chat/features/postinfo/data/models/post_info.dart';
import 'package:project_chat/features/postinfo/presentation/providers/post_info_provider.dart';
import 'package:project_chat/features/profile/data/models/me_profile.dart';
import 'package:project_chat/l10n/app_localizations.dart';
import 'package:project_chat/shared/widgets/design_canvas.dart';
import 'package:project_chat/shared/widgets/person_face.dart';

/// 서버 흉내 — 목록을 들고 20개씩 끊어 준다.
class _Api extends Fake implements FriendApi {
  List<Friend> people = [];
  List<FriendRequest> asks = [];
  final calls = <String>[];
  ApiException? error;

  FriendPage<T> _cut<T>(
    List<T> all,
    int offset,
    int limit,
    List<String> newIds,
  ) => FriendPage(
    items: all.skip(offset).take(limit).toList(),
    total: all.length,
    newIds: newIds,
  );

  @override
  Future<FriendPage<Friend>> friends({
    FriendFilter filter = const FriendFilter(),
    required int offset,
    required int limit,
  }) async {
    calls.add('friends $offset $limit');
    return _cut(people, offset, limit, [
      for (final f in people)
        if (f.unseen) f.friendshipId,
    ]);
  }

  @override
  Future<FriendPage<FriendRequest>> receivedRequests({
    required int offset,
    required int limit,
  }) async => _cut(asks, offset, limit, [
    for (final r in asks)
      if (!r.viewed) r.id,
  ]);

  @override
  Future<void> markSeen(String friendshipId) async {
    calls.add('seen $friendshipId');
    people = [
      for (final f in people)
        f.friendshipId == friendshipId
            ? _friend(friendshipId, pinned: f.pinned)
            : f,
    ];
  }

  void _answer(String what, String id) {
    calls.add('$what $id');
    if (error != null) throw error!;
    asks = [
      for (final r in asks)
        if (r.id != id) r,
    ];
  }

  @override
  Future<String?> accept(String friendshipId) async {
    _answer('accept', friendshipId);
    people = [_friend(friendshipId, unseen: true), ...people];
    return 'room';
  }

  @override
  Future<void> reject(String friendshipId) async =>
      _answer('reject', friendshipId);

  @override
  Future<void> remove(String friendshipId) async {
    calls.add('remove $friendshipId');
    people = [
      for (final f in people)
        if (f.friendshipId != friendshipId) f,
    ];
  }

  @override
  Future<void> setPinned(String friendshipId, {required bool pinned}) async =>
      calls.add('pin $friendshipId $pinned');
}

class _Chat extends Fake implements ChatApi {
  @override
  Future<PagedList<ChatRoomSummary>> rooms({
    required int offset,
    required int limit,
  }) async => const PagedList.empty();
}

class _Garden extends Fake implements GardenApi {
  @override
  Future<String> translateProfileText(String text, String target) async =>
      '번역 $text';
  @override
  Future<String> translateRequestMessage(String text, String target) async =>
      '번역 $text';
}

class _Session extends SessionController {
  @override
  SessionState build() => const SessionState(
    status: SessionStatus.authenticated,
    profile: MeProfile(id: 'me', nickname: '나', country: 'KR'),
  );
}

Friend _friend(
  String id, {
  bool pinned = false,
  bool unseen = false,
  bool online = false,
  Duration? ago,
  String country = 'KR',
  String nickname = '김지우',
}) => Friend(
  friendshipId: id,
  userId: 'u-$id',
  nickname: nickname,
  age: 25,
  gender: 'FEMALE',
  country: country,
  intro: '소개 글',
  pinned: pinned,
  unseen: unseen,
  online: online,
  lastSeenAt: ago == null ? null : DateTime.now().subtract(ago),
);

FriendRequest _ask(
  String id, {
  bool viewed = false,
  bool online = false,
  Duration ago = const Duration(hours: 3),
}) => FriendRequest(
  id: id,
  requesterId: 'u-$id',
  addresseeId: 'me',
  status: 'PENDING',
  partnerNickname: '사쿠라',
  partnerAge: 27,
  partnerCountry: 'JP',
  message: 'こんにちは',
  partnerOnline: online,
  viewed: viewed,
  createdAt: DateTime.now().subtract(ago),
);

/// 친구 화면 새 판(기획서 261228 7장, 시안 `친구방 화면/`).
void main() {
  late _Api api;
  setUp(() => api = _Api());

  Future<void> open(WidgetTester t, {String lang = 'ko'}) async {
    t.view.physicalSize = const Size(1080, 2640);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith(_Session.new),
          friendApiProvider.overrideWithValue(api),
          chatApiProvider.overrideWithValue(_Chat()),
          gardenApiProvider.overrideWithValue(_Garden()),
          socketPacketProvider.overrideWith((ref) => const Stream<Packet>.empty()),
          postInfoProvider.overrideWith(
            (ref, id) async => PostInfo(
              userId: id,
              nickname: '강단비',
              age: 27,
              country: id.startsWith('u-kr') ? 'KR' : 'JP',
            ),
          ),
        ],
        child: MaterialApp(
          locale: Locale(lang),
          theme: AppTheme.darkFor(lang),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: const Scaffold(body: SafeArea(child: FriendsScreen())),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Finder art(String asset) =>
      find.byWidgetPredicate((w) => w is ArtImage && w.asset == asset);
  Finder within(int i, Finder f) =>
      find.descendant(of: find.byType(FriendCircle).at(i), matching: f);
  Rect px(WidgetTester t, Finder f) {
    final r = t.getRect(f);
    return Rect.fromLTRB(
      r.left * 2.625,
      r.top * 2.625,
      r.right * 2.625,
      r.bottom * 2.625,
    );
  }

  Future<void> openRequests(WidgetTester t) async {
    // 두 탭의 자리는 고정이다(시안 571, 356).
    await t.tapAt(const Offset(800 / 2.625, 405 / 2.625));
    await t.pumpAndSettle();
  }

  testWidgets('자리와 크기가 시안대로 — 흰 원 392 · 사진 386 · 이름표 424×86', (t) async {
    api.people = [_friend('a'), _friend('b'), _friend('c')];
    await open(t);
    final a = px(t, find.byType(FriendCircle).at(0));
    final b = px(t, find.byType(FriendCircle).at(1));
    final c = px(t, find.byType(FriendCircle).at(2));
    expect(a.left, closeTo(67, 1));
    expect(b.left, closeTo(588, 1));
    expect(c.top - a.top, closeTo(618, 1));
    final face = px(t, within(0, find.byType(PersonFace)));
    expect(face.width, closeTo(386, 1));
    expect(face.center.dx, closeTo(67 + 212, 1));
    expect(a.height, closeTo(504, 1));
    expect(find.text('새로운 친구도, 소중한 친구도 이곳에서!'), findsOneWidget); // 제목 아래 한 줄
    expect(t.takeException(), isNull);
  });

  testWidgets('N·핀·ON·시간 — 고정한 친구에게 새 소식이 있으면 핀 자리에 N', (t) async {
    api.people = [
      _friend('pin-new', pinned: true, unseen: true, online: true),
      _friend('pin', pinned: true, ago: const Duration(hours: 3)),
      _friend('new', unseen: true, ago: const Duration(days: 6, hours: 20)),
      _friend('old', ago: const Duration(days: 7, hours: 2)),
      _friend('never'),
    ];
    api.asks = [_ask('q1'), _ask('q2', viewed: true)];
    await open(t);
    expect(within(0, art(FriendArt.newMark)), findsOneWidget);
    expect(within(0, art(FriendArt.pin)), findsNothing);
    expect(within(0, art(FriendArt.online)), findsOneWidget);
    expect(within(1, art(FriendArt.pin)), findsOneWidget);
    expect(within(1, find.text('3시간 전')), findsOneWidget);
    expect(within(2, find.text('6일 전')), findsOneWidget);
    // 7일을 넘기면 시간을 안 쓴다 · 접속 기록이 없어도 안 쓴다.
    for (final i in [3, 4]) {
      expect(within(i, find.byType(Text)), findsOneWidget); // 이름표뿐
      expect(within(i, art(FriendArt.newMark)), findsNothing);
    }
    // 탭 숫자 = N 개수.
    final dots = t.widgetList<RedDot>(find.byType(RedDot)).map((d) => d.count);
    expect(dots, [2, 1]);
  });

  testWidgets('20개씩 — 끝이 가까우면 다음 20개, 탭 숫자는 처음부터 전체', (t) async {
    api.people = [
      for (var i = 0; i < 45; i++)
        _friend('f$i', unseen: true, nickname: '친구$i'),
    ];
    await open(t);
    expect(api.calls, ['friends 0 20']);
    expect(t.widget<RedDot>(find.byType(RedDot).first).count, 45);
    for (var i = 0; i < 12; i++) {
      await t.drag(find.byType(GridView), const Offset(0, -700));
      await t.pumpAndSettle();
    }
    expect(api.calls, ['friends 0 20', 'friends 20 20', 'friends 40 20']);
    expect(find.text('친구44 25'), findsOneWidget);
  });

  for (final (lang, friends, asks) in [
    ('ko', '친구를 추가하고 즐거운 대화를 나눠보세요', '받은 친구 신청이 없습니다'),
    ('ja', '友だちを追加して、\n楽しい会話を始めましょう', '受け取った友だちリクエストはありません'),
  ]) {
    testWidgets('빈 목록 문구가 목록 자리 가운데($lang)', (t) async {
      await open(t, lang: lang);
      void centered(String text) {
        final area = t.getRect(find.byType(FriendListNotice));
        final words = t.getRect(find.text(keepKoreanWords(text)));
        expect(words.center.dy, closeTo(area.center.dy, 1));
        expect(words.center.dx, closeTo(area.center.dx, 1));
      }

      centered(friends);
      await openRequests(t);
      centered(asks);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('친구를 열면 "봤다"를 남기고 N이 꺼진다 — 고정한 친구는 다시 핀', (t) async {
    api.people = [_friend('a', pinned: true, unseen: true)];
    await open(t);
    await t.tap(find.byType(FriendCircle));
    await t.pumpAndSettle();
    expect(api.calls, contains('seen a'));
    expect(art(FriendArt.pinLarge), findsOneWidget);
    await t.tap(art(RequestDetailArt.back));
    await t.pumpAndSettle();
    expect(find.byType(FriendPostScreen), findsNothing);
    expect(within(0, art(FriendArt.pin)), findsOneWidget);
    expect(within(0, art(FriendArt.newMark)), findsNothing);
  });

  testWidgets('[친구 관리]는 아래에서 — 떠 있는 동안 보라, 다시 누르면 닫힌다, 고정하면 핀', (t) async {
    api.people = [_friend('a')];
    await open(t);
    await t.tap(find.byType(FriendCircle));
    await t.pumpAndSettle();
    expect(art(FriendArt.pinLarge), findsNothing);
    final manage = art(FriendArt.manageOff);
    expect(px(t, manage).left, closeTo(668, 1));
    await t.tap(manage);
    await t.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(art(FriendArt.manageOn), findsOneWidget);
    await t.tapAt(const Offset(200, 60)); // 메뉴 바깥
    await t.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(manage, findsOneWidget);

    await t.tap(manage);
    await t.pumpAndSettle();
    await t.tap(find.text('목록 상단 고정'));
    await t.pumpAndSettle();
    expect(api.calls, contains('pin a true'));
    expect(art(FriendArt.pinLarge), findsOneWidget);
  });

  testWidgets('[친구 해제] — 묻고, [아니요]면 그대로, [네]면 완료 팝업 뒤 목록에서 빠진다', (t) async {
    api.people = [_friend('a')];
    await open(t);
    await t.tap(find.byType(FriendCircle));
    await t.pumpAndSettle();
    Future<void> ask() async {
      await t.tap(art(FriendArt.manageOff));
      await t.pumpAndSettle();
      await t.tap(find.text('친구 해제'));
      await t.pumpAndSettle();
      expect(find.text('친구 해제'), findsOneWidget); // 팝업 제목
      expect(find.textContaining(keepKoreanWords('친구를 해제하시겠습니까?')), findsOneWidget);
    }

    await ask();
    await t.tap(find.text('아니요'));
    await t.pumpAndSettle();
    expect(api.calls, isNot(contains('remove a')));

    await ask();
    await t.tap(find.text('네'));
    await t.pumpAndSettle();
    expect(api.calls, contains('remove a'));
    expect(find.textContaining(keepKoreanWords('친구가 해제되었습니다.')), findsOneWidget);
    expect(find.byType(FriendPostScreen), findsOneWidget); // [확인]까지는 그대로
    await t.tap(find.text('확인'));
    await t.pumpAndSettle();
    expect(find.byType(FriendPostScreen), findsNothing);
    expect(find.byType(FriendCircle), findsNothing);
  });

  for (final (lang, accept, words) in [
    ('ko', true, '친구 신청을 수락하였습니다.'),
    ('ko', false, '친구 요청을 거절하였습니다.'),
    ('ja', true, '友だちリクエストを承認しました。'),
    ('ja', false, '友だちリクエストを拒否しました。'),
  ]) {
    testWidgets('신청에 답하면 완료 팝업 → 목록에서 빠진다($lang, 수락 $accept)', (t) async {
      api.asks = [_ask('q')];
      await open(t, lang: lang);
      await openRequests(t);
      expect(within(0, art(FriendArt.newMark)), findsOneWidget);
      await t.tap(find.byType(FriendCircle));
      await t.pumpAndSettle();
      await t.tap(
        art(accept ? FriendArt.acceptFriend : RequestDetailArt.refuse),
      );
      await t.pumpAndSettle();
      expect(api.calls, contains('${accept ? 'accept' : 'reject'} q'));
      expect(find.textContaining(keepKoreanWords(words)), findsOneWidget);
      await t.tap(find.text(lang == 'ko' ? '확인' : '確認'));
      await t.pumpAndSettle();
      expect(find.byType(FriendRequestScreen), findsNothing);
      // 수락하면 [친구 목록]으로 옮겨 새 친구가 보이고, 거절하면 빈 [받은 신청]에 남는다.
      expect(find.byType(FriendCircle), accept ? findsOneWidget : findsNothing);
      expect(t.widget<ArtTabs>(find.byType(ArtTabs)).index, accept ? 0 : 1);
    });
  }

  testWidgets('상대가 100명이면 이유를 말하고 화면은 남는다', (t) async {
    api.asks = [_ask('q')];
    api.error = const ApiException(
      code: 'FRIEND_TARGET_LIMIT_EXCEEDED',
      message: 'x',
    );
    await open(t);
    await openRequests(t);
    await t.tap(find.byType(FriendCircle));
    await t.pumpAndSettle();
    await t.tap(art(FriendArt.acceptFriend));
    await t.pumpAndSettle();
    expect(
      find.text(
        keepKoreanWords('상대방의 친구 목록이 가득 찼습니다. 나중에 다시 시도해 주세요'),
      ),
      findsOneWidget,
    );
    await t.tap(find.text('확인'));
    await t.pumpAndSettle();
    expect(find.byType(FriendRequestScreen), findsOneWidget);
  });

  testWidgets('저절로 뜬 친구 신청 팝업(채팅창)에서 거절해도 완료 팝업이 뜬다', (t) async {
    api.asks = [_ask('q')];
    await open(t);
    bool? answer = true;
    runIncomingFriendRequestFlow(
      t.element(find.byType(FriendsScreen)),
      userId: 'u-q',
      friendshipId: 'q',
    ).then((v) => answer = v);
    await t.pumpAndSettle();
    await t.tap(find.text('거절'));
    await t.pumpAndSettle();
    expect(api.calls, contains('reject q'));
    expect(
      find.textContaining(keepKoreanWords('친구 요청을 거절하였습니다.')),
      findsOneWidget,
    );
    await t.tap(find.text('확인'));
    await t.pumpAndSettle();
    expect(answer, isFalse);
  });

  testWidgets('[원문]은 나라가 다를 때만 · 누르면 원문으로 바뀐다', (t) async {
    api.people = [_friend('kr'), _friend('jp', country: 'JP')];
    await open(t);
    final original = art(RequestDetailArt.viewOriginal);
    await t.tap(find.byType(FriendCircle).at(0));
    await t.pumpAndSettle();
    expect(find.text('번역 소개 글'), findsOneWidget);
    expect(original, findsNothing);
    await t.tap(art(RequestDetailArt.back));
    await t.pumpAndSettle();
    await t.tap(find.byType(FriendCircle).at(1));
    await t.pumpAndSettle();
    expect(original, findsOneWidget);
    await t.tap(original);
    await t.pumpAndSettle();
    expect(find.text('소개 글'), findsOneWidget);
  });
}
