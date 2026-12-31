import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/l10n/app_localizations.dart';
import 'package:project_chat/shared/widgets/confirm_dialog.dart';
import 'package:project_chat/shared/widgets/popup_parts.dart';

/// 공용 확인 팝업(그래픽 소스 `팝업창`, 2026-11-28) — [네]/[아니요] 두 버튼 · [확인] 한 버튼 · 한·일 문구.
void main() {
  Future<void> pumpHost(WidgetTester t, String lang, Future<void> Function(BuildContext) open) async {
    // 폰 크기(1080×2400, 배율 2.625) — 기본 시험 창(800×600)은 폰보다 낮다.
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      locale: Locale(lang),
      localizationsDelegates: L10n.localizationsDelegates,
      supportedLocales: L10n.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(child: TextButton(onPressed: () => open(context), child: const Text('open'))),
        ),
      ),
    ));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
  }

  testWidgets('[네]를 누르면 true — 한국어 버튼은 네·아니요', (t) async {
    bool? result;
    await pumpHost(t, 'ko', (c) async => result = await ConfirmDialog.show(c, '사진을 삭제하시겠어요?', title: '사진 삭제'));
    expect(find.text('사진 삭제'), findsOneWidget);
    expect(find.text('아니요'), findsOneWidget);
    await t.tap(find.text('네'));
    await t.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('[아니요]면 false', (t) async {
    bool? result;
    await pumpHost(t, 'ko', (c) async => result = await ConfirmDialog.show(c, 'q'));
    await t.tap(find.text('아니요'));
    await t.pumpAndSettle();
    expect(result, isFalse);
  });

  testWidgets('바깥을 누르면 false', (t) async {
    bool? result;
    await pumpHost(t, 'ko', (c) async => result = await ConfirmDialog.show(c, 'q'));
    await t.tapAt(const Offset(5, 5));
    await t.pumpAndSettle();
    expect(result, isFalse);
  });

  testWidgets('일본어 버튼은 はい·いいえ', (t) async {
    await pumpHost(t, 'ja', (c) => ConfirmDialog.show(c, 'q'));
    expect(find.text('はい'), findsOneWidget);
    expect(find.text('いいえ'), findsOneWidget);
  });

  testWidgets('버튼 이름을 바꿔 넣을 수 있다', (t) async {
    await pumpHost(t, 'ko', (c) => ConfirmDialog.show(c, 'q', yesLabel: '삭제', noLabel: '취소'));
    expect(find.text('삭제'), findsOneWidget);
    expect(find.text('취소'), findsOneWidget);
  });

  testWidgets('alert는 [확인] 한 버튼 — 누르면 닫힌다', (t) async {
    var closed = false;
    await pumpHost(t, 'ko', (c) async {
      await ConfirmDialog.alert(c, '사진이 삭제되었어요.');
      closed = true;
    });
    expect(find.text('확인'), findsOneWidget);
    expect(find.text('아니요'), findsNothing);
    await t.tap(find.text('확인'));
    await t.pumpAndSettle();
    expect(closed, isTrue);
  });

  group('notice(안내 메시지)', () {
    final card = find.byKey(ConfirmDialog.cardKey);

    testWidgets('떠 있는 동안 또 부르면 쌓지 않고 글만 바꾼다 — 닫으면 다시 뜬다', (t) async {
      late BuildContext host;
      var closed = 0;
      await pumpHost(t, 'ja', (c) async {
        host = c;
        await ConfirmDialog.notice(c, 'A');
        closed++;
      });
      expect(find.text('A'), findsOneWidget);
      ConfirmDialog.notice(host, 'B');
      await t.pumpAndSettle();
      expect(card, findsOneWidget);
      expect(find.text('A'), findsNothing);
      expect(find.text('B'), findsOneWidget);
      await t.tap(find.text('確認'));
      await t.pumpAndSettle();
      expect(card, findsNothing);
      expect(closed, 1);
      ConfirmDialog.notice(host, 'C');
      await t.pumpAndSettle();
      expect(find.text('C'), findsOneWidget);
      await t.tapAt(const Offset(5, 5)); // 바깥을 눌러도 닫힌다
      await t.pumpAndSettle();
      expect(card, findsNothing);
    });

    testWidgets('화면이 통째로 갈려 사라져도 다음 안내가 뜬다', (t) async {
      await pumpHost(t, 'ja', (c) => ConfirmDialog.notice(c, 'A'));
      expect(card, findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await pumpHost(t, 'ja', (c) => ConfirmDialog.notice(c, 'B'));
      expect(find.text('B'), findsOneWidget);
    });

    testWidgets('화면을 닫은 뒤 그 아래 화면 위에 띄운다', (t) async {
      late BuildContext host;
      await pumpHost(t, 'ja', (c) async {
        host = c;
        await Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => const Text('second')));
      });
      final navigator = Navigator.of(host)..pop();
      ConfirmDialog.notice(navigator.context, 'done');
      await t.pumpAndSettle();
      expect(find.text('second'), findsNothing);
      expect(find.text('done'), findsOneWidget);
    });
  });

  testWidgets('창이 낮아도 넘치지 않는다(통째로 줄어든다)', (t) async {
    t.view.physicalSize = const Size(800, 600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      localizationsDelegates: L10n.localizationsDelegates,
      supportedLocales: L10n.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => ConfirmDialog.show(context, '두 줄로 된\n메시지', title: '제목'),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.text('제목'), findsOneWidget);
  });

  // 수정사항 20261231: 다시 가운데로.
  testWidgets('화면 한가운데의 카드 — 높이는 글을 따라간다', (t) async {
    Rect sheet() => t.getRect(find.byKey(popupCardKey));
    final screen = const Size(1080, 2400) / 2.625;
    await pumpHost(t, 'ko', (c) => ConfirmDialog.alert(c, 'x'));
    final short = sheet();
    expect(short.width * 2.625, closeTo(PopupCanvas.width * popupScale, 0.5));
    expect((short.center - screen.center(Offset.zero)).distance, lessThan(0.5));
    await t.tap(find.text('확인'));
    await t.pumpAndSettle();
    await pumpHost(t, 'ko', (c) => ConfirmDialog.show(c, '한 줄\n두 줄\n세 줄', title: 't'));
    expect(sheet().height, greaterThan(short.height));
    expect((sheet().center - screen.center(Offset.zero)).distance, lessThan(0.5));
    expect(t.takeException(), isNull);
  });

  testWidgets('가운데에서 펼쳐지고, 닫을 때 작아지며 사라진다', (t) async {
    await pumpHost(t, 'ko', (c) => ConfirmDialog.show(c, 'q', title: 't'));
    final card = find.byKey(popupCardKey);
    final full = t.getRect(card);
    await t.tap(find.text('네'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 120));
    final closing = t.getRect(card);
    expect(closing.width, lessThan(full.width * 0.95));
    expect((closing.center - full.center).distance, lessThan(0.5));
    await t.pumpAndSettle();
    expect(card, findsNothing);

    await t.tap(find.text('open'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 40));
    final opening = t.getRect(card);
    expect(opening.width, lessThan(full.width * 0.95));
    expect((opening.center - full.center).distance, lessThan(0.5));
    await t.pumpAndSettle();
    expect(t.getRect(card), full);
  });

  testWidgets('자판이 떠 있으면 남은 자리의 가운데', (t) async {
    await pumpHost(t, 'ko', (c) => ConfirmDialog.show(c, 'q', title: 't'));
    t.view.viewInsets = const FakeViewPadding(bottom: 880);
    addTearDown(t.view.resetViewInsets);
    await t.pumpAndSettle();
    final card = t.getRect(find.byKey(popupCardKey));
    expect(card.bottom, lessThan((2400 - 880) / 2.625));
    expect(card.top, greaterThan(0));
  });

  testWidgets('본문이 길어도 넘치지 않는다(글만 줄어든다)', (t) async {
    await pumpHost(t, 'ja', (c) => ConfirmDialog.show(c, List.filled(12, '長いメッセージです').join('\n'), title: 'タイトル'));
    expect(t.takeException(), isNull);
    expect(find.text('はい'), findsOneWidget);
  });

  testWidgets('alert 일본어는 確認', (t) async {
    await pumpHost(t, 'ja', (c) => ConfirmDialog.alert(c, 'x'));
    expect(find.text('確認'), findsOneWidget);
  });
}
