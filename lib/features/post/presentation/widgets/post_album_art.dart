import 'dart:ui';

/// [포스트 앨범 관리] 화면 그림·좌표 — `그래픽 소스\포스트 화면\포스트 앨범 화면`(2026-12-02).
///
/// 좌표는 시안 `포스트 앨범_좌표값.png`(1080×2640)의 원본 픽셀이다.
/// 3×3 칸·TOP 표·X·자물쇠·빈 칸(+)은 그림, 제목·안내 문구·장수·[등록하기] 글자는 폰트다.
/// `<`는 프로필 미리보기와 같은 그림(`scene_profile/preview/button_previewback`, 대조 도구 SHARED).
abstract final class PostAlbumArt {
  static const String _dir = 'assets/images/scene_post/album';

  /// 사진이 없는 칸 — 회색 둥근 판 + 가운데 `+`가 한 장에 그려져 있다.
  static const String emptyCell = '$_dir/frame_album_photo.png';

  /// 칸 크기(= 빈 칸 그림 크기). 사진도 이 크기·곡률로 자른다.
  static const Size cellSize = Size(311, 469);

  /// 칸 모서리 곡률(빈 칸 그림 실측).
  static const double cellRadius = 22;

  /// 칸 사이 — 가로 30(49 → 390 → 731), 세로 34(714 → 1217 → 1720).
  static const double gapX = 30;
  static const double gapY = 34;

  /// 1번 칸의 TOP 표(136×56) — 칸 왼쪽 위에서 (18, 20).
  static const String topTag = '$_dir/button_album_mainpost.png';
  static const Size topTagSize = Size(136, 56);
  static const Offset badgeAt = Offset(18, 20);

  /// 잠금 영역 칸의 자물쇠(62×74) — TOP 표와 같은 자리.
  static const String lock = '$_dir/icon_lock_s.png';
  static const Size lockSize = Size(62, 74);

  /// 지우기 X(82×82) — 칸 오른쪽에서 9, 위에서 20.
  static const String remove = '$_dir/button_refusal_s.png';
  static const Size removeSize = Size(82, 82);
  static const double removeRight = 9;
  static const double removeTop = 20;

  static const String back = 'assets/images/scene_profile/preview/button_previewback.png';

  static const Color titleInk = Color(0xFF585960);
  static const Color guideInk = Color(0xFF4F5258);

  /// 끄는 동안 비어 보이는 자리의 바닥색.
  static const Color holeFill = Color(0xFFEDECEB);

  /// [등록하기] — 그림이 아직 없어 코드로 그린 검은 알약(시안 (134, 2374) · 808×139 · 글자 68).
  /// 로그인·프로필의 `button_finish`와 같은 꼴이다. 그림이 오면 갈아 끼운다(09 포스트 줄).
  static const Size registerSize = Size(808, 139);
  static const Color registerFill = Color(0xFF1C1C21);
}
