import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'design_canvas.dart';

/// 흰 팝업들이 함께 쓰는 조각 — 판([showPopup] · [showPopupSheet] · [PopupCanvas])과 버튼([PopupButton]).
///
/// 버튼은 그래픽 소스 `팝업창`의 틀 그림 둘이다(카드는 무늬 없는 흰 판이라 그림 없이 그린다).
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

/// 팝업 안의 것(글자·버튼·그림·간격)을 시안보다 줄이는 비율(사용자 2026-12-31 "20% 정도 줄여줘").
/// 모든 팝업이 이 값 하나를 쓴다: 자리가 정해진 것은 [PopupCanvas]가, 글을 따라가는 것은 [ConfirmDialog]가 곱한다.
const double popupScale = 0.8;

/// 팝업은 상점까지 모두 **화면 가운데의 흰 카드**로 띄운다(수정사항 20261231 · 사용자 "가운데로 바꿔줘").
///
/// 가운데에서 펼쳐지고, 닫을 때 다시 작아지며 사라진다. 바깥을 누르거나 뒤로 가면 닫히고 값은 `null`이다.
/// 자판이 올라오면 남은 자리의 가운데로 옮긴다. 안의 짜임은 [ConfirmDialog]처럼 글을 따라가거나,
/// 자리가 정해진 것은 [PopupCanvas]로. 줄을 골라 누르는 메뉴는 팝업이 아니라 [showPopupSheet]다.
Future<T?> showPopup<T>(BuildContext context, WidgetBuilder builder) =>
    showGeneralDialog<T>(
      context: context,
      useRootNavigator: true, // 다른 시트·탭 위에서 불러도 맨 위에.
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: PopupColors.barrier,
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, _, _) => _PopupCard(child: Builder(builder: builder)),
      transitionBuilder: (_, animation, _, child) {
        final open = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: open,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.3, end: 1).animate(open),
            child: child,
          ),
        );
      },
    );

class _PopupCard extends StatelessWidget {
  const _PopupCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    double px(double v) => DesignCanvas.px(context, v);
    final safe = MediaQuery.viewPaddingOf(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    // 위아래를 같게 비워야 상태바·제스처 막대 두께가 달라도 화면 한가운데다.
    final edge = math.max(safe.top, safe.bottom) + px(30);
    return Padding(
      padding: EdgeInsets.only(
        top: edge,
        bottom: math.max(edge, keyboard + px(30)),
      ),
      child: Center(
        child: Material(
          key: popupCardKey,
          color: Colors.white,
          borderRadius: BorderRadius.circular(px(80 * popupScale)),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      ),
    );
  }
}

/// 시험용 — 가운데 팝업의 흰 카드를 찾는 열쇠.
@visibleForTesting
const popupCardKey = ValueKey('popup-card');

/// **화면 아래에서 올라오는 흰 시트** — 줄을 골라 누르는 메뉴([showMenuSheet])가 쓴다.
///
/// 폭 전체 · 둥근 윗모서리 80 — [거주 지역]·[프로필 사진 추가]와 같은 모양. 바깥을 누르거나 아래로 끌어내리면
/// 닫히고 값은 `null`이다.
Future<T?> showPopupSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true, // 높이는 내용이 정한다(기본은 화면의 9/16까지).
      useSafeArea: true, // 키가 커도 상태바는 덮지 않는다.
      backgroundColor: Colors.white,
      barrierColor: PopupColors.barrier,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(DesignCanvas.px(context, 80)),
        ),
      ),
      builder: (context) => Container(
        width: double.infinity, // 시트는 내용만큼 좁아진다 — 폭은 늘 화면 전체.
        // 제스처 막대, 또는 아직 내려가는 중인 자판 위로.
        padding: EdgeInsets.only(
          bottom: math.max(
            MediaQuery.viewPaddingOf(context).bottom,
            MediaQuery.viewInsetsOf(context).bottom,
          ),
        ),
        child: Builder(builder: builder),
      ),
    );

/// [showPopup]·[showPopupSheet] 안에서 **자리가 정해진 내용**(942 폭)을 올리는 판.
///
/// 시안 픽셀로 놓으면 [popupScale]만큼 줄여 그린다. 자리가 모자라면(낮은 화면 · 자판) 통째로 더 줄인다
/// (스크롤은 두지 않는다 — 고정 화면 규칙).
class PopupCanvas extends StatelessWidget {
  const PopupCanvas({super.key, required this.height, required this.child});

  static const double width = 942;

  /// 맨 아래 것과 판 아랫변 사이.
  static const double bottomGap = 86;

  /// 내용 높이(시안 픽셀, 줄이기 전). 아래 여백 [bottomGap]은 따로 붙는다.
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    double px(double v) => DesignCanvas.px(context, v);
    return LayoutBuilder(
      builder: (context, box) {
        final k = math.max(
          0.1,
          math.min(popupScale, box.maxHeight / px(height + bottomGap)),
        );
        // 카드에서는 이 크기가 곧 카드 크기이고, 시트에서는 폭이 화면만큼 늘어나 가운데에 놓인다.
        return SizedBox(
          width: px(width) * k,
          height: px(height + bottomGap) * k,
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
