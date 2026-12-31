import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/features/post/data/datasources/post_api.dart';
import 'package:project_chat/features/post/data/models/my_post.dart';
import 'package:project_chat/features/post/presentation/screens/post_album_screen.dart';
import 'package:project_chat/features/post/presentation/widgets/post_album_art.dart';
import 'package:project_chat/l10n/app_localizations.dart';
import 'package:project_chat/shared/widgets/authed_image.dart';

MyPost _post(int count) => MyPost.fromJson({
  'maxPhotos': 9,
  'publicPhotos': 2,
  'replaceRemaining': 3,
  'mainPhotoId': 'p0',
  'photos': [
    for (var i = 0; i < count; i++) {'id': 'p$i', 'url': '/files?key=p$i'},
  ],
});

class _Api implements PostApi {
  final saved = <List<Map<String, String>>>[];

  @override
  Future<MyPost> myPost() async => _post(4);

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #saveAlbum) {
      saved.add(
        (invocation.positionalArguments.first as List)
            .map((e) => Map<String, String>.from(e as Map))
            .toList(),
      );
      return Future<void>.value();
    }
    return super.noSuchMethod(invocation);
  }
}

/// [포스트 앨범 관리] — 9칸에서 사진을 꾹 눌러 끌어 옮기기(수정사항 20261231).
///
/// ⚠️ 끄는 동안 손끝의 사진(`album-lifted`)이 하나 더 생긴다 — 칸의 사진은 그것을 빼고 찾는다.
void main() {
  late _Api api;
  late List<Object?> vibrations;

  Future<void> open(WidgetTester tester, {int count = 4}) async {
    api = _Api();
    vibrations = [];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          vibrations.add(call.arguments);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    tester.view.physicalSize = const Size(1080, 2424);
    tester.view.devicePixelRatio = 2.625;
    // 폰과 같은 흔들림 허용값(8dp) — 넣지 않으면 시험만 18dp로 너그럽다.
    tester.view.gestureSettings = const ui.GestureSettings(
      physicalTouchSlop: 21,
    );
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [postApiProvider.overrideWithValue(api)],
        child: MaterialApp(
          locale: const Locale('ko'),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () =>
                    Navigator.of(context).push(PostAlbumScreen.route(_post(count))),
                child: const Text('열기'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
  }

  final lifted = find.byKey(const ValueKey('album-lifted'));
  final hole = find.byKey(const ValueKey('album-hole'));

  Finder asset(String path) => find.byWidgetPredicate(
    (w) =>
        w is Image &&
        w.image is AssetImage &&
        (w.image as AssetImage).assetName == path,
  );

  /// 칸 i의 가운데 — 빈 칸이든 사진이든 자리는 고정이다. 1번 칸(TOP)과 2·4번째 칸 사이 거리로 잰다.
  Offset cell(WidgetTester tester, int i) {
    final grid = tester.getRect(
      find.ancestor(of: asset(PostAlbumArt.topTag), matching: find.byType(Stack)).first,
    );
    final k = grid.width / (PostAlbumArt.cellSize.width * 3 + PostAlbumArt.gapX * 2);
    return grid.topLeft +
        Offset(
              (i % 3) * (PostAlbumArt.cellSize.width + PostAlbumArt.gapX) +
                  PostAlbumArt.cellSize.width / 2,
              (i ~/ 3) * (PostAlbumArt.cellSize.height + PostAlbumArt.gapY) +
                  PostAlbumArt.cellSize.height / 2,
            ) *
            k;
  }

  /// 지금 화면에 놓인 순서 — 칸의 사진을 자리(위→아래, 왼→오른쪽)로 줄 세운다.
  List<String> order(WidgetTester tester) {
    final photos = [
      for (final e in find.byType(AuthedImage).evaluate())
        if (find
            .descendant(of: lifted, matching: find.byWidget(e.widget))
            .evaluate()
            .isEmpty)
          (
            (e.widget as AuthedImage).url.split('=').last,
            tester.getCenter(find.byWidget(e.widget)),
          ),
    ];
    photos.sort((a, b) {
      final row = a.$2.dy.round().compareTo(b.$2.dy.round());
      return row != 0 ? row : a.$2.dx.compareTo(b.$2.dx);
    });
    return [for (final p in photos) p.$1];
  }

  /// [from] 칸을 [hold]만큼 누른 뒤 [to]까지 여러 걸음으로 끈다. 아직 놓지 않는다.
  Future<TestGesture> drag(
    WidgetTester tester,
    Offset from,
    Offset to, {
    Duration hold = const Duration(milliseconds: 250),
    Offset wobble = Offset.zero,
  }) async {
    final g = await tester.startGesture(from);
    if (wobble != Offset.zero) {
      await tester.pump(const Duration(milliseconds: 50));
      await g.moveBy(wobble);
      await tester.pump(hold - const Duration(milliseconds: 50));
    } else {
      await tester.pump(hold);
    }
    final here = from + wobble;
    for (var i = 1; i <= 5; i++) {
      await g.moveTo(Offset.lerp(here, to, i / 5)!);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pump(const Duration(milliseconds: 400));
    return g;
  }

  Future<void> drop(WidgetTester tester, TestGesture g) async {
    await g.up();
    await tester.pumpAndSettle();
  }

  testWidgets('짧게(0.25초) 눌러도 집힌다 — 커지고, 진동하고, 다른 사진이 비켜 준다', (tester) async {
    await open(tester);
    final first = cell(tester, 0);
    final small = tester.getSize(find.byType(AuthedImage).first);

    final g = await tester.startGesture(first);
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 200));
    expect(lifted, findsOneWidget);
    expect(vibrations, [null], reason: '안드로이드의 길게 누르기 진동');
    final big = tester.getRect(
      find.descendant(of: lifted, matching: find.byType(AuthedImage)),
    );
    expect(big.width, closeTo(small.width * 1.1, 0.5));
    expect(hole, findsOneWidget);

    // 셋째 칸으로 — 2·3번째 사진이 한 칸씩 당겨지고 셋째 칸이 빈다. 아직 놓지 않았다.
    await g.moveTo(cell(tester, 2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.getCenter(hole), within(distance: 1, from: cell(tester, 2)));
    expect(order(tester), ['p1', 'p2', 'p3']);
    // TOP 표는 사진을 따라가지 않고 1번 칸에 그대로.
    final tag = tester.getRect(asset(PostAlbumArt.topTag));
    expect(tag.center.dx, lessThan(cell(tester, 0).dx + 1));

    await drop(tester, g);
    expect(lifted, findsNothing);
    expect(hole, findsNothing);
    expect(order(tester), ['p1', 'p2', 'p0', 'p3']);
    expect(tester.getRect(asset(PostAlbumArt.topTag)), tag);
    expect(asset(PostAlbumArt.lock), findsNWidgets(2));
  });

  testWidgets('누르는 동안 손끝이 20dp 흔들려도 집힌다', (tester) async {
    await open(tester);
    final g = await drag(
      tester,
      cell(tester, 0),
      cell(tester, 1),
      wobble: const Offset(16, 12),
    );
    await drop(tester, g);
    expect(order(tester), ['p1', 'p0', 'p2', 'p3']);
  });

  testWidgets('뒤에서 앞으로 — 마지막 사진을 TOP 칸에', (tester) async {
    await open(tester);
    await drop(tester, await drag(tester, cell(tester, 3), cell(tester, 0)));
    expect(order(tester), ['p3', 'p0', 'p1', 'p2']);
  });

  testWidgets('사진이 없는 칸에 놓으면 맨 뒤로', (tester) async {
    await open(tester);
    await drop(tester, await drag(tester, cell(tester, 0), cell(tester, 8)));
    expect(order(tester), ['p1', 'p2', 'p3', 'p0']);
  });

  testWidgets('다른 칸을 지나 격자 밖에 놓으면 제자리로', (tester) async {
    await open(tester);
    final g = await drag(tester, cell(tester, 0), cell(tester, 2));
    await g.moveTo(cell(tester, 1) - const Offset(0, 220));
    await tester.pump(const Duration(milliseconds: 400));
    await drop(tester, g);
    expect(order(tester), ['p0', 'p1', 'p2', 'p3']);
  });

  testWidgets('톡 누르기는 바꾸기 — 조금 느리게(0.35초) 눌러도', (tester) async {
    await open(tester);
    for (final ms in [80, 350]) {
      final g = await tester.startGesture(cell(tester, 1));
      await tester.pump(Duration(milliseconds: ms));
      await drop(tester, g);
      expect(find.text('포스트 앨범 사진 교체'), findsOneWidget, reason: '$ms');
      await tester.tapAt(const Offset(200, 40)); // 창 밖
      await tester.pumpAndSettle();
      expect(find.text('포스트 앨범 사진 교체'), findsNothing);
    }
    expect(order(tester), ['p0', 'p1', 'p2', 'p3']);
  });

  testWidgets('집었다가 그 자리에 오래 있다 놓으면 아무 일도 없다', (tester) async {
    await open(tester);
    final g = await tester.startGesture(cell(tester, 1));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 600));
    await drop(tester, g);
    expect(find.text('포스트 앨범 사진 교체'), findsNothing);
    expect(order(tester), ['p0', 'p1', 'p2', 'p3']);
  });

  testWidgets('X는 느리게 눌러도 지우기다 — 사진이 집히지 않는다', (tester) async {
    await open(tester);
    final g = await tester.startGesture(
      tester.getCenter(asset(PostAlbumArt.remove).at(1)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(lifted, findsNothing);
    await drop(tester, g);
    expect(find.text('사진 삭제'), findsOneWidget);
    await tester.tap(find.text('네'));
    await tester.pumpAndSettle();
    expect(order(tester), ['p0', 'p2', 'p3']);
  });

  testWidgets('끈 뒤 [등록하기] — 새 순서를 보낸다', (tester) async {
    await open(tester);
    await drop(tester, await drag(tester, cell(tester, 3), cell(tester, 0)));
    expect(api.saved, isEmpty, reason: '[등록하기]를 눌러야 저장된다');
    await tester.tap(find.text('등록하기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('네'));
    await tester.pumpAndSettle();
    expect(api.saved.single, [
      {'photoId': 'p3'},
      {'photoId': 'p0'},
      {'photoId': 'p1'},
      {'photoId': 'p2'},
    ]);
  });

  testWidgets('순서만 바꾸고 뒤로 가면 등록할지 묻는다 — [네]면 저장', (tester) async {
    await open(tester);
    await drop(tester, await drag(tester, cell(tester, 0), cell(tester, 1)));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('앨범 등록'), findsOneWidget);
    await tester.tap(find.text('네'));
    await tester.pumpAndSettle();
    expect(api.saved.single.map((e) => e['photoId']), ['p1', 'p0', 'p2', 'p3']);
  });

  testWidgets('나갈 때 묻는 팝업의 바깥을 누르거나 뒤로 가면 바꾼 순서 그대로 화면에 남는다', (tester) async {
    await open(tester);
    await drop(tester, await drag(tester, cell(tester, 0), cell(tester, 1)));
    for (final dismiss in [
      () => tester.tapAt(const Offset(200, 40)),
      () => tester.binding.handlePopRoute(),
    ]) {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('앨범 등록'), findsOneWidget);
      await dismiss();
      await tester.pumpAndSettle();
      expect(find.text('앨범 등록'), findsNothing);
      expect(find.byType(PostAlbumScreen), findsOneWidget);
      expect(order(tester), ['p1', 'p0', 'p2', 'p3']);
    }
    expect(api.saved, isEmpty);
  });

  testWidgets('나갈 때 [아니요]면 저장하지 않고 나간다', (tester) async {
    await open(tester);
    await drop(tester, await drag(tester, cell(tester, 0), cell(tester, 1)));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('아니요'));
    await tester.pumpAndSettle();
    expect(find.byType(PostAlbumScreen), findsNothing);
    expect(api.saved, isEmpty);
  });

  testWidgets('옮겼다가 원래대로 되돌리면 묻지 않고 나간다', (tester) async {
    await open(tester);
    await drop(tester, await drag(tester, cell(tester, 0), cell(tester, 1)));
    await drop(tester, await drag(tester, cell(tester, 1), cell(tester, 0)));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('앨범 등록'), findsNothing);
    expect(find.byType(PostAlbumScreen), findsNothing);
  });
}
