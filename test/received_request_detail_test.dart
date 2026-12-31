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
import 'package:project_chat/features/garden/presentation/widgets/photo_lock.dart';
import 'package:project_chat/features/postinfo/data/models/post_info.dart';
import 'package:project_chat/features/postinfo/presentation/providers/post_info_provider.dart';
import 'package:project_chat/features/profile/data/models/me_profile.dart';
import 'package:project_chat/features/profile/presentation/widgets/profile_preview_view.dart';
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
    FakeViewPadding padding = FakeViewPadding.zero,
  }) async {
    t.view.physicalSize = Size(1080, height);
    t.view.padding = padding;
    t.view.viewPadding = padding;
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          gardenApiProvider.overrideWithValue(_Garden()),
          serverImageLoaderProvider.overrideWithValue(
            ServerImageLoader((_) async => throw StateError('no photo')),
          ),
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

  // 수정사항 20261231 — 프로필의 자기소개와 같은 크기(57.6). 신청 한마디 최대(100자)에서도 줄지 않는다.
  for (final (lang, message) in [
    ('ko', '가나다라 마바사아자 ' * 9),
    ('ko', '가' * 97),
    ('ja', '夜の散歩が好きです。' * 9),
    ('ja', '月' * 97),
  ]) {
    for (final height in [1920.0, 2160.0, 2424.0, 2640.0]) {
      testWidgets('100자도 프로필 글 크기 그대로($lang, ${message[0]}, $height)', (
        t,
      ) async {
        // 상태바 24dp · 아래 버튼 줄 48dp — 가장 좁은 경우.
        await open(
          t,
          lang: lang,
          height: height,
          message: message,
          padding: const FakeViewPadding(top: 63, bottom: 126),
        );
        final text = find.text('번역:$message');
        expect('번역:$message'.runes.length, inInclusiveRange(93, 102));
        final style = t.widget<Text>(text).style!;
        expect(style, ProfilePreviewView.introStyle(1080 / 2.625 / 1080));
        expect(style.fontSize! * 2.625, closeTo(57.6, 0.1));
        // 화면에 그려진 폭이 글 칸 폭 그대로면 FittedBox가 줄이지 않은 것이다.
        final box = find.ancestor(of: text, matching: find.byType(FittedBox));
        final inner = find.descendant(of: box, matching: find.byType(SizedBox));
        expect(rect(t, inner.first).width, closeTo(950, 1));
        expect(t.takeException(), isNull);
        final accept = rect(t, art(RequestDetailArt.accept));
        expect(rect(t, text).bottom, lessThan(accept.top));
        expect(accept.bottom, lessThanOrEqualTo(height - 126));
        expect(
          rect(t, find.byType(PageView)).height,
          greaterThanOrEqualTo(RequestDetailArt.photoMinHeight),
        );
        await shot(
          t,
          'detail_100_${lang}_${message.codeUnitAt(1)}_${height.toInt()}',
        );
      });
    }
  }

  for (final lang in ['ko', 'ja']) {
    for (final height in [1920.0, 2640.0]) {
      testWidgets('[사진 등록 안내]가 이름·나라와 겹치지 않는다($lang, $height)', (t) async {
        await open(
          t,
          lang: lang,
          height: height,
          message: '月' * 97,
          padding: const FakeViewPadding(top: 63, bottom: 126),
        );
        // 받은 사진은 한 장 — 둘째 장부터 잠겨 있다.
        await t.drag(find.byType(PageView), const Offset(-300, 0));
        await t.pumpAndSettle();
        final guide = find.descendant(
          of: find.byType(PhotoLockGuide),
          matching: find.byType(Column),
        );
        final place = lang == 'ko' ? '한국, 서울특별시' : '韓国、ソウル特別市';
        final photo = rect(t, find.byType(PageView));
        expect(
          rect(t, guide).top,
          greaterThanOrEqualTo(rect(t, find.text(place)).bottom),
        );
        expect(rect(t, guide).bottom, lessThanOrEqualTo(photo.bottom));
        if (height > 2000) {
          expect(rect(t, guide).center.dy, closeTo(photo.center.dy, 2));
        }
        await shot(t, 'detail_lock_${lang}_${height.toInt()}');
      });
    }
  }

  testWidgets('아주 긴 글도 사진은 폭의 절반까지만 줄어든다', (t) async {
    await open(t, height: 1920, message: List.filled(40, '가').join('\n'));
    expect(
      rect(t, find.byType(PageView)).height,
      closeTo(RequestDetailArt.photoMinHeight, 2),
    );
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
