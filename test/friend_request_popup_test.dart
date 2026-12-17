import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/app/theme/app_theme.dart';
import 'package:project_chat/features/friend/presentation/widgets/friend_request_dialog.dart';
import 'package:project_chat/features/postinfo/data/models/post_info.dart';
import 'package:project_chat/l10n/app_localizations.dart';

PostInfo _info({String? message}) => PostInfo(
  userId: 'u1',
  nickname: '김지우',
  age: 27,
  gender: 'FEMALE',
  regions: const ['KR_SEOUL'],
  friendRequestMessage: message,
);

/// [친구 신청] · [친구 수락] 팝업(기획서 261215 5-1).
void main() {
  // 글자 폭을 재는 시험이 있어 앱이 쓰는 진짜 글꼴을 올린다.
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

  Future<void> open(
    WidgetTester t,
    Future<void> Function(BuildContext) show, {
    Locale locale = const Locale('ko'),
  }) async {
    t.view.physicalSize = const Size(1080, 2640);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        locale: locale,
        theme: AppTheme.darkFor(locale.languageCode),
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        home: Builder(
          builder: (c) => Scaffold(
            body: TextButton(onPressed: () => show(c), child: const Text('open')),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
  }

  testWidgets('친구 신청 — 비워도 보내고(빈 글자), 나가기는 null', (t) async {
    String? result = 'x';
    Future<void> show(BuildContext c) async =>
        result = await showFriendRequestDialog(c, info: _info());
    await open(t, show);
    expect(find.text('김지우 27'), findsOneWidget);
    expect(find.text('메시지를 입력해 주세요 (선택)'), findsOneWidget);
    // 제목과 버튼이 같은 글 — 버튼은 아래쪽.
    await t.tap(find.text('친구 신청').last);
    await t.pumpAndSettle();
    expect(result, '');
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.tap(find.text('나가기'));
    await t.pumpAndSettle();
    expect(result, isNull);
  });

  testWidgets('친구 수락 — 한마디가 보이고 수락 true · 거절 false · 바깥 null', (t) async {
    bool? result;
    Future<void> show(BuildContext c) async => result =
        await showIncomingFriendRequestDialog(c, info: _info(message: '안녕~ 반가워요'));
    await open(t, show);
    expect(find.text('안녕~ 반가워요'), findsOneWidget);
    await t.tap(find.text('친구 수락').last);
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
  });

  for (final lang in ['ko', 'ja']) {
    testWidgets('안내 글이 잘리지 않는다 · 한마디가 없어도 뜬다($lang)', (t) async {
      for (final show in <Future<void> Function(BuildContext)>[
        (c) => showFriendRequestDialog(c, info: _info()),
        (c) => showIncomingFriendRequestDialog(c, info: _info()),
      ]) {
        await open(t, show, locale: Locale(lang));
        for (final p in t.renderObjectList<RenderParagraph>(find.byType(RichText))) {
          expect(p.didExceedMaxLines, isFalse, reason: p.text.toPlainText());
        }
        // 눈으로 볼 때: POPUP_SHOT=<폴더> flutter test --update-goldens …
        final shot = Platform.environment['POPUP_SHOT'];
        if (shot != null) {
          final name = find.text(lang == 'ko' ? '나가기' : '閉じる').evaluate().isEmpty
              ? 'accept'
              : 'request';
          await t.runAsync(() async {
            for (final e in find.byType(Image).evaluate()) {
              await precacheImage((e.widget as Image).image, e);
            }
          });
          await t.pumpAndSettle();
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(Uri.file('$shot/friend_${name}_$lang.png')),
          );
        }
        expect(t.takeException(), isNull);
        await t.tapAt(const Offset(5, 60));
        await t.pumpAndSettle();
      }
    });
  }
}
