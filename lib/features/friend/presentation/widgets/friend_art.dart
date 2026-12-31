import 'package:flutter/material.dart';

import '../../../chat/presentation/widgets/talk_art.dart';

/// 친구 화면 리소스와 **시안 원본 규격**(기획서 261228 7장, 시안 `친구방 화면/` — 2026-12-31 새 판).
///
/// 좌표는 `친구방_친구목록 좌표값.png` · `친구방_받은신청 좌표.png`(두 목록이 같은 자리)의
/// **1080 캔버스 픽셀값**이다. 상세 두 화면의 자리는 대화방 [받은 신청] 상세와 같다([RequestDetailArt]).
class FriendArt {
  const FriendArt._();

  static const String _list = 'assets/images/scene_friend/friend_list';
  static const String _recv = 'assets/images/scene_friend/application_received';

  // ── 화면 ─────────────────────────────────────────────────
  static const String background = '$_list/back_friends.png';

  static const String title = '$_list/title_friends.png';
  static const Size titleSize = Size(147, 71);

  /// 제목 아래 한 줄(ARB `friendsSubtitle`) — 시안 글자 48~612 · 201~232. 넓이는 [포스트]처럼 660까지, 넘치면 줄인다.
  static const Offset subtitleAt = Offset(47, 197);
  static const double subtitleRight = 660;
  static const double subtitleFontSize = 34;

  /// 탭 — 자리·크기는 대화방과 같다(`TalkArt.tab*`). [받은 신청] 그림은 대화방 것과 바이트까지 같아 그걸 쓴다.
  static const String tabFriendsOn = '$_list/button_friends_color.png';
  static const String tabFriendsOff = '$_list/button_friends_normal.png';
  static const String tabReceiveOn = TalkArt.tabReceiveOn;
  static const String tabReceiveOff = TalkArt.tabReceiveOff;

  // ── 두 목록 — 동그란 얼굴 사진 2열 ───────────────────────────
  /// 이름표 — 시안 `67, 934` · `588, 934`. 한 칸의 폭이 곧 이름표 폭이다.
  static const String nameTag = '$_list/frame_chat_name.png';
  static const Size nameTagSize = Size(424, 86);
  static const double nameTagTop = 934 - 516;

  static const double gridLeft = 67;
  static const double gridGapX = 588 - 67 - 424;

  /// 탭 아래 끝(356 + 98) → 첫 줄 사진(516).
  static const double tabsToGrid = 516 - (356 + 98);

  /// 한 줄 아래 다음 줄까지(516 → 1134).
  static const double rowPitch = 1134 - 516;
  static const double cellHeight = nameTagTop + 86;

  /// 사진 뒤에 까는 흰 원은 사진보다 **지름이 6 크다**(사용자 2026-12-31).
  static const double ringSize = 392;
  static const double photoSize = 386;

  /// 핀·N — 같은 자리(시안 `377, 528`, 사진 왼쪽 위 `81, 516` 기준).
  static const String pin = '$_list/icon_pinmark.png';
  static const String newMark = '$_list/icon_newfirend.png';
  static const Size markSize = Size(65, 65);
  static const Offset markAt = Offset(377 - 81, 528 - 516);

  /// `● ON` — 사진 안 아래쪽 가운데(시안 `226, 848`). 시간 글자도 같은 줄이다.
  static const String online = '$_list/icon_meonline.png';
  static const Size onlineSize = Size(104, 32);
  static const double presenceCenter = 848 - 516 + 16;

  // ── [친구 포스트 정보] · [친구 신청 포스트 정보] ──────────────────
  /// 고정한 친구의 핀 — 사진 오른쪽 아래(시안에서 잰 값, 사진 끝에서 42 · 52 안쪽).
  static const String pinLarge = '$_list/icon_pinmark_l.png';
  static const Size pinLargeSize = Size(120, 119);
  static const double pinLargeRight = 42;
  static const double pinLargeBottom = 52;

  /// [친구 관리] — 메뉴가 떠 있는 동안은 보라색으로 찬 그림.
  static const String manageOn = '$_list/button_friend_manage_select.png';
  static const String manageOff = '$_list/button_friend_manage_unselect.png';

  /// [✓ 수락]
  static const String acceptFriend = '$_recv/button_acceptfriend.png';
}
