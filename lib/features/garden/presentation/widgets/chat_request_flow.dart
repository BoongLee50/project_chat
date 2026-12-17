import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/api_exception.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/request_message_input.dart';
import '../../../chat/data/models/chat_models.dart';
import '../../../chat/presentation/providers/chat_provider.dart';
import '../../../chat/presentation/widgets/chat_request_dialog.dart';
import '../../../postinfo/data/models/post_info.dart';
import '../../../postinfo/presentation/providers/post_info_provider.dart';

/// 대화 신청 한 바퀴(기획서 261215 4-3) — 무료 횟수 확인 → [대화 신청] → 보내기 → [발송 확인].
///
/// 가든 카드 · 댓글의 `⋯` · 한마디 댓글 · [포스트 정보] · [프로필 보기]가 전부 이 길을 탄다.
/// 상대 정보를 이미 들고 있으면 [info]로 넘긴다(없으면 [userId]로 읽어 온다).
///
/// 막히면(무료 소진 · 차단 · 거절 1일 등) 문장을 [onError]로 돌려준다 — 띄울 자리는 부른 쪽이 안다
/// (시트 위에서 부르면 시트 안에 띄워야 보인다).
Future<void> runChatRequestFlow(
  BuildContext context,
  WidgetRef ref, {
  required String userId,
  required void Function(String message) onError,
  PostInfo? info,
}) async {
  final l10n = L10n.of(context);
  final actions = ref.read(chatActionsProvider);

  final PostInfo target;
  final ChatRequestQuota? quota;
  try {
    // 횟수는 늘 새로 묻는다 — 18시에 다시 채워지므로 들고 있던 "다 씀"은 거짓일 수 있다.
    final asking = ref
        .refresh(chatRequestQuotaProvider.future)
        .then<ChatRequestQuota?>((q) => q, onError: (_) => null);
    target = info ?? await ref.read(postInfoProvider(userId).future);
    quota = await asking;
  } on ApiException catch (e) {
    if (context.mounted) onError(errorMessage(l10n, e));
    return;
  }
  if (!context.mounted) return;

  // 다 썼으면 **팝업을 열기 전에** 말한다([MSG NUM2]) — 한마디를 다 쓰고 나서 막히지 않게.
  if (quota?.exhausted == true) {
    onError(l10n.errorChatRequestFreeExhausted);
    return;
  }

  final message = await showChatRequestDialog(
    context,
    info: target,
    maxLength: quota?.maxLength ?? RequestMessageInput.defaultMax,
  );
  if (message == null || !context.mounted) return;

  final error = await actions.requestChat(target.userId, message);
  if (!context.mounted) return;
  if (error != null) {
    onError(errorMessage(l10n, error));
    return;
  }
  await showChatRequestSent(context);
}
