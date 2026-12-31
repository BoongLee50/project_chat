import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'design_canvas.dart';

/// 흰 팝업들이 함께 쓰는 조각 — 시트([showPopupSheet] · [PopupCanvas])와 버튼([PopupButton]).
///
/// 버튼은 그래픽 소스 `팝업창`의 틀 그림 둘이다(카드 그림 `frame_popup.png`는 2026-12-24부터 쓰지 않는다).
/// 그래서 팝업마다 그리지 않고 여기 것을 쓴다([ConfirmDialog] · [PersonPopup] · 신고).
abstract final class PopupColors {
  static const title = Color(0xFF515152);
  static const message = Color(0xFF4F4E4E);
  static const onBlack = Colors.white;
  static const onWhite = Color(0xFF333A4C);

  /// 이름 + 나이 줄.
  static const name = Color(0xFF6D6D73);

  /// 본문 속 상대 이름(보라).
  static const accent = Color(0xFF996CE6);

  /// 남은 글자 수.
  static const counter = Color(0xFF919198);

  /// 시안의 회색 바탕(153,149,149) = 흰 화면 위 검정 40%.
  static const barrier = Color(0x66000000);
}

/// 팝업 안의 것(글자·버튼·그림·간격)을 시안보다 줄이는 비율 — 가운데 카드일 때의 크기 그대로 화면 폭 전체의
/// 시트에 올리니 너무 커 보였다(사용자 2026-12-31 "20% 정도 줄여줘"). 모든 팝업이 이 값 하나를 쓴다:
/// 자리가 정해진 것은 [PopupCanvas]가, 글을 따라가는 것은 [ConfirmDialog]가 곱한다.
const double popupScale = 0.8;

/// 팝업은 상점까지 모두 **아래에서 올라오는 흰 시트**로 띄운다(수정사항 2026-12-24 · 사용자 "모두 바꿔줘" · 2026-12-31 "전부").
///
/// 폭 전체 · 둥근 윗모서리 80 — [거주 지역]·[프로필 사진 추가]와 같은 모양. 바깥을 누르거나 아래로 끌어내리면
/// 닫히고 값은 `null`이다. 안의 짜임은 [ConfirmDialog]처럼 글을 따라가거나, 자리가 정해진 것은 [PopupCanvas]로.
Future<T?> showPopupSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true, // 다른 시트·탭 위에서 불러도 맨 위에.
      isScrollControlled: true, // 높이는 내용이 정한다(기본은 화면의 9/16까지).
      useSafeArea: true, // 키가 커도 상태바는 덮지 않는다.
      backgroundColor: Colors.white,
      barrierColor: PopupColors.barrier,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(DesignCanvas.px(context, 80)),
        ),
      ),
      builder: builder,
    );

/// [showPopupSheet] 안에서 **자리가 정해진 내용**(942 폭)을 올리는 판.
///
/// 시안 픽셀로 놓으면 [popupScale]만큼 줄여 그린다. 화면이 낮으면 통째로 더 줄인다(스크롤은 두지 않는다 — 고정 화면 규칙). 자판이 올라오면
/// [keepVisible]까지(보내기 버튼 아랫변)는 자판 위에 보이게 올리고, 그 아래는 자판 뒤로 숨긴다.
class PopupCanvas extends StatelessWidget {
  const PopupCanvas({
    super.key,
    required this.height,
    required this.child,
    double? keepVisible,
  }) : keepVisible = keepVisible ?? height;

  static const double width = 942;

  /// 내용 높이(시안 픽셀, 줄이기 전). 아래 여백 70과 제스처 막대 자리는 따로 붙는다.
  final double height;
  final double keepVisible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    double px(double v) => DesignCanvas.px(context, v);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final base = px(70) + MediaQuery.viewPaddingOf(context).bottom;
    return LayoutBuilder(
      builder: (context, box) {
        var k = math.min(popupScale, (box.maxHeight - base) / px(height));
        if (keyboard > 0) {
          k = math.min(k, (box.maxHeight - keyboard - px(30)) / px(keepVisible));
        }
        k = math.max(0.1, k);
        final bottom = math.max(
          base,
          keyboard + px(30) - px(height - keepVisible) * k,
        );
        return SizedBox(
          width: double.infinity,
          height: px(height) * k + bottom,
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: px(width) * k,
              height: px(height) * k,
              child: FittedBox(
                child: SizedBox(
                  width: px(width),
                  height: px(height),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 버튼 틀 그림(742×139, 글자 없음) 위에 폰트로 이름을 얹는다.
class PopupButton extends StatelessWidget {
  const PopupButton.black({super.key, required this.label, required this.onTap})
      : _asset = 'assets/images/scene_popup/button_popup_black.png',
        _textColor = PopupColors.onBlack;

  const PopupButton.white({super.key, required this.label, required this.onTap})
      : _asset = 'assets/images/scene_popup/button_popup_white.png',
        _textColor = PopupColors.onWhite;

  static const double width = 742;
  static const double height = 139;

  final String _asset;
  final Color _textColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    double px(double v) => DesignCanvas.px(context, v);
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: px(width),
          height: px(height),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(child: Image.asset(_asset, fit: BoxFit.fill)),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _textColor,
                  fontSize: px(68),
                  fontWeight: FontWeight.w700,
                  height: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
