import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/features/daily/data/datasources/daily_api.dart';
import 'package:project_chat/features/daily/data/models/daily_models.dart';
import 'package:project_chat/features/daily/presentation/screens/daily_detail_screen.dart';
import 'package:project_chat/features/daily/presentation/screens/daily_list_screen.dart';
import 'package:project_chat/features/garden/data/datasources/garden_api.dart';
import 'package:project_chat/features/garden/data/models/feed_item.dart';
import 'package:project_chat/features/garden/data/models/translate_access.dart';
import 'package:project_chat/l10n/app_localizations.dart';
import 'package:project_chat/shared/widgets/person_face.dart';

const _answer = DailyAnswer(
  id: 'a1',
  userId: 'u1',
  nickname: '지우',
  body: '',
  gender: 'MALE',
  likes: 0,
  comments: 1,
  likedByMe: false,
  mine: false,
);

class _Daily extends Fake implements DailyApi {
  final sent = <(String, String?)>[];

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
  }) async => const [_answer];

  @override
  Future<DailyAnswer> answer(String answerId) async => _answer;

  @override
  Future<List<Comment>> comments(String answerId) async => const [
    Comment(
      id: 'c1',
      authorId: 'u2',
      authorNickname: '사쿠라',
      body: '',
      authorGender: 'FEMALE',
    ),
  ];

  @override
  Future<void> addComment(
    String answerId,
    String body, {
    String? parentId,
    String? imageKey,
  }) async => sent.add((body, imageKey));
}

class _Garden extends Fake implements GardenApi {
  @override
  Future<TranslateAccess> openCommentSheetTranslate() async =>
      TranslateAccess.unavailable;

  @override
  Future<String> uploadCommentImage({
    required List<int> bytes,
    String contentType = 'image/jpeg',
  }) async => 'comment-images/me/a.jpg';
}

/// 달빛 한마디 — 사진만 올린 글·댓글 · 얼굴 사진 없는 사람 · 상태바 글자(수정사항 2026-12-24).
void main() {
  late _Daily api;

  Future<L10n> open(WidgetTester t, Widget screen) async {
    t.view.physicalSize = const Size(1080, 2424);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          dailyApiProvider.overrideWithValue(api),
          gardenApiProvider.overrideWithValue(_Garden()),
        ],
        child: MaterialApp(
          locale: const Locale('ko'),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: screen,
        ),
      ),
    );
    await t.pumpAndSettle();
    return L10n.of(t.element(find.byType(Scaffold).first));
  }

  final emptyText = find.byWidgetPredicate((w) => w is Text && w.data == '');
  List<String?> faces(WidgetTester t) => t
      .widgetList<PersonFace>(find.byType(PersonFace))
      .map((f) => f.gender)
      .toList();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    api = _Daily();
  });

  testWidgets('목록 — 빈 글 줄이 없고 얼굴은 성별 그림, 상태바 글자는 어둡다', (t) async {
    await open(t, const DailyListScreen());
    expect(find.text('지우'), findsOneWidget);
    expect(emptyText, findsNothing);
    expect(faces(t), ['MALE']);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.dark);
  });

  testWidgets('상세 — 본문·댓글 모두 빈 글 줄이 없고 얼굴은 성별 그림, 상태바 글자는 어둡다', (t) async {
    await open(t, const DailyDetailScreen(answerId: 'a1'));
    expect(find.text('사쿠라'), findsOneWidget);
    expect(emptyText, findsNothing);
    expect(faces(t), ['MALE', 'FEMALE']);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.dark);
  });

  testWidgets('상세 — 사진만 있어도 답글이 등록된다 · 아무것도 없으면 보내지 않는다', (t) async {
    final dir = Directory.systemTemp.createTempSync('daily_photo');
    addTearDown(() => dir.deleteSync(recursive: true));
    final png = File('${dir.path}/a.png')
      ..writeAsBytesSync(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
        ),
      );
    const picker = MethodChannel('plugins.flutter.io/image_picker');
    final messenger = t.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(picker, (_) async => png.path);
    addTearDown(() => messenger.setMockMethodCallHandler(picker, null));

    final l10n = await open(t, const DailyDetailScreen(answerId: 'a1'));
    final send = find.bySemanticsLabel(l10n.dailyCommentSend);
    await t.tap(send);
    await t.pumpAndSettle();
    expect(api.sent, isEmpty);

    await t.tap(find.bySemanticsLabel(l10n.commentsAttachImage));
    await t.pumpAndSettle();
    await t.tap(find.text(l10n.photoSourceGallery));
    // 파일 읽기는 진짜 시간이 들고 그 뒤 처리는 pump가 있어야 이어진다 — 번갈아 돌린다.
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 300));
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
    }
    await t.pumpAndSettle();
    await t.tap(send);
    await t.pumpAndSettle();
    expect(api.sent, [('', 'comment-images/me/a.jpg')]);
  });
}
