import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/util/korean_wrap.dart';
import '../../l10n/app_localizations.dart';
import 'design_canvas.dart';
import 'popup_parts.dart';

/// 🪟 **공용 확인 팝업** — 이 앱의 "묻고 답 받는" 팝업은 전부 이것 하나로 띄운다(사용자 2026-11-28).
///
/// 그래픽 소스 `팝업창\사진 삭제 팝업`(2026-12-02 판): 카드 `frame_popup.png`(942×1059, **크기 고정**) ·
/// 버튼 틀 둘(`button_popup_black.png` · `button_popup_white.png`, 742×139, 글자 없음) · 시안 `사진제거 팝업창_좌표값.png`.
///
/// - [show] — **[네] / [아니요] 두 버튼**. 위가 검은 [네], 아래가 흰 [아니요]. [네]면 `true`,
///   [아니요]·바깥 누름·뒤로 가기면 `false`.
/// - [alert] — **[확인] 한 버튼**(검은 버튼). 알리기만 할 때.
///   제목이 없으면 **확인 메시지 양식**(짧은 카드 942×602, 2026-12-09), 제목이 있으면 보통 카드.
/// - [notice] — **안내 메시지**(예전의 토스트). 수정사항 12-23 *"팝업창의 확인 메세지 양식 적용"* ·
///   사용자 2026-12-24 *"모두 바꾸기"* — 스낵바는 이제 쓰지 않는다. 모양은 [alert]의 짧은 카드.
/// - 🆕 제목이 있고 본문이 **두 문단**(`\n\n`으로 가름)이면 키 큰 카드 942×1169에 왼쪽 맞춤 —
///   시안 `팝업창/사용자 차단 팝업` · `대화방 나가기 팝업`(2026-12-16).
///
/// 글자는 전부 폰트(ARB)다 — 버튼 틀에 글자가 없어서 한·일이 문구만으로 바뀐다.
/// 버튼 이름은 기본이 `commonYes`·`commonNo`·`commonConfirm`(네·아니요·확인 / はい·いいえ·確認)이고,
/// 상황에 맞는 말이 따로 있으면 `yesLabel` 등으로 바꿔 넣는다(예: [삭제]) — **그 문구도 ko·ja 둘 다 ARB에.**
///
/// 치수는 시안 픽셀(1080 캔버스) 그대로 [DesignCanvas.px]로 줄인다.
class ConfirmDialog {
  const ConfirmDialog._();

  /// 시험용 — 카드 상자를 찾는 열쇠.
  @visibleForTesting
  static const cardKey = ValueKey('confirm-dialog-card');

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
          PopupButton.black(
            label: yesLabel ?? l10n.commonYes,
            onTap: () => Navigator.of(ctx).pop(true),
          ),
          PopupButton.white(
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
          PopupButton.black(
            label: okLabel ?? l10n.commonConfirm,
            onTap: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  static ValueNotifier<String>? _noticeText;
  static Future<void>? _noticeClosed;

  /// **안내 메시지** — [확인] 하나짜리 짧은 카드. 막힌 이유 · 오류 · "저장했어요"가 전부 이것이다.
  ///
  /// 한 번에 **하나만** 뜬다. 떠 있는 동안 또 부르면 새로 쌓지 않고 글만 바꾼다
  /// (글자 수를 넘긴 채 계속 치면 글자마다 불린다). 돌려주는 값은 닫힐 때 끝난다.
  ///
  /// 🚨 토스트와 달리 **화면 위의 창**이다 — 띄운 다음 바로 `Navigator.pop()`을 하면 이 창이 닫힌다.
  /// 화면도 닫아야 하면 `await`한 뒤 닫거나, 먼저 닫고 `navigator.context`로 띄울 것.
  static Future<void> notice(BuildContext context, String message) {
    final open = _noticeText;
    if (open != null) {
      open.value = message;
      return _noticeClosed!;
    }
    final text = _noticeText = ValueNotifier(message);
    final l10n = L10n.of(context);
    return _noticeClosed = _open<void>(
      context,
      (ctx) => _NoticeScope(
        onGone: () => _forgetNotice(text),
        child: ValueListenableBuilder<String>(
          valueListenable: text,
          builder: (_, value, _) => _PopupCard(
            title: null,
            message: value,
            buttons: [
              PopupButton.black(
                label: l10n.commonConfirm,
                onTap: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      ),
    ).whenComplete(() => _forgetNotice(text));
  }

  static void _forgetNotice(ValueNotifier<String> text) {
    if (identical(_noticeText, text)) _noticeText = null;
  }

  static Future<T?> _open<T>(
    BuildContext context,
    WidgetBuilder builder,
  ) =>
      showDialog<T>(
        context: context,
        barrierColor: PopupColors.barrier,
        builder: builder,
      );
}

/// 창이 닫히지 않고 **통째로 사라진 때**(로그아웃으로 화면이 갈리는 등)도 [ConfirmDialog.notice]가 다시 뜰 수 있게 알린다.
class _NoticeScope extends StatefulWidget {
  const _NoticeScope({required this.onGone, required this.child});

  final VoidCallback onGone;
  final Widget child;

  @override
  State<_NoticeScope> createState() => _NoticeScopeState();
}

class _NoticeScopeState extends State<_NoticeScope> {
  @override
  void dispose() {
    widget.onGone();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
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

  static const double _cardW = PopupFrame.width;

  /// 카드 그림 그대로의 높이 — [네]/[아니요] · 제목이 있는 팝업.
  static const double _fullH = PopupFrame.imageHeight;

  /// 🆕 **확인 메시지 팝업**(제목 없는 [확인] 한 버튼) — 시안 `팝업창/확인 메세지 팝업/확인 메세지 팝업 양식.png`
  /// (2026-12-09, 938×602). 기획서 261207 2장: "확인 메시지 팝업은 기본적으로 이 형식".
  static const double _shortH = 602;

  /// 🆕 **두 문단 팝업**(사용자 차단 · 대화방 나가기) — 시안 카드 (79, 1285)~2454.
  static const double _tallH = 1169;

  /// 제목 + 두 문단이면 키 큰 카드.
  bool get _tall => title != null && message.contains('\n\n');

  /// 제목 없는 한 버튼이면 짧은 카드.
  bool get _short => title == null && buttons.length == 1;

  @override
  Widget build(BuildContext context) {
    double px(double v) => DesignCanvas.px(context, v);
    final cardH = _short ? _shortH : (_tall ? _tallH : _fullH);
    // 글 칸의 좌우 여백. 두 문단은 시안 왼쪽 189(카드 안 110)에 맞춰 왼쪽만 더 들인다.
    final side = _tall ? 40.0 : 70.0;

    final body = TextStyle(
      color: PopupColors.message,
      fontSize: px(65),
      height: 1.1,
    );

    final textChildren = <Widget>[
      if (title != null) ...[
        Text(
          title!,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: PopupColors.title,
            fontSize: px(78),
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        SizedBox(height: px(129)),
      ],
      // 시안 양식: 여러 줄이면 **줄은 왼쪽 맞춤, 글 덩어리는 가운데**(가장 긴 줄 폭으로 감싼다).
      // 한 줄이면 그냥 가운데다. 줄 간격 71(글자 65) — 양식 두 줄에서 잰 값.
      if (_tall)
        for (final (i, part) in message.split('\n\n').indexed)
          Padding(
            // 첫 문단 1618 → 둘째 1742(한 줄 71 + 사이 53).
            padding: EdgeInsets.only(left: px(110 - side), top: i == 0 ? 0 : px(53)),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(keepKoreanWords(part), style: body),
            ),
          )
      else
        Text(
          keepKoreanWords(message),
          textAlign: TextAlign.start,
          textWidthBasis: TextWidthBasis.longestLine,
          style: body,
        ),
    ];

    // 🪟 카드는 그림 `frame_popup.png` — 크기 고정(사용자 2026-12-07): 보통 942×1059,
    // 확인 메시지(제목 없는 한 버튼)만 양식대로 942×602(사용자 2026-12-09).
    // 버튼은 카드 아래에 붙는다(아래 여백 135 · 짧은 카드는 118 · 버튼 사이 62).
    // 글(제목·본문)은 그 위 칸: 제목이 있으면 시안대로 위에서부터, 없으면 칸 가운데.
    // 글이 칸보다 길면 글만 줄인다(카드 크기는 그대로).
    final text = Column(mainAxisSize: MainAxisSize.min, children: textChildren);
    final card = SizedBox(
      key: ConfirmDialog.cardKey,
      width: px(_cardW),
      height: px(cardH),
      child: Stack(
        children: [
          Positioned.fill(child: PopupFrame(height: cardH)),
          Padding(
            // 짧은 카드: 양식의 글 덩어리 가운데(≈180)가 버튼 위 칸 가운데에 오도록 위 여백을 작게.
            padding: _short
                ? EdgeInsets.fromLTRB(px(70), px(14), px(70), px(118))
                : EdgeInsets.fromLTRB(px(side), px(110), px(side), px(135)),
            child: Column(
              children: [
                Expanded(
                  child: Align(
                    alignment: title != null ? Alignment.topCenter : Alignment.center,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(width: px(_cardW - side * 2), child: text),
                    ),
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
        // 글을 치다가 뜨면 자판이 내려가는 동안에도 자판에 가리지 않게.
        padding: EdgeInsets.fromLTRB(
          px(40),
          px(40),
          px(40),
          math.max(px(186), MediaQuery.viewInsetsOf(context).bottom + px(40)),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Material(type: MaterialType.transparency, child: card),
        ),
      ),
    );
  }
}
