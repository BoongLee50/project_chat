import 'dart:async';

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
import 'package:project_chat/features/friend/data/datasources/friend_api.dart';
import 'package:project_chat/features/friend/data/models/friend_models.dart';
import 'package:project_chat/features/garden/data/datasources/garden_api.dart';
import 'package:project_chat/features/garden/data/models/feed_item.dart';
import 'package:project_chat/features/garden/data/models/translate_access.dart';
import 'package:project_chat/features/garden/presentation/providers/garden_provider.dart';
import 'package:project_chat/features/garden/presentation/widgets/comments_sheet.dart';
import 'package:project_chat/features/moderation/data/datasources/moderation_api.dart';
import 'package:project_chat/features/postinfo/data/models/post_info.dart';
import 'package:project_chat/features/postinfo/presentation/providers/post_info_provider.dart';
import 'package:project_chat/features/postinfo/presentation/screens/profile_view_screen.dart';
import 'package:project_chat/features/profile/data/models/me_profile.dart';
import 'package:project_chat/l10n/app_localizations.dart';
import 'package:project_chat/shared/widgets/design_canvas.dart';

/// 서버처럼 — 차단한 사람의 댓글과 거기 달린 답글은 빼고 준다.
class _Server {
  final blocked = <String>{};
  static const rows = [
    Comment(id: 'c1', authorId: 'u2', authorNickname: '사쿠라', body: '첫 댓글'),
    Comment(
      id: 'c2',
      authorId: 'me',
      authorNickname: '나',
      body: '내 답글',
      parentId: 'c1',
      depth: 2,
    ),
    Comment(id: 'c3', authorId: 'u3', authorNickname: '하늘', body: '다른 댓글'),
  ];

  List<Comment> get visible => [
    for (final c in rows)
      if (!blocked.contains(c.authorId) &&
          !(c.parentId == 'c1' && blocked.contains('u2')))
        c,
  ];
}

class _Garden extends Fake implements GardenApi {
  _Garden(this.server);
  final _Server server;

  @override
  Future<List<Comment>> comments(String targetUserId) async => server.visible;

  @override
  Future<TranslateAccess> openCommentSheetTranslate() async =>
      TranslateAccess.unavailable;

  @override
  Future<FeedPage> feed({
    String? gender,
    int? ageDecade,
    String? country,
    String? cursor,
  }) async => const FeedPage(
    items: [
      FeedItem(
        userId: 'me',
        nickname: '나',
        photoUrls: [],
        photoLocked: false,
        totalPhotos: 0,
        interests: [],
        likes: 0,
        comments: 3,
        likedByMe: false,
        pick: false,
        online: false,
      ),
    ],
    nextCursor: null,
  );
}

class _Moderation extends Fake implements ModerationApi {
  _Moderation(this.server);
  final _Server server;

  @override
  Future<void> block(String targetUserId) async =>
      server.blocked.add(targetUserId);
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

/// 댓글 `⋯`(아래 시트)와, 댓글 쓴 사람을 차단하면 바로 사라지는 것(사용자 2026-12-31).
void main() {
  testWidgets('⋯ → 시트 → [프로필 보기]에서 차단하면 그 댓글과 답글이 바로 사라진다', (t) async {
    t.view.physicalSize = const Size(1080, 2640);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    final server = _Server();
    late BuildContext host;
    late WidgetRef hostRef;
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith(_Session.new),
          gardenApiProvider.overrideWithValue(_Garden(server)),
          moderationApiProvider.overrideWithValue(_Moderation(server)),
          chatApiProvider.overrideWithValue(_Chat()),
          friendApiProvider.overrideWithValue(_Friend()),
          socketPacketProvider.overrideWith((ref) => const Stream<Packet>.empty()),
          postInfoProvider.overrideWith(
            (ref, id) async => PostInfo(userId: id, nickname: '사쿠라', age: 27),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('ko'),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: Consumer(
            builder: (c, ref, _) {
              host = c;
              hostRef = ref;
              ref.watch(feedProvider); // 뒤에 떠 있는 가든 카드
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
        targetId: 'me',
        ownerId: 'me',
      ),
    );
    await t.pumpAndSettle();
    final l10n = L10n.of(host);
    int card() => hostRef.read(feedProvider).value!.single.comments;
    expect(find.text(l10n.commentsCount(3)), findsOneWidget);
    expect(card(), 3);

    await t.tap(find.byTooltip(l10n.commentsMore).first);
    await t.pumpAndSettle();
    expect(find.text(l10n.postInfoRequestChat), findsOneWidget);
    // 화면 아래에서 올라온다.
    expect(
      t.getCenter(find.text(l10n.postInfoMenuProfile)).dy,
      greaterThan(t.view.physicalSize.height / t.view.devicePixelRatio / 2),
    );
    await t.tap(find.text(l10n.postInfoMenuProfile));
    await t.pumpAndSettle();
    expect(find.byType(ProfileViewScreen), findsOneWidget);
    await t.tap(
      find.byWidgetPredicate((w) => w is ArtImage && w.asset == ChatArt.viewMore),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('차단하기'));
    await t.pumpAndSettle();
    await t.tap(find.text(l10n.commonYes));
    await t.pumpAndSettle();
    await t.tap(find.text(l10n.commonConfirm));
    await t.pumpAndSettle();

    expect(find.byType(ProfileViewScreen), findsNothing);
    expect(find.text('첫 댓글'), findsNothing);
    expect(find.text('내 답글'), findsNothing);
    expect(find.text('다른 댓글'), findsOneWidget); // 댓글창은 그대로 남는다
    expect(find.text(l10n.commentsCount(1)), findsOneWidget);
    expect(card(), 1);
  });
}
