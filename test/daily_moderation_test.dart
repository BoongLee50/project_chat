import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/core/network/packet.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/core/util/paged_list.dart';
import 'package:project_chat/features/auth/presentation/providers/session_provider.dart';
import 'package:project_chat/features/chat/data/datasources/chat_api.dart';
import 'package:project_chat/features/chat/data/models/chat_models.dart';
import 'package:project_chat/features/chat/presentation/widgets/chat_art.dart';
import 'package:project_chat/features/daily/data/datasources/daily_api.dart';
import 'package:project_chat/features/daily/data/models/daily_models.dart';
import 'package:project_chat/features/daily/presentation/screens/daily_detail_screen.dart';
import 'package:project_chat/features/friend/data/datasources/friend_api.dart';
import 'package:project_chat/features/friend/data/models/friend_models.dart';
import 'package:project_chat/features/garden/data/datasources/garden_api.dart';
import 'package:project_chat/features/garden/data/models/feed_item.dart';
import 'package:project_chat/features/garden/data/models/translate_access.dart';
import 'package:project_chat/features/moderation/data/datasources/moderation_api.dart';
import 'package:project_chat/features/postinfo/data/models/post_info.dart';
import 'package:project_chat/features/postinfo/presentation/providers/post_info_provider.dart';
import 'package:project_chat/features/postinfo/presentation/screens/profile_view_screen.dart';
import 'package:project_chat/features/profile/data/models/me_profile.dart';
import 'package:project_chat/l10n/app_localizations.dart';
import 'package:project_chat/shared/widgets/design_canvas.dart';

final _blocked = <String>{};
String _writer = 'me';

class _Daily extends Fake implements DailyApi {
  @override
  Future<DailyAnswer> answer(String answerId) async => DailyAnswer(
    id: 'a1',
    userId: _writer,
    nickname: '글쓴이',
    body: '본문',
    likes: 0,
    comments: _visible.length,
    likedByMe: false,
    mine: _writer == 'me',
  );

  List<Comment> get _visible => [
    for (final (id, who, body) in [('c1', 'u2', '첫 댓글'), ('c2', 'u3', '다른 댓글')])
      if (!_blocked.contains(who))
        Comment(id: id, authorId: who, authorNickname: who, body: body),
  ];

  @override
  Future<List<Comment>> comments(String answerId) async => _visible;
}

class _Garden extends Fake implements GardenApi {
  @override
  Future<TranslateAccess> openCommentSheetTranslate() async =>
      TranslateAccess.unavailable;
}

class _Moderation extends Fake implements ModerationApi {
  @override
  Future<void> block(String targetUserId) async => _blocked.add(targetUserId);
}

class _Chat extends Fake implements ChatApi {
  @override
  Future<PagedList<ChatRoomSummary>> rooms({
    required int offset,
    required int limit,
  }) async => const PagedList(items: [], total: 0, newIds: []);
}

class _Friend extends Fake implements FriendApi {
  @override
  Future<FriendPage<Friend>> friends({
    FriendFilter filter = const FriendFilter(),
    required int offset,
    required int limit,
  }) async => const PagedList(items: [], total: 0, newIds: []);
}

class _Session extends SessionController {
  @override
  SessionState build() => const SessionState(
    status: SessionStatus.authenticated,
    profile: MeProfile(id: 'me', nickname: '나', country: 'KR'),
  );
}

/// 한마디 상세의 답글 `•••`(아래 시트)와, 거기서 이어지는 차단(사용자 2026-12-31).
void main() {
  late L10n l10n;

  Future<void> open(WidgetTester t, String writer, [String lang = 'ko']) async {
    _blocked.clear();
    _writer = writer;
    t.view.physicalSize = const Size(1080, 2640);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith(_Session.new),
          dailyApiProvider.overrideWithValue(_Daily()),
          gardenApiProvider.overrideWithValue(_Garden()),
          moderationApiProvider.overrideWithValue(_Moderation()),
          chatApiProvider.overrideWithValue(_Chat()),
          friendApiProvider.overrideWithValue(_Friend()),
          socketPacketProvider.overrideWith(
            (ref) => const Stream<Packet>.empty(),
          ),
          postInfoProvider.overrideWith(
            (ref, id) async => PostInfo(userId: id, nickname: id, age: 27),
          ),
        ],
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: Builder(
            builder: (c) => TextButton(
              onPressed: () => Navigator.of(c).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DailyDetailScreen(answerId: 'a1'),
                ),
              ),
              child: const Text('목록'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('목록'));
    await t.pumpAndSettle();
    l10n = L10n.of(t.element(find.byType(DailyDetailScreen)));
  }

  /// 떠 있는 [프로필 보기]에서 차단까지 마친다.
  Future<void> block(WidgetTester t) async {
    expect(find.byType(ProfileViewScreen), findsOneWidget);
    await t.tap(
      find.byWidgetPredicate(
        (w) => w is ArtImage && w.asset == ChatArt.viewMore,
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text(l10n.chatMenuBlock));
    await t.pumpAndSettle();
    await t.tap(find.text(l10n.commonYes));
    await t.pumpAndSettle();
    await t.tap(find.text(l10n.commonConfirm));
    await t.pumpAndSettle();
  }

  for (final lang in ['ko', 'ja']) {
    testWidgets('$lang — •••는 자판을 내리고 아래에서 올라온다', (t) async {
      await open(t, 'me', lang);
      await t.tap(find.text('첫 댓글')); // 답글 대상으로 고르면 자판이 뜬다
      await t.pumpAndSettle();
      expect(t.testTextInput.isVisible, isTrue);
      await t.tap(find.byTooltip(l10n.commentsMore).first);
      await t.pumpAndSettle();
      expect(t.testTextInput.isVisible, isFalse);
      final middle = t.view.physicalSize.height / t.view.devicePixelRatio / 2;
      final profile = t.getCenter(find.text(l10n.postInfoMenuProfile)).dy;
      expect(profile, greaterThan(middle));
      // 가든 댓글 창과 같은 순서 — [프로필 보기] 다음이 [대화 신청].
      expect(
        t.getCenter(find.text(l10n.postInfoRequestChat)).dy,
        greaterThan(profile),
      );
      expect(find.byIcon(Icons.mail_outline_rounded), findsOneWidget);
    });
  }

  testWidgets('댓글 쓴 사람을 차단하면 화면은 남고 그 댓글·답글 대상만 사라진다', (t) async {
    await open(t, 'me');
    await t.tap(find.text('첫 댓글'));
    await t.pumpAndSettle();
    expect(find.text(l10n.commentsReplyingTo('u2')), findsOneWidget);
    await t.tap(find.byTooltip(l10n.commentsMore).first);
    await t.pumpAndSettle();
    await t.tap(find.text(l10n.postInfoMenuProfile));
    await t.pumpAndSettle();
    await block(t);
    expect(find.byType(DailyDetailScreen), findsOneWidget);
    expect(find.text('첫 댓글'), findsNothing);
    expect(find.text('다른 댓글'), findsOneWidget);
    expect(find.text(l10n.commentsReplyingTo('u2')), findsNothing);
    expect(find.text(l10n.commentsCount(1)), findsOneWidget);
    expect(t.testTextInput.isVisible, isFalse); // 자판이 다시 뜨지 않는다
  });

  testWidgets('글쓴이를 — 댓글 •••로 들어가서라도 — 차단하면 상세가 닫힌다', (t) async {
    await open(t, 'u2'); // 글쓴이가 자기 글 댓글에도 있다
    await t.tap(find.byTooltip(l10n.commentsMore).first);
    await t.pumpAndSettle();
    await t.tap(find.text(l10n.postInfoMenuProfile));
    await t.pumpAndSettle();
    await block(t);
    expect(find.byType(ProfileViewScreen), findsNothing);
    expect(find.byType(DailyDetailScreen), findsNothing);
    expect(find.text('목록'), findsOneWidget);
  });
}
