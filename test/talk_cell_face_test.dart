import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/app/theme/app_theme.dart';
import 'package:project_chat/features/chat/presentation/widgets/talk_cell.dart';
import 'package:project_chat/l10n/app_localizations.dart';

/// 사진 없는 사람의 셀 — 신청 팝업과 같은 얼굴 그림(기획 답 2026-12-24).
/// 대화 목록 · 받은 신청이 이 카드 하나를 쓴다.
void main() {
  setUpAll(() async {
    final bytes = File('assets/fonts/NotoSansKR.ttf').readAsBytesSync();
    await (FontLoader(
      'AppKo',
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  });

  testWidgets('사진이 없으면 성별 얼굴 그림', (t) async {
    t.view.physicalSize = const Size(1080, 760);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    TalkCell cell(String? gender, String name) => TalkCell(
      photoUrl: null,
      gender: gender,
      nickname: name,
      age: 27,
      online: true,
      unconfirmed: true,
      at: DateTime.now().subtract(const Duration(minutes: 5)),
      unreadText: '안녕하세요! 프로필 보고 연락드려요. 이야기 나눠요 우리',
      onTap: () {},
    );
    await t.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('ko'),
        theme: AppTheme.darkFor('ko'),
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        home: Scaffold(
          body: CellGrid(
            itemCount: 2,
            onNearEnd: () {},
            itemBuilder: (_, i) =>
                i == 0 ? cell('FEMALE', '강단비') : cell('MALE', '이도윤'),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    Finder art(String path) => find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == path,
    );
    expect(
      art('assets/images/scene_popup/frame_face_area.png'),
      findsOneWidget,
    );
    expect(
      art('assets/images/scene_login/step1/button_male_unselect.png'),
      findsOneWidget,
    );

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
      matchesGoldenFile(Uri.file('$dir/cell_face.png')),
    );
  });
}
