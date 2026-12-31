import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/core/error/api_exception.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/core/util/korean_wrap.dart';
import 'package:project_chat/features/auth/presentation/providers/session_provider.dart';
import 'package:project_chat/features/chat/data/models/chat_models.dart';
import 'package:project_chat/features/chat/presentation/screens/received_request_screen.dart';
import 'package:project_chat/features/chat/presentation/widgets/chat_art.dart';
import 'package:project_chat/features/chat/presentation/widgets/talk_art.dart';
import 'package:project_chat/features/daily/data/datasources/daily_api.dart';
import 'package:project_chat/features/daily/data/models/daily_models.dart';
import 'package:project_chat/features/daily/presentation/screens/daily_detail_screen.dart';
import 'package:project_chat/features/friend/presentation/providers/friend_provider.dart';
import 'package:project_chat/features/friend/presentation/widgets/friend_request_flow.dart';
import 'package:project_chat/features/garden/data/datasources/garden_api.dart';
import 'package:project_chat/features/garden/data/models/feed_item.dart';
import 'package:project_chat/features/garden/data/models/translate_access.dart';
import 'package:project_chat/features/moderation/presentation/providers/moderation_provider.dart';
import 'package:project_chat/features/postinfo/data/models/post_info.dart';
import 'package:project_chat/features/postinfo/presentation/providers/post_info_provider.dart';
import 'package:project_chat/features/postinfo/presentation/screens/profile_view_screen.dart';
import 'package:project_chat/features/profile/data/models/me_profile.dart';
import 'package:project_chat/l10n/app_localizations.dart';
import 'package:project_chat/shared/widgets/design_canvas.dart';
import 'package:project_chat/shared/widgets/person_face.dart';
import 'package:project_chat/shared/widgets/popup_parts.dart';

/// 한마디 하나(글쓴이 u1)와 댓글 하나(u2).
class _Daily extends Fake implements DailyApi {
  @override
  Future<DailyAnswer> answer(String answerId) async => const DailyAnswer(
    id: 'a1',
    userId: 'u1',
    nickname: '지우',
    body: '',
    likes: 0,
    comments: 1,
    likedByMe: false,
    mine: false,
  );

  @override
  Future<List<Comment>> comments(String answerId) async => const [
    Comment(id: 'c1', authorId: 'u2', authorNickname: '사쿠라', body: ''),
  ];
}

class _Garden implements GardenApi {
  @override
  Future<TranslateAccess> openCommentSheetTranslate() async =>
      TranslateAccess.unavailable;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Session extends SessionController {
  @override
  SessionState build() => const SessionState(
    status: SessionStatus.authenticated,
    profile: MeProfile(id: 'me', nickname: '나', country: 'KR'),
  );
}

class _Moderation implements ModerationActions {
  final sent = <String>[];
  ApiException? error;

  @override
  Future<ApiException?> report({
    required String targetUserId,
    required String reason,
    String? detail,
  }) async {
    sent.add('report $targetUserId');
    return error;
  }

  @override
  Future<ApiException?> block(String targetUserId) async {
    sent.add('block $targetUserId');
    return error;
  }
}

class _Friends extends Fake implements FriendActions {
  final sent = <String>[];
  ApiException? error;

  @override
  Future<ApiException?> request(String targetUserId, {String? message}) async {
    sent.add('request $targetUserId $message');
    return error;
  }

  @override
  Future<ApiException?> accept(String friendshipId) async {
    sent.add('accept $friendshipId');
    return error;
  }

  @override
  Future<ApiException?> reject(String friendshipId) async {
    sent.add('reject $friendshipId');
    return error;
  }
}

/// [프로필 보기]의 `⋯`(신고·차단)와 친구 신청·수락 완료 팝업(기획서 261228 5장 · 5-1).
void main() {
  late _Moderation moderation;
  late _Friends friends;
  setUp(() {
    moderation = _Moderation();
    friends = _Friends();
  });

  Future<BuildContext> open(WidgetTester t, {String lang = 'ko'}) async {
    t.view.physicalSize = const Size(1080, 2640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    late BuildContext ctx;
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith(_Session.new),
          gardenApiProvider.overrideWithValue(_Garden()),
          dailyApiProvider.overrideWithValue(_Daily()),
          moderationActionsProvider.overrideWithValue(moderation),
          friendActionsProvider.overrideWithValue(friends),
          postInfoProvider.overrideWith(
            (ref, id) async => id == 'gone'
                ? throw const ApiException(
                    code: 'TARGET_BLOCKED_OR_REPORTED',
                    message: 'x',
                  )
                : PostInfo(
                    userId: id,
                    nickname: '강단비',
                    age: 27,
                    country: 'KR',
                  ),
          ),
        ],
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (c) {
                ctx = c;
                return const Text('첫 화면');
              },
            ),
          ),
        ),
      ),
    );
    return ctx;
  }

  Finder art(String asset) =>
      find.byWidgetPredicate((w) => w is ArtImage && w.asset == asset);
  final more = art(ChatArt.viewMore);

  testWidgets('차단하면 완료 팝업 하나 뒤에 창이 닫히고 true', (t) async {
    final ctx = await open(t);
    bool? gone;
    showProfileView(ctx, 'u1').then((v) => gone = v);
    await t.pumpAndSettle();
    // 기획서 5장 그림 — 오른쪽 위, `<`와 같은 높이.
    expect(t.getCenter(more), const Offset(970, 187));

    await t.tap(more);
    await t.pumpAndSettle();
    expect(find.text('신고하기'), findsOneWidget);
    await t.tap(find.text('차단하기'));
    await t.pumpAndSettle();
    await t.tap(find.text('네'));
    await t.pumpAndSettle();
    expect(moderation.sent, ['block u1']);
    expect(find.text(keepKoreanWords('사용자가 차단 되었습니다.')), findsOneWidget);
    expect(gone, isNull); // [확인]을 누를 때까지는 그대로

    await t.tap(find.text('확인'));
    await t.pumpAndSettle();
    expect(gone, isTrue);
    expect(find.text('첫 화면'), findsOneWidget);
    expect(find.byKey(popupCardKey), findsNothing);
  });

  testWidgets('신고도 같다', (t) async {
    final ctx = await open(t);
    bool? gone;
    showProfileView(ctx, 'u1').then((v) => gone = v);
    await t.pumpAndSettle();
    await t.tap(more);
    await t.pumpAndSettle();
    await t.tap(find.text('신고하기'));
    await t.pumpAndSettle();
    await t.tap(find.text('광고 및 스팸'));
    await t.pump();
    await t.tap(find.text('신고하기'));
    await t.pumpAndSettle();
    expect(moderation.sent, ['report u1']);
    await t.tap(find.text('확인'));
    await t.pumpAndSettle();
    expect(gone, isTrue);
  });

  testWidgets('그만두거나 실패하면 창이 남는다 · 그냥 닫으면 false', (t) async {
    final ctx = await open(t);
    bool? gone;
    showProfileView(ctx, 'u1').then((v) => gone = v);
    await t.pumpAndSettle();

    await t.tap(more);
    await t.pumpAndSettle();
    await t.tapAt(const Offset(540, 60));
    await t.pumpAndSettle();
    expect(find.byType(ProfileViewScreen), findsOneWidget);

    moderation.error = const ApiException(code: 'X', message: 'x');
    await t.tap(more);
    await t.pumpAndSettle();
    await t.tap(find.text('차단하기'));
    await t.pumpAndSettle();
    await t.tap(find.text('네'));
    await t.pumpAndSettle();
    await t.tap(find.text('확인')); // 이유 안내
    await t.pumpAndSettle();
    expect(find.byType(ProfileViewScreen), findsOneWidget);

    Navigator.of(ctx).pop();
    await t.pumpAndSettle();
    expect(gone, isFalse);
  });

  testWidgets('내 프로필에는 `⋯`이 없다', (t) async {
    final ctx = await open(t);
    showProfileView(ctx, 'me');
    await t.pumpAndSettle();
    expect(find.byType(ProfileViewScreen), findsOneWidget);
    expect(more, findsNothing);
  });

  testWidgets('이미 신고·차단한 사람이면 이유를 말한다', (t) async {
    final ctx = await open(t);
    showProfileView(ctx, 'gone');
    await t.pumpAndSettle();
    expect(
      find.text(L10n.of(ctx).errorTargetBlockedOrReported),
      findsOneWidget,
    );
    expect(more, findsNothing);
  });

  testWidgets('한마디 상세 — 댓글 쓴 사람을 차단하면 남고, 글쓴이면 닫힌다', (t) async {
    final ctx = await open(t);
    Navigator.of(ctx).push(DailyDetailScreen.route('a1'));
    await t.pumpAndSettle();

    Future<void> blockFrom(Finder face) async {
      await t.tap(face, warnIfMissed: false); // 얼굴 위에 얇은 틀이 덮여 있다
      await t.pumpAndSettle();
      await t.tap(more);
      await t.pumpAndSettle();
      await t.tap(find.text('차단하기'));
      await t.pumpAndSettle();
      await t.tap(find.text('네'));
      await t.pumpAndSettle();
      await t.tap(find.text('확인'));
      await t.pumpAndSettle();
    }

    final faces = find.byType(PersonFace);
    expect(faces, findsNWidgets(2)); // 글쓴이 · 댓글
    await blockFrom(faces.last);
    expect(moderation.sent, ['block u2']);
    expect(find.byType(DailyDetailScreen), findsOneWidget);
    await blockFrom(faces.first);
    expect(moderation.sent.last, 'block u1');
    expect(find.byType(DailyDetailScreen), findsNothing);
  });

  testWidgets('[받은 신청] 상세에서 열어 차단하면 상세도 닫힌다', (t) async {
    final ctx = await open(t);
    Navigator.of(ctx).push(
      MaterialPageRoute<void>(
        builder: (_) => ReceivedRequestScreen(
          request: ChatRequest(
            id: 'r1',
            fromUserId: 'u1',
            toUserId: 'me',
            status: 'PENDING',
            message: '',
            partnerNickname: '강단비',
            createdAt: DateTime(2026),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(art(RequestDetailArt.profile));
    await t.pumpAndSettle();
    await t.tap(more);
    await t.pumpAndSettle();
    await t.tap(find.text('차단하기'));
    await t.pumpAndSettle();
    await t.tap(find.text('네'));
    await t.pumpAndSettle();
    await t.tap(find.text('확인'));
    await t.pumpAndSettle();
    expect(find.byType(ReceivedRequestScreen), findsNothing);
    expect(find.text('첫 화면'), findsOneWidget);
  });

  for (final (lang, sent, accepted) in [
    ('ko', '친구 신청이 완료되었습니다.', '친구 신청을 수락하였습니다.'),
    ('ja', '友だちリクエストを送りました。', '友だちリクエストを承認しました。'),
  ]) {
    testWidgets('친구 신청 · 수락 뒤 완료 팝업($lang)', (t) async {
      final ctx = await open(t, lang: lang);
      final l10n = L10n.of(ctx);
      bool? result;
      runFriendRequestFlow(ctx, userId: 'u1').then((v) => result = v);
      await t.pumpAndSettle();
      await t.tap(find.text(l10n.friendRequestTitle).last);
      await t.pumpAndSettle();
      expect(friends.sent, ['request u1 null']);
      expect(find.text(keepKoreanWords(sent)), findsOneWidget);
      await t.tap(find.text(l10n.commonConfirm));
      await t.pumpAndSettle();
      expect(result, isTrue);
      expect(find.byKey(popupCardKey), findsNothing);

      bool? answer;
      runIncomingFriendRequestFlow(
        ctx,
        userId: 'u1',
        friendshipId: 'f1',
      ).then((v) => answer = v);
      await t.pumpAndSettle();
      await t.tap(find.text(l10n.friendRequestIncomingAccept).last);
      await t.pumpAndSettle();
      expect(friends.sent.last, 'accept f1');
      expect(find.text(keepKoreanWords(accepted)), findsOneWidget);
      await t.tap(find.text(l10n.commonConfirm));
      await t.pumpAndSettle();
      expect(answer, isTrue);
    });
  }

  testWidgets('막히면 완료 팝업 대신 이유를 말한다', (t) async {
    final ctx = await open(t);
    friends.error = const ApiException(
      code: 'FRIEND_REQUEST_PENDING',
      message: 'x',
    );
    bool? result;
    runFriendRequestFlow(ctx, userId: 'u1').then((v) => result = v);
    await t.pumpAndSettle();
    await t.tap(find.text('친구 신청').last);
    await t.pumpAndSettle();
    expect(result, isFalse);
    expect(find.text(keepKoreanWords('친구 신청이 완료되었습니다.')), findsNothing);
    expect(find.text(keepKoreanWords(L10n.of(ctx).errorFriendRequestPending)), findsOneWidget);
  });
}
