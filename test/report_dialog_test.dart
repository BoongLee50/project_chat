import 'dart:async';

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
import 'package:project_chat/shared/widgets/popup_parts.dart';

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
    testWidgets('신고 팝업: 화면 가운데 · 이유 여섯 ($lang)', (tester) async {
      final ctx = await open(tester, lang);
      final l10n = L10n.of(ctx);
      ReportDialog.show(ctx, targetUserId: 'u1');
      await tester.pumpAndSettle();

      final popup = tester.getRect(find.byKey(popupCardKey));
      expect(popup.center.dx, closeTo(540, 1));
      expect(popup.center.dy, closeTo(1320, 1));
      expect(ReportReason.values, hasLength(6));
      for (final r in ReportReason.values) {
        expect(find.text(r.label(l10n)), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('두 문단 확인 팝업 — 화면 가운데에 뜨고 [아니요]면 false ($lang)', (tester) async {
      final ctx = await open(tester, lang);
      final l10n = L10n.of(ctx);
      for (final (title, text) in [
        (l10n.blockTitle, l10n.blockConfirm),
        (l10n.chatMenuLeave, l10n.chatLeaveConfirm),
      ]) {
        final answer = ConfirmDialog.show(ctx, text, title: title);
        await tester.pumpAndSettle();
        final card = tester.getRect(find.byKey(ConfirmDialog.cardKey));
        final screen = tester.getRect(find.byType(MaterialApp));
        expect((card.center - screen.center).distance, lessThan(1));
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
    var closed = false;
    unawaited(done.whenComplete(() => closed = true));
    await tester.tap(find.text(l10n.reportAction));
    await tester.pumpAndSettle();
    // 신고 창은 닫히고 [신고 완료] 팝업 — [확인]을 눌러야 부른 화면으로 돌아간다(기획서 261228).
    expect(find.byKey(ReportDialog.cardKey), findsNothing);
    expect(
      find.text(keepKoreanWords('신고 내용은 확인 후 필요한 조치를 진행하겠습니다.')),
      findsOneWidget,
    );
    expect(closed, isFalse);
    await tester.tap(find.text(l10n.commonConfirm));
    await tester.pumpAndSettle();
    expect(find.byKey(ConfirmDialog.cardKey), findsNothing);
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
      if (label == l10n.commonYes && actions.error == null) {
        // [차단 완료] 팝업(기획서 261228).
        expect(
          find.text(keepKoreanWords('차단된 사용자와는 메세지 이용이 제한됩니다.')),
          findsOneWidget,
        );
        await tester.tap(find.text(l10n.commonConfirm));
        await tester.pumpAndSettle();
      }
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
