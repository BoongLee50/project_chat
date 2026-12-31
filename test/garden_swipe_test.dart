import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/core/error/api_exception.dart';
import 'package:project_chat/core/network/server_image.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/features/garden/data/datasources/garden_api.dart';
import 'package:project_chat/features/garden/data/models/feed_item.dart';
import 'package:project_chat/features/garden/presentation/providers/garden_provider.dart';
import 'package:project_chat/features/garden/presentation/screens/garden_screen.dart';
import 'package:project_chat/l10n/app_localizations.dart';

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

FeedItem _person(int i) => FeedItem(
  userId: 'u$i',
  nickname: '사람$i',
  photoUrls: ['/$i-a', '/$i-b', '/$i-c'],
  photoLocked: false,
  totalPhotos: 3,
  interests: const [],
  likes: 0,
  comments: 0,
  likedByMe: false,
  pick: false,
  online: false,
);

class _Api extends Fake implements GardenApi {
  _Api(this.pages);

  /// 커서 = 쪽 번호. 커서 없이 부르면 처음부터 다시(서버는 다 봤으면 넘긴 사람까지 다시 준다).
  List<List<FeedItem>> pages;
  final cursors = <String?>[];
  final skipped = <String>[];
  var liked = 0;

  /// 있으면 이것이 끝날 때까지 기다린다.
  Completer<void>? gate;
  Completer<void>? skipGate;
  var offline = false;

  @override
  Future<FeedPage> feed({
    String? gender,
    int? ageDecade,
    String? country,
    String? cursor,
  }) async {
    cursors.add(cursor);
    final n = int.parse(cursor ?? '0');
    final pages = this.pages; // 응답은 부른 때의 것
    await gate?.future;
    if (offline) throw const ApiException(code: 'NETWORK', message: 'x');
    return FeedPage(
      items: pages[n],
      nextCursor: n + 1 < pages.length ? '${n + 1}' : null,
    );
  }

  @override
  Future<void> skip(String targetUserId) async {
    skipped.add(targetUserId);
    await skipGate?.future;
  }

  @override
  Future<void> like(String targetUserId) async => liked++;
}

/// 가든 — 끌어서 넘기기와 다음 사람 사진 미리 받기(`수정사항/20261231` <달빛가든>).
void main() {
  late _Api api;
  late List<String> fetched;

  Future<void> open(
    WidgetTester t,
    List<List<FeedItem>> pages, {
    Completer<void>? photos,
  }) async {
    t.view.physicalSize = const Size(1080, 2640);
    t.view.devicePixelRatio = 2.625;
    // 폰과 같은 흔들림 허용값(8dp) — 넣지 않으면 시험만 18dp로 너그럽다.
    t.view.gestureSettings = const ui.GestureSettings(physicalTouchSlop: 21);
    addTearDown(t.view.reset);
    api = _Api(pages);
    fetched = [];
    // 폰 저장은 끈다 — 두 번 받으면 여기서 바로 드러난다.
    final loader = ServerImageLoader((url) async {
      fetched.add(url);
      await photos?.future;
      return _png;
    }, cacheRoot: () async => throw const FileSystemException('no cache'));
    addTearDown(PaintingBinding.instance.imageCache.clear);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          gardenApiProvider.overrideWithValue(api),
          serverImageLoaderProvider.overrideWithValue(loader),
        ],
        child: const MaterialApp(
          locale: Locale('ko'),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: Scaffold(body: SafeArea(child: GardenScreen())),
        ),
      ),
    );
    await t.pump();
    await t.pump();
  }

  /// 그림을 실제로 풀 시간을 준다(테스트 시계로는 안 풀린다).
  Future<void> settlePhotos(WidgetTester t) async {
    for (var i = 0; i < 6; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await t.pump();
    }
  }

  Finder card(int i) => find.text('사람$i');
  // 글자 왼쪽 위가 화면에서 어디인지 — 카드가 움직이고 기울면 함께 변한다.
  Offset at(WidgetTester t, int i) => t.getTopLeft(card(i));
  double tilt(WidgetTester t, int i) {
    final box = t.renderObject<RenderBox>(card(i));
    final a = box.localToGlobal(Offset.zero);
    final b = box.localToGlobal(Offset(box.size.width, 0));
    return (b - a).direction;
  }

  final people = [for (var i = 0; i < 6; i++) _person(i)];
  const top = Offset(200, 330);
  const bottom = Offset(200, 700);

  testWidgets('끌면 손가락을 따라 움직이며 기울고, 덜 끌고 놓으면 제자리로', (t) async {
    await open(t, [people]);
    final home = at(t, 0);
    expect(tilt(t, 0), 0);
    expect(card(1), findsOneWidget); // 다음 사람이 뒤에 이미 있다

    final g = await t.startGesture(top);
    await g.moveBy(const Offset(30, 0));
    await g.moveBy(const Offset(60, 0));
    await t.pump();
    expect(at(t, 0).dx, greaterThan(home.dx + 50));
    expect(tilt(t, 0), greaterThan(0.02));
    await t.pump(const Duration(milliseconds: 300)); // 멈췄다 놓는다
    await g.up();
    await t.pumpAndSettle();
    expect(at(t, 0), home);
    expect(tilt(t, 0), 0);
    expect(api.skipped, isEmpty);
  });

  testWidgets('왼쪽으로 끌거나 아래쪽을 잡으면 반대로 기운다', (t) async {
    await open(t, [people]);
    for (final (from, dx, sign) in [(top, -60.0, -1), (bottom, 60.0, -1)]) {
      final g = await t.startGesture(from);
      await g.moveBy(Offset(dx.sign * 30, 0));
      await g.moveBy(Offset(dx, 0));
      await t.pump();
      expect(tilt(t, 0).sign, sign);
      await t.pump(const Duration(milliseconds: 300));
      await g.up();
      await t.pumpAndSettle();
    }
    expect(api.skipped, isEmpty);
  });

  testWidgets('끝까지 끌면 기운 채 날아가고 다음 사람이 제자리에', (t) async {
    await open(t, [people]);
    final home = at(t, 0);
    final g = await t.startGesture(top);
    await g.moveBy(const Offset(-30, 0));
    await g.moveBy(const Offset(-160, 0));
    await t.pump(const Duration(milliseconds: 300));
    await g.up();
    await t.pump();
    expect(api.skipped, ['u0']); // 놓는 순간
    await t.pump(const Duration(milliseconds: 80));
    expect(card(0), findsOneWidget); // 아직 날아가는 중
    expect(tilt(t, 0).abs(), greaterThan(0.1));
    await t.pumpAndSettle();
    expect(card(0), findsNothing);
    expect(at(t, 1).dy, home.dy);
    expect(tilt(t, 1), 0);
    expect(card(2), findsOneWidget);
  });

  testWidgets('멀리 끌었어도 되돌리며 튕기면 안 넘어간다', (t) async {
    await open(t, [people]);
    final g = await t.startGesture(top);
    await g.moveBy(const Offset(30, 0));
    await g.moveBy(const Offset(180, 0));
    for (var i = 1; i <= 4; i++) {
      await g.moveBy(
        const Offset(-20, 0),
        timeStamp: Duration(milliseconds: 500 + i * 10),
      );
    }
    await g.up(timeStamp: const Duration(milliseconds: 541));
    await t.pumpAndSettle();
    expect(api.skipped, isEmpty);
  });

  testWidgets('다 날아가기를 기다리지 않고 연달아 튕겨도 한 명씩', (t) async {
    await open(t, [people.take(3).toList()]);
    for (var i = 0; i < 3; i++) {
      await t.flingFrom(top, const Offset(80, 0), 1500);
      await t.pump(const Duration(milliseconds: 30));
    }
    expect(api.skipped, ['u0', 'u1', 'u2']);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  // 폰이 바빠 화면이 늦게 그려지면 다음 손짓이 **아직 맨 앞에 있는 옛 카드**로 들어온다(에뮬에서 겪음 — 같은 key 둘).
  testWidgets('다시 그려지기 전에 또 튕겨도 같은 사람을 두 번 넘기지 않는다', (t) async {
    await open(t, [people]);
    for (var i = 0; i < 2; i++) {
      await t.flingFrom(
        top,
        const Offset(80, 0),
        1500,
        frameInterval: const Duration(minutes: 1), // 사이에 화면을 안 그린다
      );
    }
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(api.skipped, ['u0']);
    expect(card(0), findsNothing);
    expect(card(1), findsOneWidget);
  });

  testWidgets('탭은 다음 장 · 좋아요는 그대로 · 새 사람은 처음 장부터', (t) async {
    await open(t, [people]);
    await t.tapAt(top);
    await t.pump();
    expect(find.text('2/3'), findsOneWidget);
    await t.tap(find.text('0').first, warnIfMissed: false); // 뒤 카드의 숫자(안 눌린다)
    await t.tapAt(t.getCenter(find.text('0').at(2)) - const Offset(25, 0));
    await t.pump();
    expect(api.liked, 1);
    await t.flingFrom(top, const Offset(80, 0), 1500);
    await t.pumpAndSettle();
    expect(find.text('2/3'), findsNothing);
    expect(find.text('1/3'), findsWidgets);
  });

  testWidgets('다음 세 사람의 첫 사진까지 미리 받고, 넘겨도 다시 받지 않는다', (t) async {
    await open(t, [people]);
    await settlePhotos(t);
    expect(fetched.toSet(), {'/0-a', '/0-b', '/0-c', '/1-a', '/2-a', '/3-a'});

    await t.flingFrom(top, const Offset(80, 0), 1500);
    await t.pumpAndSettle();
    await settlePhotos(t);
    expect(fetched, containsAll(['/1-b', '/1-c', '/4-a']));
    expect(fetched.length, fetched.toSet().length, reason: '$fetched');
  });

  testWidgets('이 사람의 셋째 장부터는 다음 사람들 뒤에 받는다', (t) async {
    final photos = Completer<void>();
    await open(t, [people], photos: photos);
    expect(fetched.toSet(), {'/0-a', '/0-b', '/1-a', '/2-a', '/3-a'});
    photos.complete();
    await settlePhotos(t);
    expect(fetched, contains('/0-c'));
  });

  testWidgets('넷 남으면 다음 쪽 — 받는 동안 또 넘겨도 한 번만, 넘긴 사람은 안 되살아난다', (t) async {
    await open(t, [
      people,
      [_person(5), _person(6), _person(7)], // u5는 겹쳐 온 사람
    ]);
    api.gate = Completer<void>();
    await t.flingFrom(top, const Offset(80, 0), 1500);
    await t.pumpAndSettle();
    expect(api.cursors, [null]); // 다섯 남음
    for (var i = 0; i < 3; i++) {
      await t.flingFrom(top, const Offset(80, 0), 1500);
      await t.pumpAndSettle();
    }
    expect(api.cursors, [null, '1']);
    api.gate!.complete();
    await t.pumpAndSettle();
    final ref = ProviderScope.containerOf(t.element(find.byType(GardenScreen)));
    expect(
      [for (final e in ref.read(feedProvider).value!) e.userId],
      ['u4', 'u5', 'u6', 'u7'],
    );
  });

  testWidgets('8dp까지는 탭, 그보다 끌면 카드가 따라온다(폰 값)', (t) async {
    await open(t, [people]);
    var g = await t.startGesture(top);
    await g.moveBy(const Offset(6, 3));
    await g.up();
    await t.pump();
    expect(find.text('2/3'), findsOneWidget);

    final home = at(t, 0);
    g = await t.startGesture(top);
    await g.moveBy(const Offset(12, 0));
    await g.moveBy(const Offset(12, 0));
    await t.pump();
    expect(at(t, 0).dx, greaterThan(home.dx));
    await t.pump(const Duration(milliseconds: 300));
    await g.up();
    await t.pumpAndSettle();
    expect(find.text('2/3'), findsOneWidget); // 끈 것은 탭이 아니다
    expect(api.skipped, isEmpty);
  });

  // ── 끝까지 넘기면 처음부터 다시(기획 4-1 "다시 반복하여 출력" · 사용자 2026-12-31) ──
  Future<void> swipe(WidgetTester t) async {
    await t.flingFrom(top, const Offset(80, 0), 1500);
    await t.pumpAndSettle();
  }

  ProviderContainer container(WidgetTester t) =>
      ProviderScope.containerOf(t.element(find.byType(GardenScreen)));
  List<String> deck(WidgetTester t) => [
    for (final e in container(t).read(feedProvider).value!) e.userId,
  ];

  testWidgets('한 명 남으면 처음부터 다시 받아 잇는다 — 방금 넘긴 사람은 맨 뒤', (t) async {
    await open(t, [people]);
    for (var i = 0; i < 4; i++) {
      await swipe(t);
    }
    expect(api.cursors, [null]); // 둘 남음 — 아직
    await swipe(t);
    expect(api.cursors, [null, null]);
    expect(deck(t), ['u5', 'u0', 'u1', 'u2', 'u3', 'u4']);
    for (var i = 0; i < 5; i++) {
      await swipe(t);
    }
    expect(api.cursors, [null, null, null]);
    expect(deck(t).length, 6);
  });

  testWidgets('다시 받은 것도 여러 쪽이면 이어서 다음 쪽을 받는다', (t) async {
    await open(t, [
      people,
      [_person(6)],
    ]);
    for (var i = 0; i < 6; i++) {
      await swipe(t);
    }
    // 처음 · 둘째 쪽(4명 이하) · 끝나서 처음부터
    expect(api.cursors, [null, '1', null]);
    expect(deck(t).first, 'u6');
    await swipe(t);
    await swipe(t);
    await swipe(t);
    expect(api.cursors, [null, '1', null, '1']);
  });

  testWidgets('한 명뿐이면 넘길 때마다 그 사람이 다시 — 날아가던 카드도 끝까지 날아간다', (t) async {
    await open(t, [
      [_person(0)],
    ]);
    await t.tapAt(top); // 둘째 장을 보다가
    await t.pump();
    for (var i = 1; i <= 3; i++) {
      await t.flingFrom(top, const Offset(80, 0), 1500);
      await t.pump();
      await t.pump(const Duration(milliseconds: 60));
      expect(card(0), findsNWidgets(2)); // 날아가는 것 + 새로 온 것
      await t.pumpAndSettle();
      expect(card(0), findsOneWidget);
      expect(find.text('1/3'), findsOneWidget); // 처음 장부터
      expect(api.cursors.length, 1 + i); // 넘길 때마다 한 번씩만
    }
    expect(t.takeException(), isNull);
  });

  testWidgets('두 명이면 번갈아', (t) async {
    await open(t, [people.take(2).toList()]);
    for (final want in [
      ['u1', 'u0'],
      ['u0', 'u1'],
      ['u1', 'u0'],
    ]) {
      await swipe(t);
      expect(deck(t), want);
    }
  });

  testWidgets('볼 사람이 없으면 한 번만 물어보고 빈 배경', (t) async {
    await open(t, [
      [_person(0)],
    ]);
    api.pages = [[]];
    await swipe(t);
    await t.pump(const Duration(seconds: 30));
    expect(api.cursors, [null, null]);
    expect(find.textContaining('사람'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('새로 받은 것이 모두 화면에 있는 사람이면 되풀이하지 않는다', (t) async {
    await open(t, [people.take(2).toList()]);
    api.pages = [
      [_person(1)],
    ];
    await swipe(t);
    await t.pump(const Duration(seconds: 30));
    expect(api.cursors, [null, null]);
    expect(deck(t), ['u1']);
    await swipe(t); // 그 사람까지 넘기면 다시
    expect(api.cursors.length, 3);
    expect(deck(t), ['u1']);
  });

  testWidgets('방금 넘긴 것이 서버에 닿은 뒤에 다시 받는다', (t) async {
    await open(t, [people.take(2).toList()]);
    api.skipGate = Completer<void>();
    await swipe(t);
    expect(api.cursors, [null]);
    api.skipGate!.complete();
    await t.pumpAndSettle();
    expect(api.cursors, [null, null]);
  });

  testWidgets('받는 동안 마지막 사람까지 넘겨도 이어지고, 차단한 사람은 안 되살아난다', (t) async {
    await open(t, [people.take(3).toList()]);
    api.gate = Completer<void>();
    await swipe(t);
    await swipe(t); // u2만 남음 → 받기 시작
    await swipe(t);
    container(t).read(feedProvider.notifier).removeUser('u0');
    expect(api.cursors, [null, null]);
    api.gate!.complete();
    await t.pumpAndSettle();
    expect(deck(t), ['u1', 'u2']); // 방금 넘긴 u2는 뒤로
  });

  testWidgets('마지막 카드를 차단해도 이어 받는다', (t) async {
    await open(t, [
      [_person(0)],
    ]);
    api.pages = [
      [_person(1), _person(2)],
    ];
    container(t).read(feedProvider.notifier).removeUser('u0');
    await t.pumpAndSettle();
    expect(deck(t), ['u1', 'u2']);
  });

  testWidgets('받는 도중 필터를 바꾸면 옛 결과는 버린다', (t) async {
    await open(t, [people.take(2).toList()]);
    final old = api.gate = Completer<void>();
    await swipe(t);
    expect(api.cursors.length, 2);
    api
      ..gate = null
      ..pages = [
        [_person(7), _person(8), _person(9)],
      ];
    container(t).read(feedFilterProvider.notifier).selectCountry('JP');
    await t.pumpAndSettle();
    expect(deck(t), ['u7', 'u8', 'u9']);
    old.complete();
    await t.pumpAndSettle();
    expect(deck(t), ['u7', 'u8', 'u9']);
  });

  testWidgets('다시 받기에 실패하면 다음에 넘길 때 다시', (t) async {
    await open(t, [people.take(2).toList()]);
    api.offline = true;
    await swipe(t);
    expect(card(1), findsOneWidget); // 남은 카드는 그대로, 조용히
    api.offline = false;
    await swipe(t);
    expect(deck(t), ['u0', 'u1']);
  });

  for (final way in ['[다시 시도]', '탭에 돌아오기']) {
    testWidgets('카드가 없는데 실패하면 갇히지 않는다 — $way', (t) async {
      await open(t, [
        [_person(0)],
      ]);
      api.offline = true;
      await swipe(t);
      final l10n = L10n.of(t.element(find.byType(GardenScreen)));
      expect(find.text(l10n.gardenLoadFailed), findsOneWidget);
      expect(find.textContaining('ApiException'), findsNothing);
      api.offline = false;
      if (way == '[다시 시도]') {
        await t.tap(find.text(l10n.commonRetry));
      } else {
        unawaited(container(t).read(feedProvider.notifier).refreshIfStale());
      }
      await t.pumpAndSettle();
      expect(card(0), findsOneWidget);
    });
  }
}
