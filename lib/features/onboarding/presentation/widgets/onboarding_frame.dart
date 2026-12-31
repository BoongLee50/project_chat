import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/design_canvas.dart';

/// 온보딩(가입 정보 입력) 그림 — `그래픽 소스\로그인 화면\1~7`(2026-11-21).
///
/// 공용 조각(머리 배경 · 흰 판 · 진행 표시 · 앞뒤 버튼)은 STEP 1 폴더로 왔다 → `scene_login/step1/`.
abstract final class OnboardingArt {
  static const _s1 = 'assets/images/scene_login/step1';
  static const _s2 = 'assets/images/scene_login/step2';
  static const _s3 = 'assets/images/scene_login/step3';
  static const _s4 = 'assets/images/scene_login/step4';
  static const _s5 = 'assets/images/scene_login/step5';
  static const _s6 = 'assets/images/scene_login/step6';
  static const _s7 = 'assets/images/scene_login/step7';

  /// 머리 배경(보라 그라데이션 + 필기체 `Profile`, 1080×728). `프로필`·설명 두 줄은 **글자**다.
  static const headerBack = '$_s1/back_porfile_top.png';

  /// 흰 판의 둥근 윗변(1083×365) — 시안 y≈630에서 시작한다.
  static const cardTop = '$_s1/back_porfile_bottom.png';

  static const back = '$_s1/button_profile_back.png'; // 172×171
  static const next = '$_s1/button_profile_next.png'; // 170×171

  static const markComplete = '$_s1/icon_porfile_completemark.png'; // 58
  static const markProgress = '$_s1/icon_porfile_progressmark.png'; // 50
  static const markPending = '$_s1/icon_porfile_pendingmark.png'; // 43
  static const barFill = '$_s1/icon_porfile_fillbar.png'; // 40×4
  static const barUnfill = '$_s1/icon_porfile_unfillbar.png';

  /// `STEP n` 배지(239×104) — 일곱 장 모두 그림(STEP 4는 2026-11-28 · 5~7은 그 폴더로 왔다).
  static String stepBadge(int step) => switch (step) {
    1 => '$_s1/icon_porfile_step1.png',
    2 => '$_s2/icon_porfile_step2.png',
    3 => '$_s3/icon_porfile_step3.png',
    4 => '$_s4/icon_porfile_step4.png',
    5 => '$_s5/icon_porfile_step5.png',
    6 => '$_s6/icon_porfile_step6.png',
    _ => '$_s7/icon_porfile_step7.png',
  };

  // STEP 1 성별
  static const illustGender =
      '$_s1/back_porfile_gender.png'; // 513×421 @ 491,144
  static const maleOn = '$_s1/button_male_select.png'; // 415×458
  static const maleOff = '$_s1/button_male_unselect.png';
  static const femaleOn = '$_s1/button_female_select.png';
  static const femaleOff = '$_s1/button_female_unselect.png';

  // STEP 2 생년월일
  static const illustAge = '$_s2/back_porfile_age.png'; // 512×361 @ 513,198
  static const ageLabel = '$_s2/icon_porfile_age.png'; // 286×115 — `AGE`
  static const slash = '$_s2/icon_porfile_diagonal.png'; // 59×96
  static const underline = '$_s2/icon_porfile_underline.png'; // 66×14

  // STEP 3 거주 지역
  static const illustResidence =
      '$_s3/back_porfile_residence.png'; // 428×403 @ 557,150
  static const regionOn = '$_s3/button_profile_selectregion.png'; // 906×138
  static const regionOff = '$_s3/button_profile_unselectregion.png'; // 907×138

  // STEP 4 관심사
  static const illustInterest =
      '$_s4/back_porfile_interest.png'; // 479×440 @ 530,137
  static const chipOn = '$_s4/frame_interest_selected.png'; // 265×114
  static const chipOff = '$_s4/frame_interest_unselected.png'; // 265×114

  /// 고른 관심사 칸 위의 말풍선(167×68, 꼬리 포함) — 「관심1」 글자는 우리가 얹는다(2026-12-31).
  static const interestStep = '$_s4/icon_interest_step.png';

  /// 관심사 묶음 아이콘 여덟 — 기획 표(`interest_category_options.xlsx`, 2026-11-28)의 `1단계_이미지 파일` 그대로
  /// 묶음마다 한 장(`ProfileCatalog.interestGroups[].art`). 폭이 64~126으로 달라 규격을 여기 둔다(12-31 작은 새 판).
  static const groupIconSizes = <String, Size>{
    'icon_interest_trip.png': Size(64, 87),
    'icon_interest_art.png': Size(97, 87),
    'icon_interest_creation.png': Size(105, 84),
    'icon_interest_food.png': Size(110, 83),
    'icon_interest_health.png': Size(119, 87),
    'icon_interest_hobby.png': Size(126, 82),
    'icon_interest_music.png': Size(111, 85),
    'icon_interest_reading.png': Size(109, 81),
  };

  // STEP 5 닉네임 · 6 자기소개 · 7 사진(2026-11-28)
  static const illustNickname =
      '$_s5/back_porfile_nickname.png'; // 460×365 @ 522,204
  static const illustIntro =
      '$_s6/back_porfile_introduction.png'; // 376×393 @ 594,167
  static const illustPhoto = '$_s7/back_porfile_photo.png'; // 449×421 @ 555,148

  /// 프로필 편집 화면(새 프로필 UI, 2026-12-07)의 왼쪽 위 `<`(흰색, 52×98 @ 65,64) — 대화방 받은 신청과 같은 그림.
  static const editBack =
      'assets/images/scene_talk/application_received/button_back.png';

  /// [완료](808×139 @ 131,2295) — 사진 편집 · 프로필 편집 화면 공용(한·일 그림).
  static const finish = '$_s7/button_finish.png';

  /// 묶음 아이콘 그림의 규격(모르면 null).
  static Size? groupIconSize(String asset) =>
      groupIconSizes[asset.split('/').last];

  /// 진행 표시 일곱 칸의 가운데 — x = 292 + 83·i, y = 739(시안 실측).
  static const markCenterY = 739.0;
  static double markCenterX(int i) => 292 + 83.0 * i;

  /// 글자색(시안 실측). 회색 안내는 프로필과 같은 지정값(RGB 178,178,183)을 쓴다.
  static const ink = Color(0xFF2A2929);
  static const gray = Color(0xFFB2B2B7);
  static const purple = Color(0xFF8571C0);
}

/// 온보딩 한 단계의 판 — 시안 1080×2640을 **폭에 맞춰** 그대로 얹는다.
///
/// - 위(머리 ~ 안내 문구)는 시안 좌표 그대로, 아래 `<` `>` 버튼은 화면 아래에 붙인다 —
///   화면이 시안보다 짧으면 그 사이(빈 흰 공간)가 줄어든다. 고정 화면이라 **스크롤하지 않는다**(공통 규칙 §5).
/// - 🚫 시안 왼쪽 위의 `<` 화살표는 **그림 실수**다 — 없다(사용자 2026-11-21). 뒤로는 아래 `<` 버튼 하나.
/// - [onNext]가 이유(문구)를 돌려주면 넘어가지 않고 그 이유를 말한다(막힌 버튼은 이유를 말한다).
///
/// **프로필 편집 모드**([step] = null, 새 프로필 UI `프로필 화면\3~7`, 2026-12-07) — 같은 판에서 진행 표시·`STEP` 배지를 빼고,
/// 뒤로는 **왼쪽 위 `<`**(이 시안에선 진짜 버튼), 아래는 `<` `>` 대신 **[완료]** 하나다. [onNext]가 저장을 맡는다.
class OnboardingFrame extends StatelessWidget {
  const OnboardingFrame({
    super.key,
    required this.step,
    required this.illustration,
    required this.illustrationAt,
    required this.illustrationSize,
    this.showBadge = true,
    this.question,
    this.questionTop,
    this.note,
    this.noteTop,
    this.content,
    this.body,
    this.bodyTop,
    this.contentBottom,
    required this.onBack,
    required this.onNext,
    this.keyboardLimit,
  }) : assert(note == null || noteTop != null),
       assert(question == null || questionTop != null),
       assert(bodyTop == null || body != null);

  /// 1~7. `null`이면 프로필 편집 모드(위 설명).
  final int? step;

  bool get _edit => step == null;

  /// `STEP n` 배지를 그릴까 — STEP 4는 새 시안(2026-12-31)에 배지가 없다(진행 표시는 그대로).
  final bool showBadge;

  final String illustration;
  final Offset illustrationAt;
  final Size illustrationSize;

  /// 질문 한 줄. `null`이면 판이 그리지 않는다 — 질문까지 스크롤 칸에 넣는 단계(STEP 6)는
  /// [body] 안에서 [questionText]로 같은 모양을 그린다.
  final String? question;
  final double? questionTop;

  /// 회색 안내 한 줄 — 없는 단계도 있다(STEP 4 관심사).
  final String? note;
  final double? noteTop;

  /// 이 단계만의 조각들 — 시안 좌표로 `Positioned`를 돌려준다(배율 s를 받는다).
  final List<Widget> Function(double s)? content;

  /// 위쪽 판 아래 ~ `<` `>` 버튼 사이를 채우는 칸 — 목록이 길어 화면을 넘는 단계(STEP 4 관심사 39종)가 쓴다.
  /// 판(머리·진행 표시·STEP·버튼)은 그대로 두고 **이 칸 안만** 스크롤한다(고정 화면에서 늘어나는 칸이 흡수하는 원칙).
  final Widget? body;

  /// [body]가 시작하는 시안 y — 주면 위쪽 판이 여기서 끝난다(STEP 4: 고른 관심사 칸 아래 가로줄 바로 밑, 사용자 2026-12-31 ·
  /// STEP 6: `STEP` 배지와 질문 사이).
  final double? bodyTop;

  /// [content]가 내려오는 가장 아래 시안 y — 안내 문구가 여러 줄이라 [noteTop]으로 못 정하는 단계(STEP 5~7)가 준다.
  final double? contentBottom;

  /// 뒤로. `null`이면 `<` 버튼이 없다 — STEP 1은 로그인 직후라 되돌아갈 곳이 없다(사용자 2026-11-21).
  final VoidCallback? onBack;

  /// 자판이 올라와도 **이 시안 y보다 위는 가리지 않는다**(생년월일 STEP 2 — `AGE` 윗선, 사용자 2026-11-21).
  ///
  /// 기기마다 자판 높이가 다르므로 고정 값으로 옮기지 않고, 지금 자판 높이(`viewInsets.bottom`)를 재서
  /// 자판 윗변이 이 선보다 위로 오는 만큼만 **위쪽 판을 통째로 밀어 올린다**(자판이 오르내리는 동안 따라 움직인다).
  /// 자판이 낮은 기기에서는 하나도 안 움직인다. `null`이면 자판을 신경 쓰지 않는다.
  final double? keyboardLimit;

  /// 다음으로 — 못 넘어가면 이유 문구를, 넘어가면 null을 돌려준다.
  final Future<String?> Function() onNext;

  /// 위쪽 판의 높이 — [bodyTop]이 있으면 거기까지, 아니면 안내 문구(없으면 질문 한 줄) 아래까지.
  double get _topHeight =>
      bodyTop ??
      contentBottom ??
      (noteTop != null ? noteTop! + 100 : (questionTop ?? 943) + 110);

  /// 위쪽 판을 얼마나 줄일까(1 = 그대로) — 시안은 2640 높이라 그보다 짧은 폰에서 STEP 6·7처럼 긴 단계는
  /// `<` `>`와 겹친다. 그때는 먼저 버튼 아래 여백을 줄이고(최소 [minGap]), 그래도 모자라면 위쪽 판을 **통째로
  /// 같은 비율로 줄인다**(스크롤하지 않는다 — 고정 화면). 테스트가 직접 부른다.
  @visibleForTesting
  static ({double fit, double bottomGap}) fitFor({
    required double topHeight,
    required double screenHeight,
    required double scale,
    required double minGap,
    double buttonHeight = 171,
    double gapBelow = 174,
  }) {
    final buttons = buttonHeight * scale;
    // 시안의 버튼 아랫변(`<` `>` 2295+171=2466 · [완료] 2295+139=2434) → 캔버스 아랫변(2640).
    final wanted = gapBelow * scale < minGap ? minGap : gapBelow * scale;
    final room = screenHeight - buttons - topHeight;
    final gap = room >= wanted ? wanted : (room > minGap ? room : minGap);
    final fit = (screenHeight - buttons - gap) / topHeight;
    return (fit: fit < 1 ? fit : 1.0, bottomGap: gap);
  }

  /// 질문 한 줄의 모양(한 줄 · 길면 줄인다) — 판이 그리든 [body]가 그리든 같게.
  static Widget questionText(String question, double s) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      question,
      maxLines: 1,
      style: TextStyle(
        color: OnboardingArt.ink,
        fontSize: 64 * s,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  /// 자판 때문에 위쪽 판을 얼마나 올릴까(논리px) — [keyboardLimit] 설명대로. 테스트가 직접 부른다.
  @visibleForTesting
  static double keyboardLiftFor({
    required double? limit,
    required double scale,
    required double keyboard,
    required double keyboardTop,
  }) {
    if (limit == null || keyboard == 0) return 0;
    final over = limit * scale - keyboardTop;
    return over > 0 ? over : 0;
  }

  Future<void> _next(BuildContext context) async {
    final reason = await onNext();
    if (reason != null && context.mounted) {
      ConfirmDialog.notice(context, reason);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    final l10n = L10n.of(context);
    // ⚠️ `viewPadding` — `padding`은 자판이 올라오면 0이 되어 판 크기가 다시 계산되고, 그때 입력칸이 새로 만들어져
    // 자판이 바로 닫혔다(실기기 S20, 2026-11-28 STEP 6). 자판과 무관한 값을 쓴다.
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
    final safeTop = MediaQuery.viewPaddingOf(context).top;
    // 아래 버튼 줄 — `<` `>`(171) 또는 [완료](139). 그 아랫변 → 캔버스 아랫변(2640).
    final buttonH = _edit ? 139.0 : 171.0;
    final gapBelow = _edit ? 206.0 : 174.0;
    final topH = _topHeight * s;
    // 목록 칸([body])이 있으면 그 칸이 남는 높이를 받으므로 줄일 일이 없다.
    final (:fit, :bottomGap) = body != null
        ? (
            fit: 1.0,
            bottomGap: (gapBelow * s).clamp(safeBottom + 12, double.infinity),
          )
        : fitFor(
            topHeight: topH,
            screenHeight: MediaQuery.sizeOf(context).height,
            scale: s,
            minGap: safeBottom + 12,
            buttonHeight: buttonH,
            gapBelow: gapBelow,
          );
    // 자판 윗변(화면 좌표)이 지켜야 할 선보다 위로 올라온 만큼 위쪽 판을 올린다.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final keyboardTop = MediaQuery.sizeOf(context).height - keyboard;
    final lift = keyboardLiftFor(
      limit: keyboardLimit,
      scale: s * fit,
      keyboard: keyboard,
      keyboardTop: keyboardTop,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        // 생년월일 자판이 올라와도 판을 줄이지 않는다(줄이면 위 그림이 넘친다). 자판은 위에 덮는다.
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(
            children: [
              Transform.translate(
                offset: Offset(0, -lift),
                child: Stack(
                  // ⚠️ 자르지 말 것 — 단계 조각이 판 높이 아래로 내려온다(STEP 2 `AGE`). 잘랐더니 `AGE`가 사라졌다(11-28).
                  clipBehavior: Clip.none,
                  children: [
                    // 바탕(보라 머리 · 흰 판 윗변)은 줄이지 않는다 — 줄이면 양옆에 흰 띠가 생긴다.
                    // 흰 판 윗변만 줄어든 내용(진행 표시)에 맞춰 올라온다.
                    Positioned(
                      left: 0,
                      top: 0,
                      child: ArtImage(
                        OnboardingArt.headerBack,
                        width: 1080,
                        height: 728,
                        scale: s,
                      ),
                    ),
                    Positioned(
                      left: -1 * s,
                      top: 629 * s * fit,
                      child: ArtImage(
                        OnboardingArt.cardTop,
                        width: 1083,
                        height: 365,
                        scale: s,
                      ),
                    ),
                    _fitted(
                      fit: fit,
                      width: 1080 * s,
                      height: topH,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          DesignPositioned(
                            left: illustrationAt.dx,
                            top: illustrationAt.dy,
                            child: ArtImage(
                              illustration,
                              width: illustrationSize.width,
                              height: illustrationSize.height,
                            ),
                          ),
                          // `프로필`·설명은 그림 왼쪽(81 ~ 그림 시작) 폭 안에 — 일본어처럼 길면 줄여서 그림 밑으로 숨지 않게.
                          Positioned(
                            left: 81 * s,
                            top: 330 * s,
                            width: (illustrationAt.dx - 81 - 8) * s,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.topLeft,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.onboardingHeaderTitle,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 64 * s,
                                      fontWeight: FontWeight.w800,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 6 * s),
                                  Text(
                                    l10n.onboardingHeaderDesc,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 38 * s,
                                      height: 1.6,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (step case final int step) ...[
                            ..._progress(s, step),
                            if (showBadge)
                              DesignPositioned(
                                left: 419,
                                top: 839,
                                child: ArtImage(
                                  OnboardingArt.stepBadge(step),
                                  width: 239,
                                  height: 104,
                                ),
                              ),
                          ],
                          if (question != null)
                            _centered(
                              s,
                              top: questionTop!,
                              // 한 줄로 — 일본어처럼 길면 줄여서 아래 칸을 밀어내지 않게.
                              child: questionText(question!, s),
                            ),
                          ...?content?.call(s),
                          if (note != null)
                            _centered(
                              s,
                              top: noteTop!,
                              child: Text(
                                note!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: OnboardingArt.gray,
                                  fontSize: 40 * s,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // 편집 모드의 왼쪽 위 `<`(65,64) — 상태바에 걸리면 그 아래로. 누르는 자리는 넉넉히.
                    if (_edit && onBack != null)
                      Positioned(
                        left: 35 * s,
                        top: (64 * s > safeTop ? 64 * s : safeTop) - 30 * s,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onBack,
                          child: Padding(
                            padding: EdgeInsets.all(30 * s),
                            child: const ArtImage(
                              OnboardingArt.editBack,
                              width: 52,
                              height: 98,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (body != null)
                // 자판이 `<` `>` 칸보다 더 올라오면 그만큼 목록 칸을 줄인다 — 입력칸이 자판 위로 스크롤돼 보이게(STEP 6).
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: (keyboard - (buttonH * s + bottomGap)).clamp(
                        0.0,
                        double.infinity,
                      ),
                    ),
                    child: body!,
                  ),
                )
              else
                const Spacer(),
              if (_edit)
                Padding(
                  padding: EdgeInsets.only(bottom: bottomGap),
                  child: Center(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _next(context),
                      child: const ArtImage(
                        OnboardingArt.finish,
                        width: 808,
                        height: 139,
                      ),
                    ),
                  ),
                )
              else
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    127 * s,
                    0,
                    (1080 - 779 - 170) * s,
                    bottomGap,
                  ),
                  child: Row(
                    children: [
                      if (onBack != null)
                        GestureDetector(
                          onTap: onBack,
                          child: const ArtImage(
                            OnboardingArt.back,
                            width: 172,
                            height: 171,
                          ),
                        ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => _next(context),
                        child: const ArtImage(
                          OnboardingArt.next,
                          width: 170,
                          height: 171,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// 진행 표시 — 지난 단계 ✓ · 지금 단계 ◎ · 남은 단계 ○, 사이 선은 지난 쪽만 채운다.
  List<Widget> _progress(double s, int step) {
    const total = 7;
    final out = <Widget>[];
    for (var i = 0; i < total - 1; i++) {
      final cx =
          (OnboardingArt.markCenterX(i) + OnboardingArt.markCenterX(i + 1)) / 2;
      out.add(
        DesignPositioned(
          left: cx - 20,
          top: OnboardingArt.markCenterY - 2,
          child: ArtImage(
            i < step - 1 ? OnboardingArt.barFill : OnboardingArt.barUnfill,
            width: 40,
            height: 4,
          ),
        ),
      );
    }
    for (var i = 0; i < total; i++) {
      final (asset, d) = i < step - 1
          ? (OnboardingArt.markComplete, 58.0)
          : i == step - 1
          ? (OnboardingArt.markProgress, 50.0)
          : (OnboardingArt.markPending, 43.0);
      out.add(
        DesignPositioned(
          left: OnboardingArt.markCenterX(i) - d / 2,
          top: OnboardingArt.markCenterY - d / 2,
          child: ArtImage(asset, width: d, height: d),
        ),
      );
    }
    return out;
  }

  /// [fit] < 1이면 위쪽 판을 위 가운데를 기준으로 같은 비율로 줄인다.
  static Widget _fitted({
    required double fit,
    required double width,
    required double height,
    required Widget child,
  }) {
    // 줄이든 안 줄이든 **같은 모양의 나무**로 — 바뀌면 안의 입력칸이 새로 만들어져 포커스(자판)를 잃는다.
    // 폭은 늘 화면 폭 — 줄인 판만큼 좁아지면 가운데로 몰려 바탕이 밀리고 왼쪽에 흰 띠가 생겼다(S20, 2026-11-28).
    return SizedBox(
      width: width,
      height: height * fit,
      child: FittedBox(
        fit: BoxFit.contain,
        alignment: Alignment.topCenter,
        child: SizedBox(width: width, height: height, child: child),
      ),
    );
  }

  /// 가운데 한 줄(시안 y [top]) — 단계 화면의 [content]가 쓴다(부제 등).
  static Widget centeredLine(
    double s, {
    required double top,
    required Widget child,
  }) => _centered(s, top: top, child: child);

  /// 회색 안내 글자(부제·안내 줄) — 지정값 RGB 178,178,183. 한 줄로, 길면 줄인다.
  static Widget grayText(String text, double s, {double size = 42}) =>
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          maxLines: 1,
          style: TextStyle(
            color: OnboardingArt.gray,
            fontSize: size * s,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  /// `*` 안내 줄 한 줄(자리 잡기 없이) — 스크롤 칸 안에서 쓴다(STEP 6). [star]가 false면 `*` 없이(프로필 자기소개 편집 시안).
  static Widget bulletText(String text, double s, {bool star = true}) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (star)
        Text(
          '*  ',
          style: TextStyle(
            color: OnboardingArt.gray,
            fontSize: 42 * s,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
      Flexible(
        child: Text(
          text,
          style: TextStyle(
            color: OnboardingArt.gray,
            fontSize: 42 * s,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
      ),
    ],
  );

  /// `*` 안내 줄 — 별표는 [left], 글은 그 오른쪽. 두 줄 글은 둘째 줄을 글 머리에 맞춘다.
  static Widget bullet(
    double s, {
    required double left,
    required double top,
    required String text,
  }) => Positioned(
    left: left * s,
    top: top * s,
    right: 60 * s,
    child: IgnorePointer(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '*  ',
            style: TextStyle(
              color: OnboardingArt.gray,
              fontSize: 42 * s,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                color: OnboardingArt.gray,
                fontSize: 42 * s,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  static Widget _centered(
    double s, {
    required double top,
    required Widget child,
  }) => Positioned(
    left: 40 * s,
    right: 40 * s,
    top: top * s,
    child: Center(child: child),
  );
}
