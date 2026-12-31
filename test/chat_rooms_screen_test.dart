import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/app/theme/app_theme.dart';
import 'package:project_chat/core/error/api_exception.dart';
import 'package:project_chat/core/network/packet.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/core/util/korean_wrap.dart';
import 'package:project_chat/core/util/paged_list.dart';
import 'package:project_chat/features/chat/data/datasources/chat_api.dart';
import 'package:project_chat/features/chat/data/models/chat_models.dart';
import 'package:project_chat/features/chat/presentation/screens/chat_rooms_screen.dart';
import 'package:project_chat/features/chat/presentation/widgets/talk_art.dart';
import 'package:project_chat/features/chat/presentation/widgets/talk_cell.dart';
import 'package:project_chat/l10n/app_localizations.dart';

class _Api extends Fake implements ChatApi {
  List<ChatRoomSummary> all = [];
  List<ChatRequest> asks = [];
  final calls = <String>[];
  bool down = false;

  @override
  Future<PagedList<ChatRoomSummary>> rooms({
    required int offset,
    required int limit,
  }) async {
    calls.add('$offset+$limit');
    if (down) throw const ApiException(message: 'x');
    return PagedList(
      items: all.skip(offset).take(limit).toList(),
      total: all.length,
      newIds: [
        for (final r in all)
          if (r.unreadCount > 0) r.roomId,
      ],
    );
  }

  @override
  Future<PagedList<ChatRequest>> receivedRequests({
    required int offset,
    required int limit,
  }) async => PagedList(
    items: asks.skip(offset).take(limit).toList(),
    total: asks.length,
    newIds: [
      for (final r in asks)
        if (!r.viewed) r.id,
    ],
  );
}

ChatRoomSummary _room(
  String id, {
  String name = '김지우',
  int unread = 0,
  String? text,
  bool online = false,
  Duration ago = const Duration(minutes: 10),
}) => ChatRoomSummary(
  roomId: id,
  type: 'MATCH',
  partnerId: 'u-$id',
  partnerNickname: name,
  partnerAge: 25,
  partnerGender: 'FEMALE',
  unreadCount: unread,
  unreadText: text,
  partnerOnline: online,
  lastMessageAt: DateTime.now().subtract(ago),
);

/// 대화방 두 목록 새 판(기획서 261228 6장, 시안 `대화방 화면/` 12-29).
void main() {
  late _Api api;
  setUp(() => api = _Api());
  setUpAll(() async {
    for (final (family, file) in [
      ('AppKo', 'NotoSansKR'),
      ('AppJa', 'NotoSansJP'),
    ]) {
      final bytes = File('assets/fonts/$file.ttf').readAsBytesSync();
      await (FontLoader(
        family,
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  Finder art(String path) => find.byWidgetPredicate(
    (w) =>
        w is Image &&
        w.image is AssetImage &&
        (w.image as AssetImage).assetName == path,
  );

  Future<void> open(WidgetTester t, {String lang = 'ko'}) async {
    t.view.physicalSize = const Size(1080, 2640);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          chatApiProvider.overrideWithValue(api),
          socketPacketProvider.overrideWith((_) => const Stream<Packet>.empty()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(lang),
          theme: AppTheme.darkFor(lang),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: const Scaffold(body: SafeArea(child: ChatRoomsScreen())),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  }

  Future<void> shot(WidgetTester t, String name) async {
    // 눈으로 볼 때: POPUP_SHOT=<폴더> flutter test --update-goldens …
    final dir = Platform.environment['POPUP_SHOT'];
    if (dir == null) return;
    await t.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        final image = (e.widget as Image).image;
        if (image is AssetImage) await precacheImage(image, e);
      }
      for (final path in [TalkArt.nameTag, TalkArt.unreadTag]) {
        await precacheImage(AssetImage(path), t.element(find.byType(Scaffold)));
      }
    });
    await t.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(Uri.file('$dir/$name.png')),
    );
  }

  testWidgets('카드 — 안 읽은 글만 11자 · 이름 8자 · ON 아니면 시간 · 탭은 사람 수', (t) async {
    api.all = [
      _room('a', unread: 7, text: '지금 혹시 시간 괜찮으세요?', online: true),
      _room('b', unread: 1, name: '가나다라마바사아자차'), // 사진만 왔다
      _room('c', ago: const Duration(days: 3)),
    ];
    await open(t);
    expect(find.text('지금 혹시 시간 괜찮…'), findsOneWidget);
    expect(find.text('가나다라마바사아… 25'), findsOneWidget);
    expect(art(TalkArt.online), findsOneWidget);
    expect(find.text('10분 전'), findsOneWidget);
    expect(find.text('3일 전'), findsOneWidget);
    expect(art(TalkArt.newMark), findsNWidgets(2));
    // 메시지는 여덟이지만 사람은 둘이다.
    expect(t.widget<RedDot>(find.byType(RedDot)).count, 2);

    // 시안 자리 — 첫 카드 24,500 · 둘째 571 · 다음 줄 1224(여기는 상태바가 없어 세로는 간격만 본다).
    final cells = [
      for (var i = 0; i < 3; i++) t.getRect(find.byType(TalkCell).at(i)),
    ];
    expect(cells[0].left * 2.625, closeTo(24, 0.6));
    expect(cells[1].left * 2.625, closeTo(571, 0.6));
    expect(cells[0].width * 2.625, closeTo(485, 0.6));
    expect(cells[0].height * 2.625, closeTo(663, 0.6));
    expect((cells[2].top - cells[0].top) * 2.625, closeTo(724, 0.6));
    await shot(t, 'rooms');
  });

  testWidgets('받은 신청 — 같은 카드, 신청 글은 없다', (t) async {
    api.asks = [
      ChatRequest(
        id: 'q',
        fromUserId: 'u',
        toUserId: 'me',
        message: '안녕하세요',
        status: 'PENDING',
        partnerNickname: '사쿠라',
        partnerAge: 27,
        viewed: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    ];
    await open(t);
    await t.tap(art(TalkArt.tabReceiveOff));
    await t.pumpAndSettle();
    expect(find.text('사쿠라 27'), findsOneWidget);
    expect(find.text('2시간 전'), findsOneWidget);
    expect(find.text('안녕하세요'), findsNothing);
    expect(art(TalkArt.newMark), findsOneWidget);
    await shot(t, 'requests');
  });

  testWidgets('끝까지 내리면 다음 20개를 부른다', (t) async {
    api.all = [for (var i = 0; i < 45; i++) _room('$i', name: '사람$i')];
    await open(t);
    expect(api.calls, ['0+20']);
    for (var i = 0; i < 12; i++) {
      await t.drag(find.byType(GridView), const Offset(0, -900));
      await t.pumpAndSettle();
    }
    expect(api.calls, ['0+20', '20+20', '40+20']);
    expect(find.text('사람44 25'), findsOneWidget);
  });

  for (final (lang, rooms, asks) in [
    ('ko', '현재 진행 중인 대화가 없습니다', '받은 대화 신청이 없습니다'),
    ('ja', '現在進行中の会話はありません', '受け取った会話リクエストはありません'),
  ]) {
    testWidgets('빈 목록은 화면 가운데($lang)', (t) async {
      await open(t, lang: lang);
      final text = find.text(keepKoreanWords(rooms));
      final area = t.getRect(find.byType(RefreshIndicator));
      expect(t.getCenter(text).dy, closeTo(area.center.dy, 1));
      await shot(t, 'empty_$lang');
      await t.tap(art(TalkArt.tabReceiveOff));
      await t.pumpAndSettle();
      expect(find.text(keepKoreanWords(asks)), findsOneWidget);
    });
  }

  testWidgets('못 읽었으면 "없습니다"라고 하지 않는다', (t) async {
    api.down = true;
    await open(t);
    expect(find.text(keepKoreanWords('대화를 불러오지 못했어요.')), findsOneWidget);
  });

  test('글 자르기 — 줄바꿈은 빈칸, 이모지는 통째로', () {
    expect(clipChars('안녕\n하세요', 11), '안녕 하세요');
    expect(clipChars('12345678901', 11), '12345678901');
    expect(clipChars('123456789012', 11), '12345678901…');
    expect(clipChars('👨‍👩‍👧' * 12, 11), '${'👨‍👩‍👧' * 11}…');
  });
}

