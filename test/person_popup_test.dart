import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/core/util/korean_wrap.dart';
import 'package:project_chat/shared/widgets/main_bottom_nav.dart';
import 'package:project_chat/shared/widgets/person_popup.dart';
import 'package:project_chat/shared/widgets/popup_parts.dart';

/// 얼굴 + 메시지 팝업(그래픽 소스 `팝업창` 네 폴더, 2026-12-16)의 공용 틀.
void main() {
  const jiu = PopupPerson(nickname: '김지우', age: 27, region: '한국, 서울');

  Future<void> pumpHost(
    WidgetTester t,
    Future<void> Function(BuildContext) open, {
    Size size = const Size(1080, 2640),
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(
      child: MaterialApp(
        home: Builder(
          builder: (c) => Scaffold(
            body: TextButton(onPressed: () => open(c), child: const Text('open')),
          ),
        ),
      ),
    ));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
  }

  Future<String?> compose(BuildContext c) => PersonPopup.compose(
        c,
        person: jiu,
        title: '친구 신청',
        body: '친구 신청과 함께 메세지를 보내보세요',
        hint: '메세지를 입력해 주세요 (선택)',
        sendLabel: '보내기',
        closeLabel: '나가기',
      );

  Future<bool?> incoming(BuildContext c, {String message = '안녕~ 반가워요'}) =>
      PersonPopup.incoming(
        c,
        person: jiu,
        title: '친구 수락',
        body: '김지우님이 친구 요청을 보냈습니다.',
        highlight: '김지우',
        message: message,
        acceptLabel: '수락',
        declineLabel: '거절',
      );

  testWidgets('쓴 글을 돌려주고, 남은 글자 수가 준다', (t) async {
    String? result;
    await pumpHost(t, (c) async => result = await compose(c));
    expect(find.text('100'), findsOneWidget);
    await t.enterText(find.byType(TextField), ' 안녕 ');
    await t.pump();
    expect(find.text('96'), findsOneWidget);
    await t.tap(find.text('보내기'));
    await t.pumpAndSettle();
    expect(result, '안녕');
  });

  testWidgets('비워도 보낼 수 있다(빈 글자) · 나가기는 null', (t) async {
    String? result = 'x';
    await pumpHost(t, (c) async => result = await compose(c));
    await t.tap(find.text('보내기'));
    await t.pumpAndSettle();
    expect(result, '');
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.tap(find.text('나가기'));
    await t.pumpAndSettle();
    expect(result, isNull);
  });

  testWidgets('수락 true · 거절 false · 바깥은 null(거절이 아니다)', (t) async {
    bool? result;
    await pumpHost(t, (c) async => result = await incoming(c));
    await t.tap(find.text('수락'));
    await t.pumpAndSettle();
    expect(result, isTrue);
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.tap(find.text('거절'));
    await t.pumpAndSettle();
    expect(result, isFalse);
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.tapAt(const Offset(5, 60));
    await t.pumpAndSettle();
    expect(result, isNull);
    // 뒤로 가기도 거절이 아니다.
    result = true;
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byKey(PersonPopup.cardKey), findsNothing);
    expect(result, isNull);
  });

  testWidgets('화면 한가운데의 카드', (t) async {
    await pumpHost(t, compose);
    final card = t.getRect(find.byKey(popupCardKey));
    expect(card.width * 2.625, closeTo(PopupCanvas.width * popupScale, 0.5));
    expect(card.center.dx * 2.625, closeTo(540, 1));
    expect(card.center.dy * 2.625, closeTo(1320, 1));
  });

  testWidgets('자판이 올라와도 검은 버튼이 자판 위에 있다', (t) async {
    await pumpHost(t, compose, size: const Size(1080, 2424));
    t.view.viewInsets = const FakeViewPadding(bottom: 880);
    await t.pumpAndSettle();
    final keyboardTop = (2424 - 880) / 2.625;
    expect(t.getRect(find.widgetWithText(PopupButton, '보내기')).bottom, lessThan(keyboardTop));
    expect(t.getRect(find.byKey(PersonPopup.cardKey)).top, greaterThanOrEqualTo(0));
    expect(t.takeException(), isNull);
  });

  testWidgets('낮은 화면 · 100자 메시지 · 긴 이름에서도 넘치지 않는다', (t) async {
    await pumpHost(t, (c) => incoming(c, message: '가' * 100), size: const Size(1080, 1920));
    expect(t.takeException(), isNull);
    expect(t.getRect(find.byKey(PersonPopup.cardKey)).top, greaterThanOrEqualTo(0));
  });

  test('낱말 안에만 이음 글자를 넣고, 띄어쓰기·일본어·영어는 그대로', () {
    final j = String.fromCharCode(0x2060);
    expect(keepKoreanWords('노래가 있나요?'), '노$j래$j가 있$j나$j요$j?');
    expect(keepKoreanWords('申請を送りました ok'), '申請を送りました ok');
  });

  testWidgets('주메뉴 N마크는 켰을 때만 [대화방] 아이콘 오른쪽 위에', (t) async {
    final mark = find.byWidgetPredicate((w) =>
        w is Image && w.image is AssetImage && (w.image as AssetImage).assetName.contains('icon_newmark'));
    Widget nav(bool on) => MaterialApp(
          home: Scaffold(bottomNavigationBar: MainBottomNav(selected: 0, onTap: (_) {}, chatMark: on)),
        );
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(nav(false));
    expect(mark, findsNothing);
    await t.pumpWidget(nav(true));
    // 시안 x 552 — 외곽선 왼쪽이 23, 앱은 가운데 맞춤이라 1px 안팎 다르다.
    expect(t.getTopLeft(mark).dx, closeTo(552, 4));
    final out = Platform.environment['POPUP_SHOT'];
    if (out == null) return;
    await t.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
    });
    await t.pumpAndSettle();
    await expectLater(find.byType(MainBottomNav), matchesGoldenFile(Uri.file('$out/nav.png')));
  });

  testWidgets('시안과 겹쳐 볼 그림을 뽑는다', (t) async {
    final out = Platform.environment['POPUP_SHOT'];
    if (out == null) return;
    final font = File(Platform.environment['POPUP_FONT']!).readAsBytesSync();
    await (FontLoader('kr')..addFont(Future.value(ByteData.sublistView(font)))).load();
    for (final (name, open) in [
      ('compose', (BuildContext c) async => compose(c)),
      ('incoming', (BuildContext c) async => incoming(c)),
      ('long', (BuildContext c) async => incoming(c, message: '가나다라마바사아자차' * 10)),
    ]) {
      t.view.physicalSize = const Size(1080, 2640);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(ProviderScope(
        key: ValueKey(name),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(fontFamily: 'kr'),
          home: Builder(builder: (c) => Scaffold(body: TextButton(onPressed: () => open(c), child: const Text('open')))),
        ),
      ));
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      await t.runAsync(() async {
        for (final e in find.byType(Image).evaluate()) {
          await precacheImage((e.widget as Image).image, e);
        }
      });
      await t.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile(Uri.file('$out/$name.png')));
    }
  });
}
