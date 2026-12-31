import 'package:flutter/material.dart';

/// 대화방 두 목록의 리소스와 **시안 원본 규격**(기획서 261228 6장, 시안 `대화방 화면/` — 2026-12-29 새 판).
///
/// 좌표는 `대화방_대화목록창 좌표값.png` · `대화방_받은신청_좌표값.png`(두 목록이 같은 자리)의
/// **1080 캔버스 픽셀값**이다.
///
/// 🚨 **`icon_next`(오른쪽 화살표)는 일부러 들이지 않았다.** 시안에는 카드 안에 `>`가 있지만
/// **잘못 들어간 것**이다(사용자 2026-12-31 · 기획사항 2026-09-19 *"뒤로가기 말고는 대화방에는 화살표가 없음!"*).
class TalkArt {
  const TalkArt._();

  static const String _list = 'assets/images/scene_talk/talk_list';

  // ── 대화 목록 · 받은 신청 (한 화면, 탭만 바뀐다) ─────────────────

  /// 화면 배경. 위쪽에 밤 방 풍경(책·폰·고양이)이 있고 아래는 어둠으로 이어진다.
  static const String background = '$_list/back_room.png';

  static const String title = '$_list/title_room.png';
  static const Size titleSize = Size(221, 72);

  /// 제목 아래 한 줄(ARB `chatRoomsSubtitle`). 넓이는 660까지, 넘치면 줄인다(친구 화면과 같은 자리).
  static const Offset subtitleAt = Offset(47, 197);
  static const double subtitleRight = 660;
  static const double subtitleFontSize = 34;

  /// 탭 버튼 — 고른 쪽은 `_color`(노란 테두리), 아닌 쪽은 `_normal`(흰 테두리).
  static const String tabListOn = '$_list/button_list_color.png';
  static const String tabListOff = '$_list/button_list_normal.png';
  static const String tabReceiveOn = '$_list/button_receive_color.png';
  static const String tabReceiveOff = '$_list/button_receive_normal.png';
  static const Size tabSize = Size(484, 98);
  static const double tabListLeft = 23;
  static const double tabReceiveLeft = 571;

  /// 탭 안의 빨간 점(숫자가 얹힌다 — 99가 최대). 탭 왼쪽 위 기준 자리.
  /// 시안 `430, 377` / `977, 377`에서 탭 원점(`23, 356` / `571, 356`)을 뺐다.
  static const String redDot = '$_list/icon_unconfirm.png';
  static const Size redDotSize = Size(55, 56);
  static const Offset redDotInTab = Offset(407, 21);

  // ── 카드 — 큰 사진 2열(시안 `24, 500` · `571, 500` · 다음 줄 `24, 1224`) ──────
  /// 흰 외곽선만 있고 안은 비었다 — 아래에 사진을 깔고 위에 얹는다. 실측: 선 4px, 바깥 곡률 약 34px.
  static const String cellFrame = '$_list/frame_list.png';
  static const Size cellSize = Size(485, 663);
  static const double cellLine = 3; // 선 밑으로 1px 물린다
  static const double cellRadius = 34;
  static const double cellLeft = 24;
  static const double cellGapX = 571 - 24 - 485;
  static const double cellGapY = 1224 - 500 - 663;

  /// 탭 아래 끝(356 + 98) → 첫 줄(500).
  static const double tabsToGrid = 500 - (356 + 98);

  // 카드 안 — 카드 왼쪽 위 기준(시안 좌표 − `24, 500`).
  /// `● ON` — 시안 `57, 524`. 접속 중이 아니면 같은 줄에 시간을 쓴다.
  static const String online = '$_list/icon_online.png';
  static const Size onlineSize = Size(144, 46);
  static const Offset onlineAt = Offset(33, 24);

  /// 미확인 표시 `N` — 시안 `423, 524`.
  static const String newMark = '$_list/icon_newmark.png';
  static const Size newMarkSize = Size(54, 55);
  static const Offset newMarkAt = Offset(399, 24);

  /// 안 읽은 글 — 시안 `56, 940`, 글자는 `79`부터.
  static const String unreadTag = '$_list/frame_chat_last.png';
  static const Size unreadTagSize = Size(422, 78);
  static const Offset unreadTagAt = Offset(32, 440);
  static const double unreadTextInset = 79 - 56;

  /// 파란 이름표 — 시안 `56, 1044`. 친구 목록과 바이트까지 같은 그림이라 그걸 쓴다.
  static const String nameTag =
      'assets/images/scene_friend/friend_list/frame_chat_name.png';
  static const Size nameTagSize = Size(424, 86);
  static const Offset nameTagAt = Offset(32, 544);

  /// 못 누르는 버튼의 알파(2026-10-04 사용자 결정) — 지금은 남의 [프로필 보기]의 `신청 대기`만 쓴다
  /// (`profile_view_screen.dart`). 회색 그림(비활성)이 오면 이 값 대신 그 그림을 쓴다.
  static const double viewOriginalDisabledOpacity = 0.35;
}

/// [받은 신청] 상세 — 기획서 261215 6-2의 [포스트 정보](시안 `대화방_받은신청 상세정보_좌표값.png`, 2026-12-17).
///
/// 흰 전체 화면이다. 좌표는 **1080×2640 캔버스 픽셀값**.
/// `frame_chat_photoarea`(분홍 네모)는 사진 자리 표시라 들이지 않았다 — 크기·모서리만 쓴다.
class RequestDetailArt {
  const RequestDetailArt._();

  static const String _recv = 'assets/images/scene_talk/application_received';
  static const String _preview = 'assets/images/scene_profile/preview';

  // 머리 줄 — `<`는 프로필 미리보기와 같은 그림(SHARED). 로고는 없다(수정사항 12-23).
  static const String back = '$_preview/button_previewback.png';
  static const Size backSize = Size(60, 101);
  static const Offset backAt = Offset(65, 134);

  /// [프로필] — 한국어 291×103(758,137) · 일본어 333×103(714,137). **오른쪽 선이 같다.**
  static const String profile = '$_recv/button_chatprofile.png';
  static const Size profileSize = Size(291, 103);
  static const double profileTop = 137;
  static const double profileRight = 32;

  // 사진 — 31,305 · 1012×1527, 모서리 33.
  static const double photoTop = 305;
  static const double photoMargin = 33;
  static const double photoRadius = 33;

  /// 사진 위 글자(사진 왼쪽 위 기준) — 이름 87,383 · 나라 87,486 · `1/9` 901,383.
  /// 글꼴 위 여백만큼 당겨 **글자가 보이는 자리**를 시안에 맞췄다(겹쳐 잼).
  static const double nameLeft = 87 - 31 - 3;
  static const double nameTop = 383 - 305 - 8;

  /// 나라 줄의 아랫변(사진 기준) — 이름 80 · 사이 30 · 나라 62에 숨 쉴 틈 18.
  static const double nameBottom = nameTop + 80 + 30 + 62 + 18;

  /// 사진이 이보다 낮으면 가운데 놓인 [사진 등록 안내]가 이름과 겹친다(안내 높이 ≈ 330~400).
  static const double guideCenterMinHeight = 2 * nameBottom + 400;

  // [원문] 65,1879 → 신청 한마디 65,1986 → 두 버튼 2292.
  static const String viewOriginal = '$_recv/button_view_trans.png';
  static const Size viewOriginalSize = Size(203, 72);
  static const double textLeft = 65;
  static const double photoToOriginal = 1879 - 305 - 1527;
  // (한마디도 글꼴 위 여백 9만큼 당긴다)
  static const double originalToText = 1986 - 1879 - 72 - 9;
  static const double textArea = 2292 - 1986 + 9;

  // ✕ 214,2292 · 💬 668,2292. 아래로 148 남는다.
  static const String refuse = '$_recv/button_refusal.png';
  static const Size refuseSize = Size(197, 198);
  static const double refuseLeft = 214;
  static const String accept = '$_recv/button_accept.png';
  static const Size acceptSize = Size(197, 200);
  static const double acceptLeft = 668;
  static const double below = 2640 - 2292 - 200;

  /// 글이 길어도 사진이 이보다 낮아지지는 않는다(폭 1012의 절반).
  /// 높이 1920에 아래 버튼 줄이 있는 폰에서도 신청 한마디 100자(7줄)가 줄지 않고 다 들어가는 값이다.
  static const double photoMinHeight = 506;

  /// 글 칸(글 + 아래 여백)이 쓸 수 있는 **가장 큰 높이** — 사진을 [photoMinHeight]까지 양보받는다.
  /// 이보다 긴 글만 글자가 줄어든다. [below]는 버튼 아래 여백, [drop]은 머리 줄을 내린 거리(둘 다 화면 px).
  static double textMaxHeight(
    double s, {
    required double screenHeight,
    required double drop,
    required double below,
  }) =>
      screenHeight -
      drop -
      below -
      (photoTop +
              photoMinHeight +
              photoToOriginal +
              viewOriginalSize.height +
              originalToText +
              acceptSize.height) *
          s;
}
