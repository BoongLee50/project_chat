import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/app/theme/app_theme.dart';
import 'package:project_chat/core/network/server_image.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/features/auth/presentation/providers/session_provider.dart';
import 'package:project_chat/features/chat/presentation/widgets/talk_art.dart';
import 'package:project_chat/features/friend/presentation/widgets/friend_art.dart';
import 'package:project_chat/features/friend/presentation/widgets/friend_post_view.dart';
import 'package:project_chat/features/garden/presentation/widgets/photo_lock.dart';
import 'package:project_chat/features/postinfo/data/models/post_info.dart';
import 'package:project_chat/features/postinfo/presentation/providers/post_info_provider.dart';
import 'package:project_chat/features/profile/data/models/me_profile.dart';
import 'package:project_chat/features/profile/data/models/profile_catalog.dart';
import 'package:project_chat/features/profile/presentation/widgets/profile_preview_view.dart';
import 'package:project_chat/l10n/app_localizations.dart';
import 'package:project_chat/shared/widgets/design_canvas.dart';

class _Session extends SessionController {
  @override
  SessionState build() => const SessionState(
    status: SessionStatus.authenticated,
    profile: MeProfile(id: 'me', nickname: '나', country: 'JP'),
  );
}

/// [친구 포스트 정보]·[친구 신청 포스트 정보]의 글 크기와 높이(수정사항 20261231 `<포스트 정보>`).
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
    WidgetTester t,
    String text, {
    String lang = 'ko',
    double height = 2640,
  }) async {
    t.view.physicalSize = Size(1080, height);
    // 상태바 24dp · 아래 버튼 줄 48dp — 가장 좁은 경우.
    const padding = FakeViewPadding(top: 63, bottom: 126);
    t.view.padding = padding;
    t.view.viewPadding = padding;
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          serverImageLoaderProvider.overrideWithValue(
            ServerImageLoader((_) async => throw StateError('no photo')),
          ),
          sessionProvider.overrideWith(_Session.new),
          postInfoProvider.overrideWith(
            (ref, id) async => const PostInfo(
              userId: 'u1',
              nickname: '강단비',
              age: 27,
              country: 'KR',
              regions: ['KR_SEOUL'],
              hasTodayPost: true,
              photoUrls: ['/files?key=a'],
              totalPhotos: 3,
            ),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(lang),
          theme: AppTheme.darkFor(lang),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: FriendPostView(
            person: const FriendPerson(userId: 'u1', nickname: '강단비'),
            text: text,
            translate: (text, _) async => text,
            pinned: true,
            left: const FriendPostButton(RequestDetailArt.accept, onTap: null),
            right: const FriendPostButton(FriendArt.manageOff, onTap: null),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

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
        if (image is AssetImage) await precacheImage(image, e);
      }
    });
    await t.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(Uri.file('$dir/$name.png')),
    );
  }

  /// 화면에 실제로 그려진 글자 크기(시안 px). 통째로 줄였으면(`FittedBox`) 폭이 950보다 좁다.
  double drawn(WidgetTester t, String text) {
    final f = find.text(text);
    final box = find.ancestor(of: f, matching: find.byType(FittedBox));
    final inner = find.descendant(of: box, matching: find.byType(SizedBox));
    expect(rect(t, inner.first).width, closeTo(950, 1));
    return t.widget<Text>(f).style!.fontSize! * 2.625;
  }

  void inPlace(WidgetTester t, String text, double height) {
    expect(t.takeException(), isNull);
    final button = rect(t, find.byType(FriendPostButton).first);
    expect(rect(t, find.text(text)).bottom, lessThan(button.top));
    expect(button.bottom, lessThanOrEqualTo(height - 126));
    expect(
      rect(t, find.byType(PageView)).height,
      greaterThanOrEqualTo(RequestDetailArt.photoMinHeight - 1),
    );
  }

  const heights = [1920.0, 2160.0, 2424.0, 2640.0];

  for (final (lang, unit) in [
    ('ko', '가나다라 마바사아자 '),
    ('ko', '가'),
    ('ja', '夜の散歩が好きです。'),
    ('ja', '月'),
  ]) {
    String long(int n) => (unit * n).substring(0, n).trimRight();

    testWidgets('100자는 프로필 글 모양 그대로($lang, ${unit[0]})', (t) async {
      final text = long(100);
      for (final height in heights) {
        await open(t, text, lang: lang, height: height);
        expect(
          t.widget<Text>(find.text(text)).style,
          ProfilePreviewView.introStyle(1080 / 2.625 / 1080),
        );
        expect(drawn(t, text), closeTo(57.6, 0.1));
        inPlace(t, text, height);
      }
    });

    testWidgets('소개 최대 길이도 폭을 다 쓰며 들어간다($lang, ${unit[0]})', (t) async {
      final text = long(ProfileCatalog.maxIntro);
      for (final height in heights) {
        await open(t, text, lang: lang, height: height);
        // 1080×1920에서 37, 2424에서 50, 2640에서 55쯤.
        expect(drawn(t, text), greaterThanOrEqualTo(36));
        inPlace(t, text, height);
        await shot(t, 'friend_max_${lang}_${unit.length}_${height.toInt()}');
      }
    });
  }

  testWidgets('줄바꿈만 잔뜩 넣은 글도 넘치지 않는다', (t) async {
    final text = List.filled(60, '가').join('\n');
    await open(t, text, height: 1920);
    inPlace(t, text, 1920);
  });

  for (final lang in ['ko', 'ja']) {
    testWidgets('[사진 등록 안내]가 이름·나라·핀과 겹치지 않는다($lang)', (t) async {
      for (final (height, text) in [
        (2640.0, '안녕하세요'),
        (2640.0, '月' * 100),
        (1920.0, '月' * 100),
        (1920.0, '月' * 300),
      ]) {
        await open(t, text, lang: lang, height: height);
        await t.drag(find.byType(PageView), const Offset(-300, 0));
        await t.pumpAndSettle();
        final guide = find.descendant(
          of: find.byType(PhotoLockGuide),
          matching: find.byType(Column),
        );
        final place = lang == 'ko' ? '한국, 서울특별시' : '韓国、ソウル特別市';
        final area = rect(t, guide);
        expect(area.top, greaterThanOrEqualTo(rect(t, find.text(place)).bottom));
        expect(area.bottom, lessThanOrEqualTo(rect(t, find.byType(PageView)).bottom));
        final pin = rect(
          t,
          find.byWidgetPredicate(
            (w) => w is ArtImage && w.asset == FriendArt.pinLarge,
          ),
        );
        for (final part in [find.byType(Text), find.byType(ArtImage)]) {
          final f = find.descendant(of: guide, matching: part);
          expect(rect(t, f.first).overlaps(pin), isFalse);
        }
        await shot(t, 'friend_lock_${lang}_${height.toInt()}_${text.length}');
        await t.pumpWidget(const SizedBox()); // 다음은 첫 장부터
      }
    });
  }
}
