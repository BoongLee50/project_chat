import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'design_canvas.dart';

/// 🪟 **공용 확인 팝업** — 이 앱의 "묻고 답 받는" 팝업은 전부 이것 하나로 띄운다(사용자 2026-11-28).
///
/// 그래픽 소스 `팝업창\사진 삭제 팝업`(2026-12-02 판): 카드 `frame_popup.png`(942×1059, **크기 고정**) ·
/// 버튼 틀 둘(`button_popup_black.png` · `button_popup_white.png`, 742×139, 글자 없음) · 시안 `사진제거 팝업창_좌표값.png`.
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

  static const _frameAsset = 'assets/images/scene_popup/frame_popup.png';
  static const double _cardW = 942;
  static const double _cardH = 1059;

  @override
  Widget build(BuildContext context) {
    double px(double v) => DesignCanvas.px(context, v);

    final textChildren = <Widget>[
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
    ];

    // 🪟 카드는 그림 `frame_popup.png`(942×1059) **그 크기 고정**(사용자 2026-12-07).
    // 버튼은 카드 아래에 붙는다(아래 여백 135 · 버튼 사이 62) — [확인] 한 버튼이면 아래 칸 하나만.
    // 글(제목·본문)은 그 위 칸: 제목이 있으면 시안대로 위에서부터, 없으면 칸 가운데.
    // 글이 칸보다 길면 글만 줄인다(카드 크기는 그대로).
    final text = Column(mainAxisSize: MainAxisSize.min, children: textChildren);
    final card = SizedBox(
      width: px(_cardW),
      height: px(_cardH),
      child: Stack(
        children: [
          Positioned.fill(child: Image.asset(_frameAsset, fit: BoxFit.fill)),
          Padding(
            padding: EdgeInsets.fromLTRB(px(70), px(110), px(70), px(135)),
            child: Column(
              children: [
                Expanded(
                  child: Align(
                    alignment: title != null ? Alignment.topCenter : Alignment.center,
                    child: FittedBox(fit: BoxFit.scaleDown, child: SizedBox(width: px(_cardW - 140), child: text)),
                  ),
                ),
                for (var i = 0; i < buttons.length; i++) ...[
                  if (i > 0) SizedBox(height: px(62)),
                  buttons[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );

    // 시안 `사진제거 팝업창_좌표값.png`: 카드 (79, 1395) — 화면 **아래쪽**, 아래 여백 186(2640 캔버스).
    // 화면 분할처럼 창이 낮으면 넘치지 않게 통째로 줄인다(스크롤은 두지 않는다 — 고정 화면 규칙).
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(px(40), px(40), px(40), px(186)),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Material(type: MaterialType.transparency, child: card),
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
