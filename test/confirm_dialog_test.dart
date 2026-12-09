import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/l10n/app_localizations.dart';
import 'package:project_chat/shared/widgets/confirm_dialog.dart';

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

  testWidgets('카드 크기 — 보통 942×1059 고정, 제목 없는 [확인]만 942×602', (t) async {
    Size card() => t.getSize(find.byKey(ConfirmDialog.cardKey));
    Future<void> close() async {
      Navigator.of(t.element(find.byKey(ConfirmDialog.cardKey))).pop();
      await t.pumpAndSettle();
    }

    await pumpHost(t, 'ko', (c) => ConfirmDialog.show(c, 'q', title: 't'));
    final full = card();
    expect(full.width / full.height, closeTo(942 / 1059, 0.01));
    await close();
    await pumpHost(t, 'ko', (c) => ConfirmDialog.show(c, 'q'));
    expect(card(), full); // 제목이 없어도 두 버튼이면 그대로
    await close();
    await pumpHost(t, 'ko', (c) => ConfirmDialog.alert(c, 'x', title: 't'));
    expect(card(), full); // 제목이 있는 한 버튼도 그대로
    await close();
    await pumpHost(t, 'ko', (c) => ConfirmDialog.alert(c, '닉네임은 2자 이상 10자\n미만으로 등록할 수 있어요'));
    final short = card();
    expect(short.width, full.width);
    expect(short.height / full.height, closeTo(602 / 1059, 0.01));
    expect(t.takeException(), isNull);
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
