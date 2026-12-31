import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/main_shell.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/util/freshness.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/art_top_bar.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../../chat/presentation/widgets/talk_cell.dart' show ArtTabs;
import '../../data/models/friend_models.dart';
import '../providers/friend_provider.dart';
import '../widgets/friend_art.dart';
import '../widgets/friend_circle.dart';
import 'friend_post_screen.dart';
import 'friend_request_screen.dart';

/// 친구 — `[친구 목록]` · `[받은 신청]` 두 탭(기획서 261228 7-1·7-2, 시안 `친구방 화면/`).
///
/// 두 목록은 **같은 모양**이다: 동그란 얼굴 사진 2열 + 파란 이름표, 사진 안 아래쪽에 `● ON` 또는 시간.
/// 순서와 N은 **서버가 정해서** 20개씩 준다. 탭 숫자 = N 개수(99가 최대).
///
/// - **[친구 목록]** 고정 > N > 온라인 > 최근 접속. N은 새 친구 + 포스트가 바뀐 친구 중 안 본 것.
///   고정한 친구에게 N이 켜지면 **핀 자리에 N**, 보고 나면 다시 핀(자리는 고정 무리 그대로 — 사용자 2026-12-31).
///   시간은 마지막 접속 — **7일이 넘으면 안 쓴다**. 누르면 [친구 포스트 정보].
/// - **[받은 신청]** N > 온라인 > 최근 접속. 시간은 **신청한 때**. 누르면 [친구 신청 포스트 정보].
class FriendsScreen extends ConsumerStatefulWidget {
  const FriendsScreen({super.key});

  @override
  ConsumerState<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends ConsumerState<FriendsScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    final friends = ref.watch(friendsProvider);
    final requests = ref.watch(friendRequestsProvider);

    // 시안 배경은 **화면 맨 위까지** 올라간다 — 상태바 높이는 화면(View)에서 읽는다(함정 #32).
    final statusBar = MediaQueryData.fromView(View.of(context)).padding.top;

    return RefreshOnVisible(
      isVisible: ref.watch(selectedTabProvider) == MainTab.friend,
      onStale: () => Future.wait([
        ref.read(friendsProvider.notifier).refreshIfStale(),
        ref.read(friendRequestsProvider.notifier).refreshIfStale(),
      ]),
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -statusBar,
            left: 0,
            right: 0,
            child: Image.asset(
              FriendArt.background,
              fit: BoxFit.fitWidth,
              alignment: Alignment.topCenter,
            ),
          ),
          Positioned(
            left: FriendArt.subtitleAt.dx * s,
            top:
                DesignCanvas.titleTopInSafeArea(context) +
                (FriendArt.subtitleAt.dy - DesignCanvas.headerTop) * s,
            width: (FriendArt.subtitleRight - FriendArt.subtitleAt.dx) * s,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                L10n.of(context).friendsSubtitle,
                maxLines: 1,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: FriendArt.subtitleFontSize * s,
                  fontWeight: FontWeight.w500,
                  height: 1.0,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: DesignCanvas.titleTopInSafeArea(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    left: 47 * s,
                    right: DesignCanvas.contentLeft * s,
                  ),
                  child: const ArtTopBar(
                    title: FriendArt.title,
                    titleSize: FriendArt.titleSize,
                  ),
                ),
                SizedBox(height: DesignCanvas.headerToRow * s),
                ArtTabs(
                  index: _tab,
                  onChanged: (i) => setState(() => _tab = i),
                  leftOn: FriendArt.tabFriendsOn,
                  leftOff: FriendArt.tabFriendsOff,
                  rightOn: FriendArt.tabReceiveOn,
                  rightOff: FriendArt.tabReceiveOff,
                  leftCount: friends.valueOrNull?.newIds.length ?? 0,
                  rightCount: requests.valueOrNull?.newIds.length ?? 0,
                ),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.moonlight,
                    backgroundColor: AppColors.surface,
                    onRefresh: () => Future.wait([
                      ref.read(friendRequestsProvider.notifier).refresh(),
                      ref.read(friendsProvider.notifier).refresh(),
                    ]),
                    child: _tab == 0
                        ? _FriendList(friends: friends)
                        : _RequestList(
                            requests: requests,
                            onAccepted: () => setState(() => _tab = 0),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const _loading = Center(
  child: CircularProgressIndicator(color: AppColors.moonlight),
);

// ── [친구 목록] ─────────────────────────────────────────────
class _FriendList extends ConsumerWidget {
  const _FriendList({required this.friends});

  final AsyncValue<FriendPage<Friend>> friends;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final list = friends.valueOrNull?.items ?? const <Friend>[];

    if (friends.isLoading && list.isEmpty) return _loading;
    if (list.isEmpty) {
      return FriendListNotice(
        message: friends.hasError ? l10n.friendsLoadFailed : l10n.friendsEmpty,
      );
    }
    return FriendCircleGrid(
      key: const PageStorageKey('friends'),
      onNearEnd: () => ref.read(friendsProvider.notifier).loadMore(),
      itemCount: list.length,
      itemBuilder: (context, i) {
        final f = list[i];
        return FriendCircle(
          photoUrl: f.photoUrl,
          gender: f.gender,
          nickname: f.nickname,
          age: f.age,
          online: f.online,
          time: friendTime(
            l10n,
            f.lastSeenAt,
            hideAfter: const Duration(days: 7),
          ),
          mark: f.unseen
              ? FriendMark.news
              : f.pinned
              ? FriendMark.pin
              : FriendMark.none,
          onTap: () => Navigator.of(context).push(FriendPostScreen.route(f)),
        );
      },
    );
  }
}

// ── [받은 신청] ─────────────────────────────────────────────
class _RequestList extends ConsumerWidget {
  const _RequestList({required this.requests, required this.onAccepted});

  final AsyncValue<FriendPage<FriendRequest>> requests;
  final VoidCallback onAccepted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final list = requests.valueOrNull?.items ?? const <FriendRequest>[];

    if (requests.isLoading && list.isEmpty) return _loading;
    if (list.isEmpty) {
      return FriendListNotice(
        message: requests.hasError
            ? l10n.friendsLoadFailed
            : l10n.friendsRequestsEmpty,
      );
    }
    return FriendCircleGrid(
      key: const PageStorageKey('friend-requests'),
      onNearEnd: () => ref.read(friendRequestsProvider.notifier).loadMore(),
      itemCount: list.length,
      itemBuilder: (context, i) {
        final r = list[i];
        return FriendCircle(
          photoUrl: r.partnerPhotoUrl,
          gender: r.partnerGender,
          nickname: r.partnerNickname,
          age: r.partnerAge,
          online: r.partnerOnline,
          time: friendTime(l10n, r.createdAt),
          mark: r.viewed ? FriendMark.none : FriendMark.news,
          onTap: () async {
            final accepted = await Navigator.of(
              context,
            ).push(FriendRequestScreen.route(r));
            // 열어 본 순간 서버가 '확인함'으로 바꾼다 — 돌아오면 N이 지워진 목록을 다시 읽는다.
            ref.invalidate(friendRequestsProvider);
            // 기획서 7-2: 수락하면 [친구 목록]으로 옮긴다(새 친구가 N과 함께 위쪽에 보인다).
            if (accepted == true) onAccepted();
          },
        );
      },
    );
  }
}
