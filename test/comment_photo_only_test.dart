import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/features/garden/data/datasources/garden_api.dart';
import 'package:project_chat/features/garden/data/models/feed_item.dart';
import 'package:project_chat/features/garden/data/models/translate_access.dart';
import 'package:project_chat/features/garden/presentation/widgets/comments_sheet.dart';
import 'package:project_chat/l10n/app_localizations.dart';
import 'package:project_chat/shared/widgets/person_face.dart';

class _Api extends Fake implements GardenApi {
  List<Comment> rows = [];
  final sent = <(String, String?)>[];

  @override
  Future<List<Comment>> comments(String targetUserId) async => rows;

  @override
  Future<TranslateAccess> openCommentSheetTranslate() async =>
      TranslateAccess.unavailable;

  @override
  Future<String> uploadCommentImage({
    required List<int> bytes,
    String contentType = 'image/jpeg',
  }) async => 'comment-images/me/a.jpg';

  @override
  Future<void> addComment(
    String targetUserId,
    String body, {
    String? parentId,
    String? imageKey,
  }) async => sent.add((body, imageKey));
}

/// 사진만 올린 댓글 · 얼굴 사진 없는 작성자(수정사항 2026-12-24).
void main() {
  late _Api api;

  Future<L10n> open(WidgetTester t) async {
    late BuildContext host;
    await t.pumpWidget(
      ProviderScope(
        overrides: [gardenApiProvider.overrideWithValue(api)],
        child: MaterialApp(
          locale: const Locale('ko'),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: Builder(
            builder: (c) {
              host = c;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    unawaited(
      showCommentsSheet(
        host,
        kind: CommentTargetKind.post,
        targetId: 'owner',
        ownerId: 'owner',
      ),
    );
    await t.pumpAndSettle();
    return L10n.of(host);
  }

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    api = _Api();
  });

  testWidgets('글이 없는 댓글은 빈 글 줄을 두지 않고, 얼굴은 성별 그림이다', (t) async {
    api.rows = const [
      Comment(
        id: 'c1',
        authorId: 'u1',
        authorNickname: '지우',
        body: '',
        authorGender: 'MALE',
      ),
    ];
    await open(t);
    expect(find.text('지우'), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is Text && w.data == ''),
      findsNothing,
    );
    expect(t.widget<PersonFace>(find.byType(PersonFace)).gender, 'MALE');
  });

  testWidgets('사진만 있어도 등록된다 · 아무것도 없으면 보내지 않는다', (t) async {
    final dir = Directory.systemTemp.createTempSync('comment_photo');
    addTearDown(() => dir.deleteSync(recursive: true));
    final png = File('${dir.path}/a.png')
      ..writeAsBytesSync(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
        ),
      );
    const picker = MethodChannel('plugins.flutter.io/image_picker');
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      picker,
      (_) async => png.path,
    );
    addTearDown(
      () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        picker,
        null,
      ),
    );

    final l10n = await open(t);
    await t.tap(find.text(l10n.commentsSend));
    await t.pumpAndSettle();
    expect(api.sent, isEmpty);

    await t.runAsync(() async {
      await t.tap(find.byIcon(Icons.image_outlined));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await t.pumpAndSettle();
    expect(find.text(l10n.commentsImageAttached), findsOneWidget);

    await t.tap(find.text(l10n.commentsSend));
    await t.pumpAndSettle();
    expect(api.sent, [('', 'comment-images/me/a.jpg')]);
    expect(find.text(l10n.commentsImageAttached), findsNothing);
  });
}
