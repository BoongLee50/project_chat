import 'package:flutter/material.dart';

import '../../core/util/korean_wrap.dart';
import '../../l10n/app_localizations.dart';
import 'design_canvas.dart';
import 'popup_parts.dart';

/// 🪟 **공용 확인 팝업** — 이 앱의 "묻고 답 받는" 팝업은 전부 이것 하나로 띄운다(사용자 2026-11-28).
///
/// 🔁 **화면 가운데의 흰 카드**다([showPopup] — 수정사항 20261231). 바깥을 누르거나 뒤로 가면 닫힌다.
/// 높이는 글 길이를 따라간다.
///
/// - [show] — **[네] / [아니요] 두 버튼**. 위가 검은 [네], 아래가 흰 [아니요]. [네]면 `true`,
///   [아니요]·바깥 누름·뒤로 가기면 `false`.
/// - [ask] — [show]와 같은 팝업인데 **바깥 누름·뒤로 가기를 `null`로 구별**한다. [아니요]가 무언가를 버릴 때 쓴다.
/// - [alert] — **[확인] 한 버튼**(검은 버튼). 알리기만 할 때.
/// - [notice] — **안내 메시지**(예전의 토스트). 수정사항 12-23 *"팝업창의 확인 메세지 양식 적용"* ·
///   사용자 2026-12-24 *"모두 바꾸기"* — 스낵바는 이제 쓰지 않는다. 모양은 [alert]와 같다.
/// - 제목·본문은 버튼 왼쪽 끝에 맞춘 왼쪽 정렬(제목 크기는 사진 추가 창과 같다), 본문의 `\n\n`은 문단 사이를 띄운다.
///
/// 글자는 전부 폰트(ARB)다 — 버튼 틀에 글자가 없어서 한·일이 문구만으로 바뀐다.
/// 버튼 이름은 기본이 `commonYes`·`commonNo`·`commonConfirm`(네·아니요·확인 / はい·いいえ·確認)이고,
/// 상황에 맞는 말이 따로 있으면 `yesLabel` 등으로 바꿔 넣는다(예: [삭제]) — **그 문구도 ko·ja 둘 다 ARB에.**
///
/// 치수는 1080 캔버스 픽셀을 [DesignCanvas.px]로 줄이고, 다른 팝업과 같게 [popupScale]을 곱한다.
class ConfirmDialog {
  const ConfirmDialog._();

  /// 시험용 — 흰 판을 찾는 열쇠.
  @visibleForTesting
  static const cardKey = ValueKey('confirm-dialog-card');

  /// [네] / [아니요] 두 버튼. [네]를 누르면 `true`.
  static Future<bool> show(
    BuildContext context,
    String message, {
    String? title,
    String? yesLabel,
    String? noLabel,
  }) async =>
      await ask(
        context,
        message,
        title: title,
        yesLabel: yesLabel,
        noLabel: noLabel,
      ) ??
      false;

  /// [네] `true` · [아니요] `false` · **답하지 않고 닫으면(바깥 누름·뒤로 가기) `null`**.
  static Future<bool?> ask(
    BuildContext context,
    String message, {
    String? title,
    String? yesLabel,
    String? noLabel,
  }) {
    final l10n = L10n.of(context);
    return showPopup<bool>(
      context,
      (ctx) => _PopupBody(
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
  }

  /// [확인] 한 버튼. 알리기만 하고 답은 받지 않는다.
  static Future<void> alert(
    BuildContext context,
    String message, {
    String? title,
    String? okLabel,
  }) {
    final l10n = L10n.of(context);
    return showPopup<void>(
      context,
      (ctx) => _PopupBody(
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

  /// **안내 메시지** — [확인] 하나짜리. 막힌 이유 · 오류 · "저장했어요"가 전부 이것이다.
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
    return _noticeClosed = showPopup<void>(
      context,
      (ctx) => _NoticeScope(
        onGone: () => _forgetNotice(text),
        child: ValueListenableBuilder<String>(
          valueListenable: text,
          builder: (_, value, _) => _PopupBody(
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

class _PopupBody extends StatelessWidget {
  const _PopupBody({
    required this.title,
    required this.message,
    required this.buttons,
  });

  final String? title;
  final String message;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) {
    double px(double v) => DesignCanvas.px(context, v * popupScale);
    final body = TextStyle(
      color: PopupColors.message,
      fontSize: px(58),
      height: 1.35,
    );

    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Text(
            title!,
            style: TextStyle(
              color: PopupColors.title,
              fontSize: px(72),
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          SizedBox(height: px(48)),
        ],
        for (final (i, part) in message.split('\n\n').indexed) ...[
          if (i > 0) SizedBox(height: px(40)),
          Text(keepKoreanWords(part), style: body),
        ],
      ],
    );

    return SizedBox(
      key: ConfirmDialog.cardKey,
      width: px(PopupCanvas.width),
      child: Padding(
        padding: EdgeInsets.only(top: px(86), bottom: px(PopupCanvas.bottomGap)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 화면 분할처럼 창이 낮으면 글만 줄인다(스크롤은 두지 않는다 — 고정 화면 규칙).
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                // 버튼과 같은 폭 — 글 왼쪽 끝이 버튼 왼쪽 끝에 맞는다.
                child: SizedBox(width: px(PopupButton.width), child: text),
              ),
            ),
            SizedBox(height: px(80)),
            for (var i = 0; i < buttons.length; i++) ...[
              if (i > 0) SizedBox(height: px(32)),
              SizedBox(
                width: px(PopupButton.width),
                height: px(PopupButton.height),
                child: FittedBox(child: buttons[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
