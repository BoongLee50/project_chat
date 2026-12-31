import 'package:flutter/widgets.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/person_popup.dart';
import '../../../postinfo/data/models/post_info.dart';
import '../../../profile/data/models/profile_catalog.dart';

// 친구 신청에 쓰는 팝업 둘(기획서 261215 5-1 · 그래픽 소스 `팝업창`, 2026-12-16).
// 모양은 공용 틀 [PersonPopup]이 그린다 — 여기서는 글자와 상대만 넣는다.
// 신청·수락을 끝까지 하려면 `friend_request_flow.dart`를 쓴다(완료 팝업까지).

/// **[친구 신청]** — 쓴 한마디를 돌려준다. **비어 있을 수 있다**(시안 "(선택)"), 그만두면 `null`.
///
/// 한마디는 대화 신청과 **같은 규칙**이다(100자 · 줄바꿈 불가) — 길이는 서버가 잰다
/// (`app.friend.request-message-max-length`).
Future<String?> showFriendRequestDialog(
  BuildContext context, {
  required PostInfo info,
}) {
  final l10n = L10n.of(context);
  return PersonPopup.compose(
    context,
    person: _person(l10n, info),
    title: l10n.friendRequestTitle,
    body: l10n.friendRequestPrompt,
    hint: l10n.friendRequestHint,
    sendLabel: l10n.friendRequestTitle,
    closeLabel: l10n.friendRequestLeave,
  );
}

/// **[친구 수락]** — [친구 수락]이면 `true`, [거절]이면 `false`.
///
/// 🚨 바깥·뒤로 가기는 `null` — **거절이 아니다.** 신청은 [받은 신청]에 그대로 남는다.
/// 상대가 한마디를 안 썼으면 메시지 칸은 빈 채로 둔다(상대가 하지 않은 말을 채워 넣지 않는다).
Future<bool?> showIncomingFriendRequestDialog(
  BuildContext context, {
  required PostInfo info,
}) {
  final l10n = L10n.of(context);
  return PersonPopup.incoming(
    context,
    person: _person(l10n, info),
    title: l10n.friendRequestIncomingTitle,
    body: l10n.friendRequestIncomingBody(info.nickname),
    highlight: info.nickname,
    message: info.friendRequestMessage ?? '',
    acceptLabel: l10n.friendRequestIncomingAccept,
    declineLabel: l10n.commonReject,
  );
}

/// [친구 신청 완료] — 신청을 보낸 뒤(기획서 261228 5-1). [runFriendRequestFlow]가 스스로 띄운다.
Future<void> showFriendRequestSent(BuildContext context) =>
    ConfirmDialog.alert(context, L10n.of(context).friendRequestDone);

/// [친구 수락 완료] — 받은 신청을 수락한 뒤. [runIncomingFriendRequestFlow]가 스스로 띄운다.
Future<void> showFriendAccepted(BuildContext context) =>
    ConfirmDialog.alert(context, L10n.of(context).friendAcceptDone);

/// [친구 신청 거절 완료] — 받은 신청을 거절한 뒤(기획서 261228 7-2). [runIncomingFriendRequestFlow]가 스스로 띄운다.
Future<void> showFriendRejected(BuildContext context) =>
    ConfirmDialog.alert(context, L10n.of(context).friendRejectDone);

/// [친구 해제]를 묻는다. [네]면 `true`.
Future<bool> showUnfriendAsk(BuildContext context) {
  final l10n = L10n.of(context);
  return ConfirmDialog.show(
    context,
    l10n.friendUnfriendAsk,
    title: l10n.postInfoMenuUnfriend,
  );
}

/// [친구 해제 완료]
Future<void> showUnfriended(BuildContext context) =>
    ConfirmDialog.alert(context, L10n.of(context).friendUnfriendDone);

PopupPerson _person(L10n l10n, PostInfo info) => PopupPerson(
  nickname: info.nickname,
  age: info.age,
  region: info.regions.isEmpty
      ? null
      : ProfileCatalog.regionLabel(l10n, info.regions.first),
  photoUrl: info.profilePhotoUrl,
  female: info.gender != 'MALE',
);
