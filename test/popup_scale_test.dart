import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/features/moderation/presentation/widgets/report_dialog.dart';
import 'package:project_chat/features/onboarding/presentation/widgets/photo_pick_sheet.dart';
import 'package:project_chat/l10n/app_localizations.dart';
import 'package:project_chat/shared/widgets/confirm_dialog.dart';
import 'package:project_chat/shared/widgets/popup_parts.dart';

const _dpr = 2.625;

/// 팝업은 짜임이 달라도 **같은 비율로** 줄어 있다(사용자 2026-12-31 "20% 정도").
void main() {
  Future<BuildContext> host(WidgetTester t) async {
    t.view.physicalSize = const Size(1080, 2640);
    t.view.devicePixelRatio = _dpr; // 보통 폰 — 1로 두면 시트 폭 제한(640dp)에 걸린다
    addTearDown(t.view.reset);
    late BuildContext ctx;
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('ko'),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: Builder(
            builder: (c) {
              ctx = c;
              return const Scaffold(body: SizedBox.expand());
            },
          ),
        ),
      ),
    );
    return ctx;
  }

  const button = Size(
    PopupButton.width * popupScale,
    PopupButton.height * popupScale,
  );

  void expectButtons(WidgetTester t, int count) {
    expect(find.byType(PopupButton), findsNWidgets(count));
    for (var i = 0; i < count; i++) {
      final r = t.getRect(find.byType(PopupButton).at(i));
      expect(r.width * _dpr, closeTo(button.width, 0.5));
      expect(r.height * _dpr, closeTo(button.height, 0.5));
      expect(r.center.dx * _dpr, closeTo(540, 1));
    }
  }

  testWidgets('확인 팝업', (t) async {
    final ctx = await host(t);
    ConfirmDialog.show(ctx, '상대방을 차단하시겠습니까?', title: '사용자 차단');
    await t.pumpAndSettle();
    expectButtons(t, 2);
    // 글 왼쪽 끝은 버튼 왼쪽 끝에 맞는다.
    expect(
      t.getRect(find.text('사용자 차단')).left,
      closeTo(t.getRect(find.byType(PopupButton).first).left, 1),
    );
  });

  testWidgets('자리가 정해진 팝업(신고)', (t) async {
    final ctx = await host(t);
    ReportDialog.show(ctx, targetUserId: 'u1');
    await t.pumpAndSettle();
    expectButtons(t, 2);
  });

  testWidgets('사진 추가 창 — 줄 너비는 시안 그대로, 글자는 같은 비율', (t) async {
    final ctx = await host(t);
    PhotoPickSheet.show(ctx);
    await t.pumpAndSettle();
    final l10n = L10n.of(ctx);
    final title = t.widget<Text>(find.text(l10n.onboardingPhotoSheetTitle));
    expect(title.style!.fontSize! * _dpr, closeTo(72 * popupScale, 0.1));
    expect(t.getRect(find.byType(BottomSheet)).bottom * _dpr, closeTo(2640, 1));
    expect(t.takeException(), isNull);
  });
}
