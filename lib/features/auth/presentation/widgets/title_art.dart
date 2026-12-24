import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/app.dart';
import '../../../../shared/widgets/design_canvas.dart';

/// 타이틀(로그인) 화면 그림 — `그래픽 소스\로그인 화면\타이틀 화면`(2026-11-21 · 새 판 12-23).
///
/// 🇰🇷/🇯🇵 **기기 언어가 곧 나라다**(사용자 결정 2026-11-21) — 한국어면 카카오 · 애플 · 구글,
/// 그 밖(일본어 · 기본값)은 라인 · 애플 · 구글. 글자가 든 그림(타이틀 · 애플 · 구글)은
/// 같은 이름으로 `ja/`에 일본어판이 있다(`DesignCanvas.localizedAssets`).
/// 카카오와 라인은 **언어 변형이 아니라 나라마다 다른 버튼**이라 국기처럼 전달 이름 그대로 둔다
/// (`button_kakao_kr.png` · `button_line_jp.png` — 대조 도구 `COUNTRY_PREFIXES`).
abstract final class TitleArt {
  static const _dir = 'assets/images/scene_login/title';

  /// 배경(1080×2640, 하늘색 → 보라 그러데이션 · 글자 없음 — 두 나라 공용).
  static const background = '$_dir/back_main_login.png';

  /// 달 말풍선 + `달빛톡` / 「月あかりトーク」 — 한국어 444×421, 일본어 674×402.
  static const title = '$_dir/title_appmain.png';
  static const titleSize = Size(444, 421);
  static const titleSizeJa = Size(674, 402);

  /// 타이틀 왼쪽 — 한국어 315 · 일본어 202(두 상태 같다).
  static double titleLeft(bool ja) => ja ? 202 : 315;

  /// [로그인 선택] 상태의 타이틀 윗변(두 나라 같다).
  static const titleTopLogin = 746.0;

  /// [자동 로그인] 상태(저장된 토큰을 확인하는 동안) — 버튼 없이 타이틀만(두 나라 같다).
  static const titleTopAuto = 989.0;

  static const buttonKakao = '$_dir/button_kakao_kr.png'; // 780×137, 한국만
  static const buttonLine = '$_dir/button_line_jp.png'; // 780×142, 일본만
  static const buttonApple = '$_dir/button_apple.png'; // 780×136, 한·일
  static const buttonGoogle = '$_dir/button_google.png'; // 780×136, 한·일

  static const buttonLeft = 148.0;
  static const buttonWidth = 780.0;

  /// 버튼 세 칸의 윗변(시안 148,1664 · 148,1851 · 148,2046).
  static const buttonTops = [1664.0, 1851.0, 2046.0];

  /// 아래 안내(`로그인 방법을 선택해 주세요`)의 윗변 — 글자(폰트)다.
  /// 시안 231,2431은 **글자가 보이는** 윗변이라, 글 상자 윗변은 글자 가운데가 시안과 맞게 옮긴 값이다.
  static double noticeTop(bool ja) => ja ? 2435 : 2420;

  /// 안내 글 크기 — 시안에서 잰 글 너비(한 617 · 일 611)에 맞춘 값.
  static double noticeSize(bool ja) => ja ? 41 : 51;
}

/// 타이틀 화면의 **판** — 1080×2640 시안을 화면에 `cover`로 맞추고(넘치는 쪽은 가운데를 남기고 자른다),
/// 그 위에 시안 좌표 그대로 얹는다. 고정 화면이라 스크롤하지 않는다(공통 규칙 §5).
///
/// [builder]는 시안 좌표 → 화면 좌표 변환기([TitlePlace])를 받아 `Positioned` 목록을 돌려준다.
class TitleFrame extends StatelessWidget {
  const TitleFrame({super.key, required this.builder});

  final List<Widget> Function(BuildContext context, TitlePlace place) builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final place = TitlePlace(box.biggest);
        // 배경 위쪽이 밝은 하늘색(12-23 판)이라 상태바 글자만 어둡게 — 아래(제스처 막대)는 보라라 밝은 채로.
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: DalbittokApp.systemBars.copyWith(
            statusBarIconBrightness: Brightness.dark, // 안드로이드
            statusBarBrightness: Brightness.light, // iOS
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                TitleArt.background,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                filterQuality: FilterQuality.medium,
              ),
              ...builder(context, place),
            ],
          ),
        );
      },
    );
  }
}

/// 시안 좌표(1080×2640) → 화면 좌표. 배경이 `cover` + 가운데 정렬로 그려지는 것과 **같은 셈**이다.
class TitlePlace {
  TitlePlace(this.screen)
    : scale =
          (screen.width / DesignCanvas.width) >
              (screen.height / DesignCanvas.height)
          ? screen.width / DesignCanvas.width
          : screen.height / DesignCanvas.height;

  final Size screen;

  /// 시안 1px → 화면 논리px.
  final double scale;

  double get _dx => (DesignCanvas.width * scale - screen.width) / 2;
  double get _dy => (DesignCanvas.height * scale - screen.height) / 2;

  double x(double designX) => designX * scale - _dx;
  double y(double designY) => designY * scale - _dy;

  /// 시안 좌표에 그림 한 장을 얹는다.
  Widget art(
    String asset, {
    required double left,
    required double top,
    required Size size,
  }) => Positioned(
    left: x(left),
    top: y(top),
    child: ArtImage(
      asset,
      width: size.width,
      height: size.height,
      scale: scale,
    ),
  );
}
