import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/app/theme/app_theme.dart';
import 'package:project_chat/core/network/server_image.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/features/profile/presentation/widgets/profile_preview_view.dart';
import 'package:project_chat/l10n/app_localizations.dart';

/// [미리보기] · 남의 [프로필 보기] 머리 줄 로고 — 시안 2026-12-24(한 394,140 / 일 293,140).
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

  Future<void> check(
    WidgetTester t,
    String lang,
    String asset,
    Rect want,
  ) async {
    t.view.physicalSize = const Size(1080, 2640);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [serverImageLoaderProvider.overrideWithValue(ServerImageLoader((_) async => throw StateError('no photo')))],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(lang),
          theme: AppTheme.darkFor(lang),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: const Scaffold(
            body: ProfilePreviewView(
              data: ProfilePreviewData(
                nickname: '강단비',
                age: 27,
                country: 'KR',
                online: true,
                intro: '달빛톡은 사용자의 개인정보 보호를 최우선',
                regions: ['KR_SEOUL'],
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();

    final logo = find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == asset,
    );
    final r = t.getRect(logo);
    expect(r.left * 2.625, closeTo(want.left, 1));
    expect(r.top * 2.625, closeTo(want.top, 1));
    expect(r.width * 2.625, closeTo(want.width, 1));
    expect(r.height * 2.625, closeTo(want.height, 1));

    // 눈으로 볼 때: POPUP_SHOT=<폴더> flutter test --update-goldens …
    final dir = Platform.environment['POPUP_SHOT'];
    if (dir == null) return;
    await t.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
    });
    await t.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(Uri.file('$dir/preview_$lang.png')),
    );
  }

  const dir = 'assets/images/scene_profile/preview';

  testWidgets('한국어 로고 394,140', (t) async {
    await check(
      t,
      'ko',
      '$dir/title_appmains.png',
      const Rect.fromLTWH(394, 140, 371, 95),
    );
  });

  testWidgets('일본어 로고 293,140', (t) async {
    await check(
      t,
      'ja',
      '$dir/ja/title_appmains.png',
      const Rect.fromLTWH(293, 140, 521, 94),
    );
  });
}
