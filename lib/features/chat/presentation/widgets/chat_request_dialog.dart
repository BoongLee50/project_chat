import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/person_popup.dart';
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
Future<void> showChatRequestSent(BuildContext context) {
  final l10n = L10n.of(context);
  return ConfirmDialog.alert(
    context,
    '${l10n.gardenChatRequestSent}\n\n${l10n.gardenChatRequestSentBody}',
  );
}
