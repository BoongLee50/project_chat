import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/app/theme/app_theme.dart';
import 'package:project_chat/features/chat/presentation/widgets/talk_cell.dart';
import 'package:project_chat/l10n/app_localizations.dart';

/// 빈 목록 안내 글 — 수정사항 12-21 `<대화방> <친구>`(두 화면이 [CellEmpty] 하나를 쓴다).
void main() {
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

  final messages = <String, String Function(L10n)>{
    'rooms': (l) => l.chatRoomsEmpty,
    'requests': (l) => l.chatRequestsEmpty,
    'friends': (l) => '${l.friendsEmpty}\n${l.friendsEmptyHint}',
    'friend_requests': (l) => l.friendsRequestsEmpty,
    'friends_failed': (l) => l.friendsLoadFailed,
  };

  for (final lang in ['ko', 'ja']) {
    for (final e in messages.entries) {
      testWidgets('글자 30%↑ · 줄 간격 20%↑ · 좌우 70px($lang, ${e.key})', (t) async {
        t.view.physicalSize = const Size(1080, 1400);
        t.view.devicePixelRatio = 2.625;
        addTearDown(t.view.reset);
        await t.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: Locale(lang),
            theme: AppTheme.darkFor(lang),
            localizationsDelegates: L10n.localizationsDelegates,
            supportedLocales: L10n.supportedLocales,
            home: Scaffold(
              body: Builder(
                builder: (context) =>
                    CellEmpty(message: e.value(L10n.of(context))),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);

        final text = find.descendant(
          of: find.byType(CellEmpty),
          matching: find.byType(Text),
        );
        final style = t.widget<Text>(text).style!;
        expect(style.fontSize, closeTo(18.2, 0.01));
        expect(style.height, closeTo(1.8, 0.01));
        final r = t.getRect(text);
        expect(r.left * 2.625, greaterThanOrEqualTo(69.5));
        expect(r.right * 2.625, lessThanOrEqualTo(1010.5));

        // 눈으로 볼 때: POPUP_SHOT=<폴더> flutter test --update-goldens …
        final dir = Platform.environment['POPUP_SHOT'];
        if (dir != null) {
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(Uri.file('$dir/empty_${lang}_${e.key}.png')),
          );
        }
      });
    }
  }
}
