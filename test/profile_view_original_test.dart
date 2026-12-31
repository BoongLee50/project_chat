import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/app/theme/app_theme.dart';
import 'package:project_chat/features/chat/presentation/widgets/talk_art.dart';
import 'package:project_chat/features/profile/presentation/widgets/profile_preview_view.dart';
import 'package:project_chat/l10n/app_localizations.dart';
import 'package:project_chat/shared/widgets/design_canvas.dart';

/// 상대 프로필의 [원문] — 왼쪽, 받은 신청 상세와 같은 그림(수정사항 20261231).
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

  const intro = '안녕하세요. 사진 찍는 걸 좋아해요.';

  Future<void> open(WidgetTester t, String lang, {required bool show}) async {
    t.view.physicalSize = const Size(1080, 2640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(lang),
          theme: AppTheme.darkFor(lang),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: Scaffold(
            body: ProfilePreviewView(
              showViewOriginal: show,
              data: const ProfilePreviewData(
                nickname: '사쿠라',
                gender: 'FEMALE',
                age: 25,
                country: 'JP',
                intro: intro,
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final dir = Platform.environment['POPUP_SHOT'];
    if (dir == null || !show) return;
    await t.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
    });
    await t.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(Uri.file('$dir/original_$lang.png')),
    );
  }

  final original = find.byWidgetPredicate(
    (w) => w is ArtImage && w.asset == RequestDetailArt.viewOriginal,
  );

  for (final lang in ['ko', 'ja']) {
    testWidgets('[원문]은 자기소개 위 왼쪽, 글과 같은 선($lang)', (t) async {
      await open(t, lang, show: true);
      final button = t.getRect(original);
      final text = t.getRect(find.text(intro));
      expect(button.size, RequestDetailArt.viewOriginalSize);
      expect(button.left, ProfilePreviewView.introLeft);
      expect(text.left, button.left);
      expect(button.bottom, lessThanOrEqualTo(text.top));

      await open(t, lang, show: false);
      expect(original, findsNothing);
      expect(find.text(intro), findsOneWidget);
    });
  }
}
