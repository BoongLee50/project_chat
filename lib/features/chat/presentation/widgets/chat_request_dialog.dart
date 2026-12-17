import 'package:flutter/material.dart';

import '../../../../core/util/korean_wrap.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../../../shared/widgets/person_popup.dart';
import '../../../../shared/widgets/popup_parts.dart';
import '../../../../shared/widgets/request_message_input.dart';
import '../../../postinfo/data/models/post_info.dart';
import '../../../profile/data/models/profile_catalog.dart';
import '../../data/models/chat_models.dart';

// 대화 신청에 쓰는 팝업 셋(기획서 261215 4-3 · 그래픽 소스 `팝업창`, 2026-12-16).
// 보내는 순서(무료 횟수 확인 → 팝업 → 보내기 → 확인)는 가든의 `runChatRequestFlow`가 맡는다.

/// **[대화 신청]** — 쓴 한마디를 돌려준다. **비어 있을 수 있다**(시안 "(선택)"), 그만두면 `null`.
Future<String?> showChatRequestDialog(
  BuildContext context, {
  required PostInfo info,
  int maxLength = RequestMessageInput.defaultMax,
}) {
  final l10n = L10n.of(context);
  return PersonPopup.compose(
    context,
    person: PopupPerson(
      nickname: info.nickname,
      age: info.age,
      region: info.regions.isEmpty
          ? null
          : ProfileCatalog.regionLabel(l10n, info.regions.first),
      photoUrl: info.profilePhotoUrl,
      female: info.gender != 'MALE',
    ),
    title: l10n.gardenChatRequestShort,
    body: l10n.gardenChatRequestAsk(info.nickname),
    hint: l10n.gardenChatRequestHint,
    sendLabel: l10n.gardenChatRequestShort,
    closeLabel: l10n.gardenChatRequestLeave,
    maxLength: maxLength,
  );
}

/// **[대화 요청 수락]** — [대화 수락]이면 `true`, [나가기]·바깥·뒤로면 그 밖의 값(**거절이 아니다**).
Future<bool?> showIncomingChatRequest(
  BuildContext context,
  ChatRequest request,
) {
  final l10n = L10n.of(context);
  final region = request.partnerRegion;
  return PersonPopup.incoming(
    context,
    person: PopupPerson(
      nickname: request.partnerNickname,
      age: request.partnerAge,
      region: region == null ? null : ProfileCatalog.regionLabel(l10n, region),
      photoUrl: request.partnerPhotoUrl,
      female: request.partnerGender != 'MALE',
    ),
    title: l10n.gardenChatIncomingTitle,
    body: l10n.gardenChatIncomingBody(request.partnerNickname),
    highlight: request.partnerNickname,
    message: request.message,
    acceptLabel: l10n.gardenChatIncomingAccept,
    declineLabel: l10n.gardenChatRequestLeave,
  );
}

/// **[대화 신청 발송 확인]** — 보낸 뒤의 안내, [확인] 하나.
///
/// 📌 12-07에는 토스트였다(공통 규칙 "알림은 토스트"). 261215가 **팝업으로 하라고 시안까지 줬다.**
Future<void> showChatRequestSent(BuildContext context) => showDialog<void>(
  context: context,
  barrierColor: PopupColors.barrier,
  builder: (_) => const _SentCard(),
);

/// 시안 `대화 신청 확인 팝업창_좌표값.png` — 카드 높이 695, 글 (109, 99)·(109, 244), 버튼 (84, 453).
/// 확인 메시지 양식(602)과 높이·글 자리가 달라 `ConfirmDialog.alert`로는 안 된다.
class _SentCard extends StatelessWidget {
  const _SentCard();

  static const double _height = 695;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    double px(double v) => DesignCanvas.px(context, v);

    // 글이 칸보다 길면 글만 줄인다. [oneLine]은 접지 않고 줄인다 — 접히면 높이에 걸려 글이 확 작아진다.
    Widget text(
      double top,
      double height,
      String value, {
      bool oneLine = false,
    }) => Positioned(
      left: px(109),
      top: px(top),
      width: px(PopupFrame.width - 109 - 80),
      height: px(height),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: oneLine
                ? double.infinity
                : px(PopupFrame.width - 109 - 80),
          ),
          child: Text(
            keepKoreanWords(value),
            style: TextStyle(
              color: PopupColors.message,
              fontSize: px(65),
              height: 1.1,
            ),
          ),
        ),
      ),
    );

    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(px(40), px(40), px(40), px(186)),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Material(
            type: MaterialType.transparency,
            child: SizedBox(
              width: px(PopupFrame.width),
              height: px(_height),
              child: Stack(
                children: [
                  const Positioned.fill(child: PopupFrame(height: _height)),
                  text(91, 80, l10n.gardenChatRequestSent, oneLine: true),
                  text(236, 200, l10n.gardenChatRequestSentBody),
                  Positioned(
                    left: px(84),
                    top: px(453),
                    child: PopupButton.black(
                      label: l10n.commonConfirm,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
