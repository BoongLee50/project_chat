import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../providers/moderation_provider.dart';

/// [사용자 차단] 팝업 — 기획서 5장 *"차단 안내 팝업"* · 시안 `팝업창/사용자 차단 팝업`(2026-12-16).
///
/// 공용 [ConfirmDialog]의 [네]/[아니요]다. 채팅창 · 친구 관리 · 포스트 정보가 함께 부른다.
class BlockDialog {
  const BlockDialog._();

  /// [네]를 누르고 **차단까지 마쳤으면** [차단 완료] 팝업을 보여 준 뒤 true(기획서 261228 5장 —
  /// 부른 화면이 완료 안내를 또 띄우지 말 것). 실패하면 이유를 안내 팝업으로 말하고 false.
  static Future<bool> show(
    BuildContext context, {
    required String targetUserId,
  }) async {
    final l10n = L10n.of(context);
    final actions = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(moderationActionsProvider);
    final navigator = Navigator.of(context); // 기다리는 사이 부른 화면이 사라져도 이유를 말하게

    final ok = await ConfirmDialog.show(
      context,
      l10n.blockConfirm,
      title: l10n.blockTitle,
    );
    if (!ok) return false;

    final error = await actions.block(targetUserId);
    if (error == null) {
      if (navigator.mounted) {
        await ConfirmDialog.alert(navigator.context, l10n.blockDone);
      }
      return true;
    }
    if (navigator.mounted) {
      ConfirmDialog.notice(navigator.context, errorMessage(l10n, error));
    }
    return false;
  }
}
