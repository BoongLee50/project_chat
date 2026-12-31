import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/api_exception.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../postinfo/data/models/post_info.dart';
import '../../../postinfo/presentation/providers/post_info_provider.dart';
import '../providers/friend_provider.dart';
import 'friend_request_dialog.dart';

// 친구 신청 · 수락 한 바퀴(기획서 261228 5-1). 채팅창 `⋯` · [프로필 보기] · 저절로 뜨는 [친구 수락] 팝업이 함께 쓴다.
// 막히면 이유를, 끝나면 완료 팝업을 **여기서 띄운다** — 부른 화면이 또 띄우지 말 것.

/// 신청한다 — [친구 신청] 팝업 → 보내기 → [친구 신청 완료] 팝업. 보냈으면 `true`.
///
/// 상대 정보를 이미 들고 있으면 [info]로 넘긴다(없으면 [userId]로 읽어 온다).
Future<bool> runFriendRequestFlow(
  BuildContext context, {
  required String userId,
  PostInfo? info,
}) async {
  final l10n = L10n.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final navigator = Navigator.of(context); // 기다리는 사이 부른 화면이 사라져도 알리게

  final target = info ?? await _load(container, navigator, l10n, userId);
  if (target == null || !context.mounted) return false;

  final message = await showFriendRequestDialog(context, info: target);
  if (message == null) return false;

  final error = await container
      .read(friendActionsProvider)
      .request(userId, message: message.isEmpty ? null : message);
  if (error != null) {
    _notice(navigator, errorMessage(l10n, error));
    return false;
  }
  // 열려 있는 [프로필 보기]의 버튼이 `신청 대기`로 바뀌게.
  container.invalidate(postInfoProvider(userId));
  if (navigator.mounted) await showFriendRequestSent(navigator.context);
  return true;
}

/// 받은 신청에 답한다 — [친구 수락] 팝업 → [친구 수락 완료]·[친구 신청 거절 완료] 팝업.
///
/// 돌려주는 값: 수락했으면 `true`, 거절했으면 `false`,
/// **답하지 않았거나**(바깥·뒤로 — 거절이 아니다) 실패했으면 `null`.
///
/// **방금 읽은** 상대 정보가 있으면 [info]로 넘긴다(없으면 [userId]로 새로 읽는다).
Future<bool?> runIncomingFriendRequestFlow(
  BuildContext context, {
  required String userId,
  required String friendshipId,
  PostInfo? info,
}) async {
  final l10n = L10n.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final navigator = Navigator.of(context);

  // 상대의 한마디는 방금 생겼다 — [프로필 보기]가 열려 있어 들고 있던 옛 정보를 쓰면 빈칸이 된다.
  if (info == null) container.invalidate(postInfoProvider(userId));
  final target = info ?? await _load(container, navigator, l10n, userId);
  if (target == null || !context.mounted) return null;

  final accept = await showIncomingFriendRequestDialog(context, info: target);
  if (accept == null) return null;

  final actions = container.read(friendActionsProvider);
  final error = accept
      ? await actions.accept(friendshipId)
      : await actions.reject(friendshipId);
  if (error != null) {
    _notice(navigator, errorMessage(l10n, error));
    return null;
  }
  // [프로필 보기]를 열어 둔 채 답했으면 그 화면의 아래 버튼도 바뀌어야 한다.
  container.invalidate(postInfoProvider(userId));
  if (navigator.mounted) {
    await (accept ? showFriendAccepted : showFriendRejected)(navigator.context);
  }
  return accept;
}

Future<PostInfo?> _load(
  ProviderContainer container,
  NavigatorState navigator,
  L10n l10n,
  String userId,
) async {
  try {
    return await container.read(postInfoProvider(userId).future);
  } on ApiException catch (e) {
    _notice(navigator, errorMessage(l10n, e));
    return null;
  }
}

void _notice(NavigatorState navigator, String message) {
  if (navigator.mounted) ConfirmDialog.notice(navigator.context, message);
}
