import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/shared/widgets/menu_sheet.dart';

/// 공용 메뉴 — 화면 아래에서 올라온다(사용자 2026-12-31).
void main() {
  const items = [
    MenuSheetItem('pin', '목록 상단 고정', art: MenuArt.pin),
    MenuSheetItem('profile', '프로필 보기', art: MenuArt.profile),
    MenuSheetItem('report', '신고하기', art: MenuArt.report),
    MenuSheetItem('block', '차단하기', art: MenuArt.block),
    MenuSheetItem('unfriend', '친구 해제', art: MenuArt.unfriend),
    MenuSheetItem(
      'leave',
      '아주 길어서 한 줄에 다 들어가지 않는 메뉴 이름 하나',
      icon: Icons.logout,
    ),
  ];

  Future<BuildContext> open(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 2.625; // 보통 폰 — 1이면 시트 폭 제한(640dp)에 걸린다
    addTearDown(tester.view.reset);
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    return ctx;
  }

  for (final size in [const Size(1080, 2640), const Size(1080, 700)]) {
    testWidgets('화면 아래에 붙고 줄이 다 보인다 (${size.height})', (tester) async {
      final ctx = await open(tester, size);
      showMenuSheet(ctx, items);
      await tester.pumpAndSettle();
      // 흰 판 자체를 잰다 — BottomSheet는 판이 좁아져도 화면 폭이다.
      final sheet = tester.getRect(
        find
            .descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(sheet.bottom * 2.625, closeTo(size.height, 0.5));
      expect(sheet.width * 2.625, closeTo(size.width, 0.5));
      for (final item in items) {
        final row = tester.getRect(find.text(item.label));
        expect(row.top, greaterThanOrEqualTo(sheet.top));
        expect(row.bottom, lessThanOrEqualTo(sheet.bottom));
      }
      expect(find.byType(Image), findsNWidgets(5));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('누른 줄의 값을 주고, 바깥을 누르거나 끌어내리면 null', (tester) async {
    final ctx = await open(tester, const Size(1080, 2640));

    var choice = showMenuSheet(ctx, items);
    await tester.pumpAndSettle();
    await tester.tap(find.text('차단하기'));
    await tester.pumpAndSettle();
    expect(await choice, 'block');
    expect(find.byType(BottomSheet), findsNothing);

    choice = showMenuSheet(ctx, items);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(200, 30));
    await tester.pumpAndSettle();
    expect(await choice, isNull);

    choice = showMenuSheet(ctx, items);
    await tester.pumpAndSettle();
    await tester.fling(find.byType(BottomSheet), const Offset(0, 900), 3000);
    await tester.pumpAndSettle();
    expect(await choice, isNull);
  });

  testWidgets('글을 쓰다 메뉴를 열고 닫아도 자판이 다시 뜨지 않는다', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (c) {
              ctx = c;
              return const TextField();
            },
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);

    showMenuSheet(ctx, items);
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
    await tester.tap(find.text('프로필 보기'));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
  });
}
