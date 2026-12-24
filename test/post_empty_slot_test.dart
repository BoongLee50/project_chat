import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/features/post/data/datasources/post_api.dart';
import 'package:project_chat/features/post/data/models/my_post.dart';
import 'package:project_chat/features/post/presentation/providers/post_provider.dart';
import 'package:project_chat/features/post/presentation/screens/home_screen.dart';
import 'package:project_chat/features/post/presentation/widgets/post_art.dart';
import 'package:project_chat/l10n/app_localizations.dart';
import 'package:project_chat/shared/widgets/authed_image.dart';

MyPost _post(int count) => MyPost.fromJson({
  'maxPhotos': 9,
  'publicPhotos': 2,
  'replaceRemaining': 3,
  'mainPhotoId': count == 0 ? null : 'p0',
  'photos': [
    for (var i = 0; i < count; i++) {'id': 'p$i', 'url': '/files?key=p$i'},
  ],
});

class _Api implements PostApi {
  _Api(this.post);

  MyPost post;
  final deleted = <String>[];

  @override
  Future<MyPost> myPost() async => post;

  @override
  Future<void> deletePhoto(String photoId) async => deleted.add(photoId);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// 메인 카드의 빈 칸 — 첫 칸은 글자가 박힌 그림, 둘째 칸부터는 「사진을 추가해주세요」(수정사항 20261224).
void main() {
  Future<ProviderContainer> open(
    WidgetTester tester,
    _Api api, {
    String lang = 'ko',
  }) async {
    tester.view.physicalSize = const Size(1080, 2424);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [postApiProvider.overrideWithValue(api)],
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: const Scaffold(body: SafeArea(child: HomeScreen())),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    return ProviderScope.containerOf(tester.element(find.byType(HomeScreen)));
  }

  Finder asset(String path) => find.byWidgetPredicate(
    (w) =>
        w is Image &&
        w.image is AssetImage &&
        (w.image as AssetImage).assetName == path,
  );

  /// 사진의 오른쪽 절반을 눌러 다음 칸으로.
  Future<void> next(WidgetTester tester) async {
    final r = tester.getRect(find.byType(AuthedImage));
    await tester.tapAt(Offset(r.left + r.width * 0.8, r.center.dy));
    await tester.pump();
  }

  testWidgets('사진이 없으면 첫 칸은 예전 그림 그대로다', (tester) async {
    await open(tester, _Api(_post(0)));
    expect(asset(PostArt.emptyBackground), findsOneWidget);
    expect(find.text('사진을 추가해주세요'), findsNothing);
  });

  for (final (lang, text) in [
    ('ko', '사진을 추가해주세요'),
    ('ja', '写真を追加してください'),
  ]) {
    testWidgets('사진 뒤의 빈 칸은 새 문구다 — $lang', (tester) async {
      await open(tester, _Api(_post(1)), lang: lang);
      expect(find.text(text), findsNothing);
      await next(tester);
      expect(find.text(text), findsOneWidget);
      expect(asset(PostArt.emptyBlankBackground), findsOneWidget);
      expect(asset(PostArt.emptyBackground), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('[사진 삭제] 팝업이 떠 있는 동안 목록이 비어도 묻던 사진을 지운다', (tester) async {
    final api = _Api(_post(1));
    final container = await open(tester, api);
    await tester.tap(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName.endsWith('button_delete.png'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1)); // 시트가 다 올라올 때까지
    // 18시가 지나 앱에 복귀한 상황 — 새 영업일이라 목록이 비었다.
    api.post = _post(0);
    await container.read(myPostProvider.notifier).refresh();
    await tester.pump();
    await tester.tap(find.text('네'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(api.deleted, ['p0']);
  });
}
