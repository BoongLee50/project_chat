import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/core/error/api_exception.dart';
import 'package:project_chat/core/error/error_messages.dart';
import 'package:project_chat/l10n/app_localizations.dart';

/// 기획서 261228 4-3-1 — 차단당한 것도 거절당한 것도 같은 말로 막는다(왜인지 알리지 않는다).
void main() {
  for (final lang in ['ko', 'ja']) {
    test('차단·거절 1일은 같은 문구 ($lang)', () async {
      final l10n = await L10n.delegate.load(Locale(lang));
      String of(String code) =>
          errorMessage(l10n, ApiException(message: '', code: code));
      expect(of('CHAT_REQUEST_REJECTED_COOLDOWN'), of('CHAT_TARGET_BLOCKED'));
      expect(of('CHAT_TARGET_BLOCKED'), l10n.errorChatTargetBlocked);
    });
  }
}
