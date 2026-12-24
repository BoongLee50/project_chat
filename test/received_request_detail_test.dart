import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/app/theme/app_theme.dart';
import 'package:project_chat/core/network/server_image.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/features/auth/presentation/providers/session_provider.dart';
import 'package:project_chat/features/chat/data/models/chat_models.dart';
import 'package:project_chat/features/chat/presentation/screens/received_request_screen.dart';
import 'package:project_chat/features/chat/presentation/widgets/talk_art.dart';
import 'package:project_chat/features/garden/data/datasources/garden_api.dart';
import 'package:project_chat/features/postinfo/data/models/post_info.dart';
import 'package:project_chat/features/postinfo/presentation/providers/post_info_provider.dart';
import 'package:project_chat/features/profile/data/models/me_profile.dart';
import 'package:project_chat/l10n/app_localizations.dart';

/// 번역 — 원문 앞에 `번역:`을 붙여 돌려준다.
class _Garden implements GardenApi {
  @override
  Future<String> translateRequestMessage(String text, String target) async =>
      '번역:$text';

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Session extends SessionController {
  _Session(this.country);

  final String country;

  @override
  SessionState build() => SessionState(
    status: SessionStatus.authenticated,
    profile: MeProfile(id: 'me', nickname: '나', country: country),
  );
}

const _info = PostInfo(
  userId: 'u1',
  nickname: '강단비',
  age: 27,
  country: 'KR',
  regions: ['KR_SEOUL'],
  photoUrls: ['/files?key=a'],
  totalPhotos: 9,
  hasTodayPost: true,
);

/// [받은 신청] 상세 — 기획서 261215 6-2.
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

  Future<void> open(
    WidgetTester t, {
    String message = '달빛톡은 사용자의 개인정보 보호를 최우선',
    String lang = 'ko',
    String myCountry = 'JP',
    double height = 2640,
    PostInfo info = _info,
  }) async {
    t.view.physicalSize = Size(1080, height);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          gardenApiProvider.overrideWithValue(_Garden()),
          serverImageLoaderProvider.overrideWithValue(ServerImageLoader((_) async => throw StateError('no photo'))),
          sessionProvider.overrideWith(() => _Session(myCountry)),
          postInfoProvider.overrideWith((ref, id) async => info),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(lang),
          theme: AppTheme.darkFor(lang),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: ReceivedRequestScreen(
            request: ChatRequest(
              id: 'r1',
              fromUserId: 'u1',
              toUserId: 'me',
              message: message,
              status: 'PENDING',
              partnerNickname: '강단비',
              partnerAge: 27,
              partnerCountry: 'KR',
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Finder art(String path) => find.byWidgetPredicate(
    (w) =>
        w is Image &&
        w.image is AssetImage &&
        (w.image as AssetImage).assetName == path,
  );
  Rect rect(WidgetTester t, Finder f) {
    final r = t.getRect(f);
    return Rect.fromLTRB(
      r.left * 2.625,
      r.top * 2.625,
      r.right * 2.625,
      r.bottom * 2.625,
    );
  }

  Future<void> shot(WidgetTester t, String name) async {
    // 눈으로 볼 때: POPUP_SHOT=<폴더> flutter test --update-goldens …
    final dir = Platform.environment['POPUP_SHOT'];
    if (dir == null) return;
    await t.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        final image = (e.widget as Image).image;
        // 서버 사진은 시험에 없다 — 기다리면 끝나지 않는다.
        if (image is AssetImage) await precacheImage(image, e);
      }
    });
    await t.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(Uri.file('$dir/$name.png')),
    );
  }

  testWidgets('시안 자리 그대로(1080×2640)', (t) async {
    await open(t);
    await shot(t, 'detail_ko');
    void at(Finder f, double left, double top) {
      final r = rect(t, f);
      expect(r.left, closeTo(left, 2), reason: '$f left');
      expect(r.top, closeTo(top, 2), reason: '$f top');
    }

    at(art(RequestDetailArt.back), 65, 134);
    // 로고는 없다(수정사항 12-23 "타이틀 아이콘 제거").
    expect(
      art('assets/images/scene_profile/preview/title_appmains.png'),
      findsNothing,
    );
    at(art(RequestDetailArt.profile), 758, 137);
    at(art(RequestDetailArt.viewOriginal), 65, 1879);
    at(art(RequestDetailArt.refuse), 214, 2292);
    at(art(RequestDetailArt.accept), 668, 2292);
    expect(find.text('1/9'), findsOneWidget);
    expect(find.text('한국, 서울특별시'), findsOneWidget);
  });

  testWidgets('일본어 — 로고 없음 · [프로필]은 714에서 시작', (t) async {
    await open(t, lang: 'ja');
    await shot(t, 'detail_ja');
    expect(
      art('assets/images/scene_profile/preview/ja/title_appmains.png'),
      findsNothing,
    );
    final r = rect(
      t,
      art(
        'assets/images/scene_talk/application_received/ja/button_chatprofile.png',
      ),
    );
    expect(r.left, closeTo(714, 2));
    expect(r.top, closeTo(137, 2));
  });

  testWidgets('[원문] — 번역문이 기본, 누르면 원문, 다시 누르면 번역문', (t) async {
    await open(t, message: '반가워요');
    expect(find.text('번역:반가워요'), findsOneWidget);
    await t.tap(art(RequestDetailArt.viewOriginal));
    await t.pumpAndSettle();
    expect(find.text('반가워요'), findsOneWidget);
    await t.tap(art(RequestDetailArt.viewOriginal));
    await t.pumpAndSettle();
    expect(find.text('번역:반가워요'), findsOneWidget);
  });

  testWidgets('같은 나라면 [원문]이 없고, 글·버튼 자리는 그대로', (t) async {
    await open(t, message: '반가워요');
    final before = rect(t, find.text('번역:반가워요')).top;
    await open(t, message: '반가워요', myCountry: 'KR');
    expect(art(RequestDetailArt.viewOriginal), findsNothing);
    expect(rect(t, find.text('번역:반가워요')).top, closeTo(before, 1));
    expect(rect(t, art(RequestDetailArt.accept)).top, closeTo(2292, 2));
  });

  testWidgets('사진 없는 사람은 성별 얼굴 그림', (t) async {
    for (final (gender, face) in [
      ('FEMALE', 'assets/images/scene_popup/frame_face_area.png'),
      ('MALE', 'assets/images/scene_login/step1/button_male_unselect.png'),
    ]) {
      await open(
        t,
        info: PostInfo(
          userId: 'u1',
          nickname: '강단비',
          age: 27,
          gender: gender,
          country: 'KR',
          regions: const ['KR_SEOUL'],
          photoUrls: const [],
          totalPhotos: 0,
          hasTodayPost: false,
        ),
      );
      expect(art(face), findsOneWidget);
      await shot(t, 'detail_noface_$gender');
    }
  });

  testWidgets('한마디가 비면 [원문]도 없고, 버튼 자리는 그대로', (t) async {
    await open(t, message: '');
    expect(art(RequestDetailArt.viewOriginal), findsNothing);
    expect(rect(t, art(RequestDetailArt.accept)).top, closeTo(2292, 2));
    await shot(t, 'detail_empty');
  });

  for (final lang in ['ko', 'ja']) {
    for (final height in [1920.0, 2160.0, 2424.0]) {
      testWidgets('낮은 화면 · 긴 글이 넘치지 않는다($lang, $height)', (t) async {
        for (final (tag, message) in [
          ('long', '가나다라마 바사아자차' * 10),
          ('lines', List.filled(40, '가').join('\n')),
        ]) {
          await open(t, lang: lang, height: height, message: message);
          expect(t.takeException(), isNull);
          expect(
            rect(t, art(RequestDetailArt.accept)).bottom,
            lessThanOrEqualTo(height),
          );
          await shot(t, 'detail_${lang}_${height.toInt()}_$tag');
        }
      });
    }
  }
}
