import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'design_canvas.dart';

/// 🪟 **공용 확인 팝업** — 이 앱의 "묻고 답 받는" 팝업은 전부 이것 하나로 띄운다(사용자 2026-11-28).
///
/// 그래픽 소스 `팝업창`(2026-11-28): 버튼 틀 둘(`scene_popup/button_popup_black.png` ·
/// `button_popup_white.png`, 글자 없음) + 시안 `사진 삭제 확인 팝업.png`(1080×2640). 흰 카드는 그림이 없어 코드로 그린다.
///
/// - [show] — **[네] / [아니요] 두 버튼**. 위가 검은 [네], 아래가 흰 [아니요]. [네]면 `true`,
///   [아니요]·바깥 누름·뒤로 가기면 `false`.
/// - [alert] — **[확인] 한 버튼**(검은 버튼). 알리기만 할 때.
///
/// 글자는 전부 폰트(ARB)다 — 버튼 틀에 글자가 없어서 한·일이 문구만으로 바뀐다.
/// 버튼 이름은 기본이 `commonYes`·`commonNo`·`commonConfirm`(네·아니요·확인 / はい·いいえ·確認)이고,
/// 상황에 맞는 말이 따로 있으면 `yesLabel` 등으로 바꿔 넣는다(예: [삭제]) — **그 문구도 ko·ja 둘 다 ARB에.**
///
/// 치수는 시안 픽셀(1080 캔버스) 그대로 [DesignCanvas.px]로 줄인다.
class ConfirmDialog {
  const ConfirmDialog._();

  /// [네] / [아니요] 두 버튼. [네]를 누르면 `true`.
  static Future<bool> show(
    BuildContext context,
    String message, {
    String? title,
    String? yesLabel,
    String? noLabel,
  }) async {
    final l10n = L10n.of(context);
    final ok = await _open<bool>(
      context,
      (ctx) => _PopupCard(
        title: title,
        message: message,
        buttons: [
          _PopupButton.black(
            label: yesLabel ?? l10n.commonYes,
            onTap: () => Navigator.of(ctx).pop(true),
          ),
          _PopupButton.white(
            label: noLabel ?? l10n.commonNo,
            onTap: () => Navigator.of(ctx).pop(false),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  /// [확인] 한 버튼. 알리기만 하고 답은 받지 않는다.
  static Future<void> alert(
    BuildContext context,
    String message, {
    String? title,
    String? okLabel,
  }) {
    final l10n = L10n.of(context);
    return _open<void>(
      context,
      (ctx) => _PopupCard(
        title: title,
        message: message,
        buttons: [
          _PopupButton.black(
            label: okLabel ?? l10n.commonConfirm,
            onTap: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  static Future<T?> _open<T>(
    BuildContext context,
    WidgetBuilder builder,
  ) =>
      showDialog<T>(
        context: context,
        // 시안의 회색 바탕(153,149,149) = 흰 화면 위 검정 40%.
        barrierColor: const Color(0x66000000),
        builder: builder,
      );
}

/// 시안 색.
abstract final class _C {
  static const card = Colors.white;
  static const title = Color(0xFF515152);
  static const message = Color(0xFF4F4E4E);
  static const onBlack = Colors.white;
  static const onWhite = Color(0xFF333A4C);
}

class _PopupCard extends StatelessWidget {
  const _PopupCard({
    required this.title,
    required this.message,
    required this.buttons,
  });

  final String? title;
  final String message;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) {
    double px(double v) => DesignCanvas.px(context, v);

    final children = <Widget>[
      if (title != null) ...[
        Text(
          title!,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _C.title,
            fontSize: px(78),
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        SizedBox(height: px(118)),
      ],
      Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: _C.message,
          fontSize: px(65),
          height: 1.45,
        ),
      ),
      SizedBox(height: px(170)),
      for (var i = 0; i < buttons.length; i++) ...[
        if (i > 0) SizedBox(height: px(62)),
        buttons[i],
      ],
    ];

    // 폰에서는 카드(시안 높이 ~1060)가 화면에 넉넉히 들어간다. 화면 분할처럼 창이 낮으면
    // 넘치지 않게 통째로 줄인다(스크롤은 두지 않는다 — 고정 화면 규칙).
    return Center(
      child: Padding(
        padding: EdgeInsets.all(px(40)),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              // 시안 카드 x 81~1018 · 모서리 약 58.
              width: px(937),
              padding: EdgeInsets.fromLTRB(px(70), px(110), px(70), px(134)),
              decoration: BoxDecoration(
                color: _C.card,
                borderRadius: BorderRadius.circular(px(58)),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: children),
            ),
          ),
        ),
      ),
    );
  }
}

/// 버튼 틀 그림(742×139, 글자 없음) 위에 폰트로 이름을 얹는다.
class _PopupButton extends StatelessWidget {
  const _PopupButton._(this.asset, this.textColor, this.label, this.onTap);

  factory _PopupButton.black({required String label, required VoidCallback onTap}) =>
      _PopupButton._('assets/images/scene_popup/button_popup_black.png', _C.onBlack, label, onTap);

  factory _PopupButton.white({required String label, required VoidCallback onTap}) =>
      _PopupButton._('assets/images/scene_popup/button_popup_white.png', _C.onWhite, label, onTap);

  final String asset;
  final Color textColor;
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
          width: px(742),
          height: px(139),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(child: Image.asset(asset, fit: BoxFit.fill)),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: textColor,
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
