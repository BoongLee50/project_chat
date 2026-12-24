import 'package:flutter/material.dart';

import 'authed_image.dart';

/// 사람 얼굴 동그라미 — 사진이 없으면(또는 못 받으면) **성별 얼굴 그림**.
///
/// 사진 없이 가입한 사람은 **모든 화면에서 이 그림 하나로** 보인다(기획 답 2026-12-24 —
/// "신청 팝업에 이미 쓰는 얼굴 그림으로 모두 맞추는 것"). 화면마다 빈 칸·아이콘을 따로 두지 말 것.
///
/// - 동그란 자리(친구 · 한마디 · 댓글 · 팝업) → [PersonFace]
/// - 네모난 큰 자리(대화 카드 · 받은 신청 상세 · 프로필 보기) → 사진이 없을 때 [NoPhotoPanel]
class PersonFace extends StatelessWidget {
  const PersonFace({super.key, required this.photoUrl, required this.gender});

  final String? photoUrl;

  /// 서버 값 그대로 `MALE`·`FEMALE`. 모르면(null) 여자 그림 — 전달본이 그것 하나다.
  final String? gender;

  @override
  Widget build(BuildContext context) {
    final empty = NoPhotoFace(gender: gender);
    final url = photoUrl;
    if (url == null) return empty;
    return ClipOval(child: AuthedImage(url: url, fallback: empty));
  }
}

/// 사진 없는 사람의 얼굴 그림(동그라미). 크기는 부모가 정한다.
///
/// 📌 전달본 `frame_face_area.png`에는 **여자 얼굴**이 그려져 있다. 남자판이 안 와서
/// 가입 STEP 1의 남자 버튼 그림을 동그랗게 잘라 쓴다 — 남자판이 오면 여기 한 곳만 바꾼다.
class NoPhotoFace extends StatelessWidget {
  const NoPhotoFace({super.key, required this.gender});

  final String? gender;

  @override
  Widget build(BuildContext context) => gender == 'MALE'
      ? ClipOval(
          child: Transform.scale(
            scale: 1.12, // 버튼 테두리를 동그라미 밖으로 밀어낸다.
            child: Image.asset(
              'assets/images/scene_login/step1/button_male_unselect.png',
              fit: BoxFit.cover,
            ),
          ),
        )
      : Image.asset(
          'assets/images/scene_popup/frame_face_area.png',
          fit: BoxFit.fill,
        );
}

/// 네모난 사진 자리를 채우는 판 — 옅은 바탕 가운데에 [NoPhotoFace].
class NoPhotoPanel extends StatelessWidget {
  const NoPhotoPanel({
    super.key,
    required this.gender,
    this.background = const Color(0xFFEDEAF6),
    this.faceRatio = 0.6,
  });

  final String? gender;
  final Color background;

  /// 얼굴 지름 — 자리의 짧은 변에 대한 비율.
  final double faceRatio;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: background,
    child: LayoutBuilder(
      builder: (_, box) => Center(
        child: SizedBox.square(
          dimension: box.biggest.shortestSide * faceRatio,
          child: NoPhotoFace(gender: gender),
        ),
      ),
    ),
  );
}
