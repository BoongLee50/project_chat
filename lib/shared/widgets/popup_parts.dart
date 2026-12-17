import 'package:flutter/material.dart';

import 'design_canvas.dart';

/// 흰 팝업들이 함께 쓰는 조각 — 카드([PopupFrame])와 버튼([PopupButton]).
///
/// 그래픽 소스 `팝업창`의 모든 팝업은 **같은 카드 그림 · 같은 버튼 틀 둘**로 되어 있고 높이만 다르다.
/// 그래서 팝업마다 그리지 않고 여기 것을 쓴다([ConfirmDialog] · [PersonPopup]).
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

/// 카드 그림 `frame_popup.png`(942×1059)를 **원하는 높이로** 그린다.
///
/// 위·아래 반쪽을 그대로 쓰고 높이 차이는 가운데 흰 면에서 흡수한다 —
/// 둥근 모서리가 늘거나 찌그러지지 않는다(낮으면 가운데를 덜어 내고, 높으면 흰 면을 채운다).
class PopupFrame extends StatelessWidget {
  const PopupFrame({super.key, required this.height});

  /// 시안 픽셀 높이.
  final double height;

  static const double width = 942;
  static const double imageHeight = 1059;

  static const _asset = 'assets/images/scene_popup/frame_popup.png';

  @override
  Widget build(BuildContext context) {
    double px(double v) => DesignCanvas.px(context, v);
    final w = px(width);
    final full = px(imageHeight);
    final h = px(height);
    Widget img() => Image.asset(_asset, width: w, height: full, fit: BoxFit.fill);
    if (height == imageHeight) return img();

    Widget half(Alignment a) => ClipRect(
          child: OverflowBox(
            alignment: a,
            minHeight: full,
            maxHeight: full,
            child: img(),
          ),
        );
    final part = (h < full ? h : full) / 2;
    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        children: [
          if (h > full)
            // 그림의 좌우 끝 2px은 투명이다. 반쪽과 1px씩 겹쳐 이음매를 없앤다.
            Positioned(
              left: px(2),
              right: px(2),
              top: part - 1,
              bottom: part - 1,
              child: const ColoredBox(color: Colors.white),
            ),
          Positioned(left: 0, right: 0, top: 0, height: part, child: half(Alignment.topCenter)),
          Positioned(left: 0, right: 0, bottom: 0, height: part, child: half(Alignment.bottomCenter)),
        ],
      ),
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
