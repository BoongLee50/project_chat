import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/error/api_exception.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../../../shared/widgets/menu_sheet.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../../chat/presentation/widgets/talk_art.dart';
import '../../../friend/presentation/widgets/friend_request_flow.dart';
import '../../../garden/presentation/widgets/chat_request_flow.dart';
import '../../../moderation/presentation/widgets/block_dialog.dart';
import '../../../moderation/presentation/widgets/report_dialog.dart';
import '../../../profile/presentation/widgets/profile_preview_view.dart';
import '../../data/models/post_info.dart';
import '../providers/post_info_provider.dart';

/// [프로필 보기] — 상대의 **프로필 창**. 대화방·친구·가든의 [프로필] 버튼이 연다.
///
/// 🚨 **내 [미리 보기]와 같은 창이다**(기획 2026-10-04 — "다른 유저가 나의 프로필을 눌렀을 때도
/// 출력되는 창"). 그래서 그림은 프로필 쪽 [ProfilePreviewView] 하나를 함께 쓰고,
/// 여기는 **남의 것일 때만 붙는** 하단 버튼([대화 신청]/[친구 신청])과 오른쪽 위 `⋯`(신고·차단)만 더한다.
/// - 사진: **프로필 사진**(포스트 사진이 아니다) → 열람 제한과 무관하다
///
/// 돌려주는 값: `⋯`에서 **신고·차단을 마치고** 닫혔으면 `true`. 그 사람의 상세·채팅창에서 열었다면
/// 부른 화면도 닫을 것(이제 볼 수 없는 사람이다). 완료 안내는 이미 떴으니 또 띄우지 않는다.
Future<bool> showProfileView(BuildContext context, String targetUserId) async {
  final gone = await Navigator.of(
    context,
  ).push(profileViewRoute(targetUserId));
  return gone ?? false;
}

/// [showProfileView]의 길 — 창이 다 사라진 때(`completed`)를 기다려야 하는 화면만 직접 쓴다.
MaterialPageRoute<bool> profileViewRoute(String targetUserId) =>
    MaterialPageRoute(
      builder: (_) => ProfileViewScreen(targetUserId: targetUserId),
      fullscreenDialog: true,
    );

class ProfileViewScreen extends ConsumerWidget {
  const ProfileViewScreen({super.key, required this.targetUserId});

  final String targetUserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final info = ref.watch(postInfoProvider(targetUserId));

    return Scaffold(
      backgroundColor: Colors.white,
      body: info.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.moonlight),
        ),
        // 흰 바탕이라 상태바 글자를 어둡게. 볼 수 없는 사람(신고·차단)이면 그 이유를 말한다.
        error: (error, _) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: SafeArea(
            child: Stack(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: l10n.commonBack,
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: ProfilePreviewView.ink,
                  ),
                ),
                Center(
                  child: Text(
                    error is ApiException
                        ? errorMessage(l10n, error)
                        : l10n.postInfoLoadFailed,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        data: (data) => _Body(info: data),
      ),
    );
  }
}

class _Body extends ConsumerStatefulWidget {
  const _Body({required this.info});

  final PostInfo info;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

enum _More { report, block }

class _BodyState extends ConsumerState<_Body> {
  PostInfo get _info => widget.info;

  void _notice(String message) {
    ConfirmDialog.notice(context, message);
  }

  Future<void> _requestChat() => runChatRequestFlow(
    context,
    ref,
    userId: _info.userId,
    info: _info,
    onError: _notice,
  );

  /// 친구 신청 — 팝업부터 완료 안내까지 채팅창과 한 벌이다.
  Future<void> _requestFriend() =>
      runFriendRequestFlow(context, userId: _info.userId, info: _info);

  /// `⋯` — 신고하기 · 차단하기(기획서 261228 5장). 마치면 볼 수 없는 사람이 되므로 이 창을 닫고
  /// 부른 화면에 `true`로 알린다.
  Future<void> _openMore() async {
    final l10n = L10n.of(context);
    final choice = await showMenuSheet(context, [
      MenuSheetItem(_More.report, l10n.chatMenuReport, art: MenuArt.report),
      MenuSheetItem(_More.block, l10n.chatMenuBlock, art: MenuArt.block),
    ]);
    if (choice == null || !mounted) return;
    final id = _info.userId;
    final done = choice == _More.report
        ? await ReportDialog.show(context, targetUserId: id)
        : await BlockDialog.show(context, targetUserId: id);
    if (done == true && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    // `[원문보기]`는 **상대와 내 나라가 다를 때만 보인다**(기획 답 2026-12-24 — 같은 나라는 미노출).
    // 어느 한쪽 나라를 모르면 보인다.
    final me = ref.watch(sessionProvider).profile;
    final myCountry = me?.country;
    final partnerCountry = _info.country;
    final showViewOriginal =
        myCountry == null ||
        partnerCountry == null ||
        myCountry != partnerCountry;

    return ProfilePreviewView(
      showViewOriginal: showViewOriginal,
      // 내 프로필이면 신고·차단할 것이 없다.
      onMore: _info.userId == me?.id ? null : _openMore,
      data: ProfilePreviewData(
        nickname: _info.nickname,
        gender: _info.gender,
        age: _info.age,
        country: _info.country,
        online: _info.online,
        mainPhotoUrl: _info.profileMainPhotoUrl,
        intro: _info.intro,
        interests: _info.interests,
        regions: _info.regions,
      ),
      // 하단 버튼은 **관계가 정한다**(2026-10-05 사용자 결정) — 버튼이 없으면 자리도 없다.
      bottom: switch (profileViewActionOf(
        _info,
        myUserId: me?.id,
      )) {
        ProfileViewAction.none => null,
        final action => _Action(
          action: action,
          onRequestChat: _requestChat,
          onRequestFriend: _requestFriend,
        ),
      },
    );
  }
}

/// [프로필 보기] 하단에 무엇을 둘까 — 남의 프로필에서만 쓴다(내 [미리 보기]에는 하단이 없다).
enum ProfileViewAction {
  /// 버튼 없음.
  none,

  /// [대화 신청]
  requestChat,

  /// [친구 신청]
  requestFriend,

  /// [친구 신청]을 이미 보냈다 — 같은 자리에 `신청 대기`를 흐리게(막힌 버튼은 이유를 말한다).
  friendPending,
}

/// 하단 버튼 규칙(2026-10-05 사용자 결정). **위에서부터 먼저 맞는 것**이 이긴다.
///
/// | 상대와 나 | 하단 |
/// |---|---|
/// | 나 자신(가든 댓글 작성자가 나일 때 등) | 없음 |
/// | 이미 **친구** | 없음 |
/// | 상대가 나에게 **대화 신청**을 보냈다(대화방 [받은 신청] 목록에 있다) | 없음 — 답은 받은 신청에서 한다 |
/// | **대화 중**인데 친구가 아니다 | [친구 신청] (내가 이미 보냈으면 `신청 대기`) |
/// | 아무 관계도 아니다 | [대화 신청] |
///
/// 📌 대화 중에 **상대가 먼저 친구 신청**을 보낸 경우는 표에 없어 [친구 신청]을 그대로 둔다 —
/// 누르면 서버가 `FRIEND_REQUEST_PENDING`으로 이유를 말한다. 내가 보낸 대화 신청이 아직
/// 답을 기다리는 경우도 [대화 신청]이 남고, 누르면 서버가 이유를 말한다.
ProfileViewAction profileViewActionOf(PostInfo info, {String? myUserId}) {
  final self = myUserId != null && info.userId == myUserId;
  if (self ||
      info.friendRelation == FriendRelation.friend ||
      info.chatRequestId != null) {
    return ProfileViewAction.none;
  }
  if (info.chatRoomId != null) {
    return info.friendRelation == FriendRelation.requested
        ? ProfileViewAction.friendPending
        : ProfileViewAction.requestFriend;
  }
  return ProfileViewAction.requestChat;
}

/// 하단 버튼 한 칸 — 무엇을 둘지는 [profileViewActionOf]가 정한다.
///
/// 시안 `채팅창/채팅창_프로필 보기 화면`(2026-12-16): 글자 없는 검은 긴 버튼 `button_longframe`
/// (131, 2327 · 808×139)에 **폰트 글자**를 얹는다 — 한·일이 문구만으로 바뀐다.
/// 글자는 시안의 "대화하기"가 아니라 기획서대로 **[대화 신청]**(사용자 2026-12-17 — 누르면 신청을 보내는 것이라서).
class _Action extends StatelessWidget {
  const _Action({
    required this.action,
    required this.onRequestChat,
    required this.onRequestFriend,
  });

  final ProfileViewAction action;
  final VoidCallback onRequestChat;
  final VoidCallback onRequestFriend;

  static const _frame =
      'assets/images/scene_profile/preview/button_longframe.png';
  static const double _width = 808;
  static const double _height = 139;

  /// 시안에서 버튼 아래로 남는 자리(2640 − 2327 − 139).
  static const double _below = 174;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final s = DesignCanvas.scaleOf(context);
    final media = MediaQuery.of(context);
    // 시안(2640)보다 낮은 화면은 모자란 만큼 아래 자리부터 줄인다 — 자기소개 칸을 지킨다.
    final below = math.max(
      media.padding.bottom + 24 * s,
      _below * s - math.max(0.0, 2640 * s - media.size.height),
    );

    return Padding(
      padding: EdgeInsets.only(top: 24 * s, bottom: below),
      child: Center(
        heightFactor: 1,
        child: Semantics(
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: switch (action) {
              ProfileViewAction.requestChat => onRequestChat,
              ProfileViewAction.requestFriend => onRequestFriend,
              // 막힌 버튼은 죽이지 않고 이유를 말한다 — 서버가 같은 경우에 쓰는 문구.
              _ => () => ConfirmDialog.notice(
                context,
                l10n.errorFriendRequestPending,
              ),
            },
            child: Opacity(
              // `신청 대기`는 흐리게 — 대화방 `[원문보기]`와 같은 값(회색 그림이 오면 그걸로).
              opacity: action == ProfileViewAction.friendPending
                  ? TalkArt.viewOriginalDisabledOpacity
                  : 1,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const ArtImage(_frame, width: _width, height: _height),
                  Text(
                    switch (action) {
                      ProfileViewAction.friendPending =>
                        l10n.postInfoFriendPending,
                      ProfileViewAction.requestFriend => l10n.postInfoFriendAdd,
                      _ => l10n.postInfoRequestChat,
                    },
                    maxLines: 1,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 66 * s,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
