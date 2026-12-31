import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/features/garden/data/datasources/garden_api.dart';
import 'package:project_chat/features/garden/data/models/feed_item.dart';
import 'package:project_chat/features/garden/presentation/screens/garden_screen.dart';
import 'package:project_chat/features/garden/presentation/widgets/card_intro.dart';
import 'package:project_chat/features/garden/presentation/widgets/garden_art.dart';
import 'package:project_chat/features/garden/presentation/widgets/photo_lock.dart';
import 'package:project_chat/features/postinfo/data/models/post_info.dart';
import 'package:project_chat/features/postinfo/presentation/providers/post_info_provider.dart';
import 'package:project_chat/features/postinfo/presentation/screens/profile_view_screen.dart';
import 'package:project_chat/l10n/app_localizations.dart';
import 'package:project_chat/shared/widgets/authed_image.dart';
import 'package:project_chat/shared/widgets/design_canvas.dart';

class _Api extends Fake implements GardenApi {
  _Api(this.item);
  final FeedItem item;

  @override
  Future<FeedPage> feed({
    String? gender,
    int? ageDecade,
    String? country,
    String? cursor,
  }) async => FeedPage(items: [item], nextCursor: null);
}

FeedItem _item({String? intro}) => FeedItem(
  userId: 'u1',
  nickname: '지우',
  intro: intro,
  photoUrls: const ['/a', '/b'], // 무료 열람 2장
  photoLocked: true,
  totalPhotos: 3,
  interests: const ['INT006'],
  likes: 0,
  comments: 0,
  likedByMe: false,
  pick: false,
  online: false,
);

/// 가든 카드 — 메인 사진에는 자기소개, 나머지에는 관심사(기획서 261228 4-1).
void main() {
  test('40자까지 + ..., 줄바꿈은 한 칸, 안 썼으면 null', () {
    expect(CardIntro.textOf('가' * 40), '가' * 40);
    expect(CardIntro.textOf('가' * 41), '${'가' * 40}...');
    expect(CardIntro.textOf('👨‍👩‍👧' * 41), '${'👨‍👩‍👧' * 40}...');
    expect(CardIntro.textOf(' 안녕\n\n반가워요 '), '안녕 반가워요');
    expect(CardIntro.textOf(' \n '), isNull);
    expect(CardIntro.textOf(null), isNull);
  });

  Future<void> open(WidgetTester t, FeedItem item, {String lang = 'ko'}) async {
    t.view.physicalSize = const Size(1080, 2640);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          gardenApiProvider.overrideWithValue(_Api(item)),
          postInfoProvider.overrideWith(
            (ref, id) async => PostInfo(userId: id, nickname: '지우', age: 27),
          ),
        ],
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: const Scaffold(body: SafeArea(child: GardenScreen())),
        ),
      ),
    );
    await t.pump();
    await t.pump();
  }

  final interest = find.byWidgetPredicate(
    (w) => w is ArtImage && w.asset == GardenArt.interestMovie,
  );
  String photo(WidgetTester t) =>
      t.widget<AuthedImage>(find.byType(AuthedImage).first).url;

  testWidgets('메인 = 자기소개, 2번째 = 관심사, 3번째 = 잠김 안내', (t) async {
    await open(t, _item(intro: '카페와 여행을 좋아해요'));
    expect(find.byType(CardIntro), findsOneWidget);
    expect(interest, findsNothing);

    // 글을 눌러도 사진처럼 다음 장.
    await t.tapAt(t.getTopLeft(find.byType(CardIntro)) + const Offset(8, 8));
    await t.pump();
    expect(photo(t), '/b');
    expect(find.byType(CardIntro), findsNothing);
    expect(interest, findsOneWidget);
    expect(find.byType(PhotoLockGuide), findsNothing);

    await t.tapAt(t.getCenter(find.byType(AuthedImage).first));
    await t.pump();
    expect(find.byType(PhotoLockGuide), findsOneWidget);
    expect(find.text('3/3'), findsOneWidget);
  });

  testWidgets('자기소개가 없으면 메인에도 관심사', (t) async {
    await open(t, _item());
    expect(find.byType(CardIntro), findsNothing);
    expect(interest, findsOneWidget);
  });

  for (final (lang, detail) in [('ko', '상세보기 ›'), ('ja', '詳しく見る ›')]) {
    testWidgets('「상세보기」는 [프로필 보기]를 연다 — $lang', (t) async {
      await open(t, _item(intro: '가나다라마바사 ' * 8), lang: lang);
      expect(t.takeException(), isNull);
      await t.tap(find.text(detail));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(find.byType(ProfileViewScreen), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    });
  }
}
