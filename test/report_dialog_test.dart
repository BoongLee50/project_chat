import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/core/error/api_exception.dart';
import 'package:project_chat/core/util/korean_wrap.dart';
import 'package:project_chat/features/moderation/data/models/report_reason.dart';
import 'package:project_chat/features/moderation/presentation/providers/moderation_provider.dart';
import 'package:project_chat/features/moderation/presentation/widgets/block_dialog.dart';
import 'package:project_chat/features/moderation/presentation/widgets/report_dialog.dart';
import 'package:project_chat/l10n/app_localizations.dart';
import 'package:project_chat/shared/widgets/confirm_dialog.dart';

/// 서버로 보내지 않고 무엇을 보내려 했는지만 적는다.
class _FakeActions implements ModerationActions {
  final sent = <String>[];
  ApiException? error;

  @override
  Future<ApiException?> report({
    required String targetUserId,
    required String reason,
    String? detail,
  }) async {
    sent.add('report $targetUserId $reason');
    return error;
  }

  @override
  Future<ApiException?> block(String targetUserId) async {
    sent.add('block $targetUserId');
    return error;
  }
}

/// 신고 이유 · 두 문단 확인 팝업(사용자 차단 · 대화방 나가기) — 시안 1080×2640.
void main() {
  late _FakeActions actions;
  setUp(() => actions = _FakeActions());

  Future<BuildContext> open(WidgetTester tester, String lang) async {
    tester.view.physicalSize = const Size(1080, 2640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late BuildContext ctx;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [moderationActionsProvider.overrideWithValue(actions)],
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (c) {
                ctx = c;
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      ),
    );
    return ctx;
  }

  for (final lang in ['ko', 'ja']) {
    testWidgets('신고 팝업: 카드 자리 · 이유 여섯 ($lang)', (tester) async {
      final ctx = await open(tester, lang);
      final l10n = L10n.of(ctx);
      ReportDialog.show(ctx, targetUserId: 'u1');
      await tester.pumpAndSettle();

      final card = tester.getRect(find.byKey(ReportDialog.cardKey));
      expect(card.top, closeTo(217, 2));
      expect(card.size, const Size(942, 2237));
      expect(ReportReason.values, hasLength(6));
      for (final r in ReportReason.values) {
        expect(find.text(r.label(l10n)), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('두 문단 확인 팝업 — 화면 아래에 붙고 [아니요]면 false ($lang)', (tester) async {
      final ctx = await open(tester, lang);
      final l10n = L10n.of(ctx);
      for (final (title, text) in [
        (l10n.blockTitle, l10n.blockConfirm),
        (l10n.chatMenuLeave, l10n.chatLeaveConfirm),
      ]) {
        final answer = ConfirmDialog.show(ctx, text, title: title);
        await tester.pumpAndSettle();
        final card = tester.getRect(find.byKey(ConfirmDialog.cardKey));
        expect(card.bottom, tester.getRect(find.byType(MaterialApp)).bottom);
        expect(find.text(title), findsWidgets);
        expect(tester.takeException(), isNull);
        await tester.tap(find.text(l10n.commonNo));
        await tester.pumpAndSettle();
        expect(await answer, isFalse);
      }
    });
  }

  testWidgets('안 고르고 [신고하기] — 닫히지 않고 이유를 말한다', (tester) async {
    final ctx = await open(tester, 'ko');
    final l10n = L10n.of(ctx);
    ReportDialog.show(ctx, targetUserId: 'u1');
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.reportAction));
    await tester.pumpAndSettle();
    expect(find.byKey(ReportDialog.cardKey), findsOneWidget);
    expect(find.byKey(ConfirmDialog.cardKey), findsOneWidget);
    // [확인]은 안내만 닫고 신고 창은 남긴다.
    await tester.tap(find.text(l10n.commonConfirm));
    await tester.pumpAndSettle();
    expect(find.byKey(ConfirmDialog.cardKey), findsNothing);
    expect(find.byKey(ReportDialog.cardKey), findsOneWidget);
  });

  testWidgets('바깥을 누르면 닫히고, 카드를 누르면 안 닫힌다', (tester) async {
    final ctx = await open(tester, 'ko');
    final l10n = L10n.of(ctx);
    ReportDialog.show(ctx, targetUserId: 'u1');
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.reportTitle));
    await tester.pumpAndSettle();
    expect(find.byKey(ReportDialog.cardKey), findsOneWidget);
    await tester.tapAt(const Offset(540, 60));
    await tester.pumpAndSettle();
    expect(find.byKey(ReportDialog.cardKey), findsNothing);
  });

  testWidgets('이유를 고르고 [신고하기] — 사유 코드를 보내고 true', (tester) async {
    final ctx = await open(tester, 'ko');
    final l10n = L10n.of(ctx);
    final done = ReportDialog.show(ctx, targetUserId: 'u1');
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.reportReasonFalseInfo));
    await tester.pump();
    await tester.tap(find.text(l10n.reportAction));
    await tester.pumpAndSettle();
    expect(await done, isTrue);
    expect(actions.sent, ['report u1 FALSE_INFO']);
  });

  testWidgets('[사용자 차단] — [네]만 차단하고, 실패하면 이유를 말하고 false', (tester) async {
    final ctx = await open(tester, 'ko');
    final l10n = L10n.of(ctx);
    Future<bool> answer(String label) async {
      final done = BlockDialog.show(ctx, targetUserId: 'u1');
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      return done;
    }

    expect(await answer(l10n.commonNo), isFalse);
    expect(actions.sent, isEmpty);
    expect(await answer(l10n.commonYes), isTrue);
    expect(actions.sent, ['block u1']);
    actions.error = const ApiException(code: 'USER_NOT_FOUND', message: '');
    expect(await answer(l10n.commonYes), isFalse);
    expect(find.text(keepKoreanWords(l10n.errorUserNotFound)), findsOneWidget);
  });
}
