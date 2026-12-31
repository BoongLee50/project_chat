import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/features/auth/presentation/providers/session_provider.dart';
import 'package:project_chat/features/daily/data/datasources/daily_api.dart';
import 'package:project_chat/features/daily/data/models/daily_models.dart';
import 'package:project_chat/features/daily/presentation/screens/daily_detail_screen.dart';
import 'package:project_chat/features/daily/presentation/screens/daily_list_screen.dart';
import 'package:project_chat/features/daily/presentation/widgets/word_art.dart';
import 'package:project_chat/features/garden/data/datasources/garden_api.dart';
import 'package:project_chat/features/garden/data/models/feed_item.dart';
import 'package:project_chat/features/garden/data/models/translate_access.dart';
import 'package:project_chat/features/profile/data/models/me_profile.dart';
import 'package:project_chat/l10n/app_localizations.dart';
import 'package:project_chat/shared/widgets/authed_image.dart';
import 'package:project_chat/shared/widgets/design_canvas.dart';

/// 200자(서버 한도)를 꽉 채운 글.
String _long(String seed) => (seed * 200).substring(0, 200);

late DailyAnswer _answer;

class _Daily extends Fake implements DailyApi {
  @override
  Future<DailyToday> today() async => const DailyToday(
    questionId: 'q',
    question: '오늘은?',
    participants: 1,
    remainingSeconds: 60,
    answered: true,
  );

  @override
  Future<List<DailyAnswer>> answers({
    DailySort sort = DailySort.latest,
    int page = 0,
  }) async => [_answer];

  @override
  Future<DailyAnswer> answer(String answerId) async => _answer;

  @override
  Future<List<Comment>> comments(String answerId) async => const [];
}

class _Garden extends Fake implements GardenApi {
  @override
  Future<TranslateAccess> openCommentSheetTranslate() async =>
      TranslateAccess.unavailable;
}

class _Session extends SessionController {
  @override
  SessionState build() => const SessionState(
    status: SessionStatus.authenticated,
    profile: MeProfile(id: 'me', nickname: '나', country: 'KR'),
  );
}

/// 사람들이 올린 글의 본문 1.5배(수정사항 20261231) — 가장 긴 글도 넘치거나 겹치지 않는다.
void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  Future<void> open(
    WidgetTester t,
    Widget screen,
    String lang,
    Size size,
  ) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith(_Session.new),
          dailyApiProvider.overrideWithValue(_Daily()),
          gardenApiProvider.overrideWithValue(_Garden()),
        ],
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: screen,
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Finder art(String asset) =>
      find.byWidgetPredicate((w) => w is ArtImage && w.asset == asset);

  for (final (lang, seed) in [
    ('ko', '퇴근길 노을이 예뻤어요 '),
    ('ja', '帰り道の夕焼けがきれいでした。'),
  ]) {
    for (final size in const [Size(1080, 2424), Size(1080, 1920)]) {
      testWidgets('$lang ${size.height} — 200자 본문이 48로 다 보이고 겹치지 않는다', (
        t,
      ) async {
        _answer = DailyAnswer(
          id: 'a1',
          userId: 'u1',
          nickname: '아주아주긴이름의사람입니다',
          body: _long(seed),
          country: 'JP', // 나라가 달라 [원문보기]가 나온다
          imageUrl: '/files?key=a.jpg',
          likes: 1,
          comments: 2,
          likedByMe: false,
          mine: false,
        );
        final body = find.text(_answer.body);

        await open(t, const DailyListScreen(), lang, size);
        final s = DesignCanvas.scaleOf(t.element(body));
        expect(t.widget<Text>(body).style?.fontSize, 48 * s);
        final cell = t.getRect(body);
        expect(
          cell.top,
          greaterThanOrEqualTo(t.getRect(art(WordArt.viewOriginal)).bottom),
        );
        expect(
          cell.top,
          greaterThanOrEqualTo(t.getRect(find.text(_answer.nickname)).bottom),
        );
        expect(
          t.getRect(find.byType(AuthedImage)).top,
          greaterThan(cell.bottom),
        );
        expect(t.getRect(art(WordArt.heart)).top, greaterThan(cell.bottom));
        expect(t.takeException(), isNull);

        await open(t, const DailyDetailScreen(answerId: 'a1'), lang, size);
        expect(t.widget<Text>(body).style?.fontSize, 48 * s);
        expect(
          t.getRect(find.byType(AuthedImage).first).top,
          greaterThan(t.getRect(body).bottom),
        );
        expect(t.takeException(), isNull);
      });
    }
  }
}
