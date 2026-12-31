import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/features/store/data/datasources/store_api.dart';
import 'package:project_chat/features/store/data/models/store_models.dart';
import 'package:project_chat/features/store/presentation/screens/prime_screen.dart';
import 'package:project_chat/features/store/presentation/widgets/shop_popups.dart';
import 'package:project_chat/features/store/presentation/widgets/store_widgets.dart';
import 'package:project_chat/l10n/app_localizations.dart';

class _Api implements StoreApi {
  int cancelled = 0;

  @override
  Future<ProductCatalog> catalog() async =>
      ProductCatalog.fromJson(const {'maxPhotosFree': 2, 'maxPhotosPass': 9});

  @override
  Future<Wallet> wallet() async => Wallet(
    luna: 0,
    prime: true,
    autoRenew: cancelled == 0,
    entitlements: const {},
    boostInventory: const {},
    activeBoosts: const [],
    subscriptionProduct: 'PRIME_1M',
    subscriptionStartedAt: DateTime(2026, 12, 1),
    subscriptionExpiresAt: DateTime(2026, 12, 31),
  );

  @override
  Future<Wallet> cancelSubscription() async {
    cancelled++;
    return wallet();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ShopProduct _product(String kind) => ShopProduct.fromJson({
  'id': '${kind}_1',
  'type': kind == StoreKind.postBoost ? 'BOOST' : 'PASS',
  'kind': kind,
  'price': 3900,
  'quantity': kind == StoreKind.postBoost ? 5 : 0,
  'durationDays': kind == StoreKind.postBoost ? 0 : 7,
});

final _plan = PrimePlan.fromJson(const {
  'productId': 'PRIME_1M',
  'product': 'PRIME_1M',
  'durationDays': 30,
  'luna': 0,
  'entitlements': <String>[],
  'boosts': {'POST_BOOST': 10},
  'price': 12900,
});

/// 상점 팝업도 전부 아래에서 올라온다(사용자 2026-12-31).
void main() {
  // (이름, 화면 크기, 배율, 위·아래 안전 자리)
  const screens = [
    ('긴 폰', Size(1080, 2424), 2.625, 142.0, 63.0),
    ('16:9 짧은 폰', Size(1080, 1920), 3.0, 72.0, 144.0),
  ];
  final popups = <String, Future<Object?> Function(BuildContext)>{
    '부스트 구매 완료': (c) =>
        showItemPurchasedPopup(c, _product(StoreKind.postBoost)),
    '앨범 구매 완료': (c) => showItemPurchasedPopup(c, _product(StoreKind.albumPass)),
    '자동 번역 구매 완료': (c) =>
        showItemPurchasedPopup(c, _product(StoreKind.translatePass)),
    '프라임 구매 완료': (c) => showPrimePurchasedPopup(c, _plan),
    '부스트 사용 확인': showBoostUseConfirm,
  };

  void screen(WidgetTester tester, (String, Size, double, double, double) s) {
    tester.view.physicalSize = s.$2;
    tester.view.devicePixelRatio = s.$3;
    tester.view.padding = FakeViewPadding(top: s.$4, bottom: s.$5);
    tester.view.viewPadding = FakeViewPadding(top: s.$4, bottom: s.$5);
    addTearDown(tester.view.reset);
  }

  Widget app(Widget home, _Api api, String lang) => ProviderScope(
    overrides: [storeApiProvider.overrideWithValue(api)],
    child: MaterialApp(
      locale: Locale(lang),
      localizationsDelegates: L10n.localizationsDelegates,
      supportedLocales: L10n.supportedLocales,
      home: home,
    ),
  );

  Finder button(int i) => find
      .descendant(
        of: find.byType(ShopPopup),
        matching: find.byType(ShopArtButton),
      )
      .at(i);

  /// 화면 아랫변에 붙었고, 위 안전 자리를 안 넘고, 버튼 둘이 제스처 막대 위에 있다.
  void expectAtBottom(
    WidgetTester tester,
    (String, Size, double, double, double) s,
  ) {
    final height = s.$2.height / s.$3;
    final sheet = tester.getRect(find.byType(BottomSheet));
    expect(sheet.bottom, moreOrLessEquals(height, epsilon: 0.5));
    expect(sheet.top, greaterThanOrEqualTo(s.$4 / s.$3 - 0.5));
    expect(sheet.width, moreOrLessEquals(s.$2.width / s.$3, epsilon: 0.5));
    for (final i in [0, 1]) {
      final r = tester.getRect(button(i));
      expect(r.bottom, lessThan(height - s.$5 / s.$3));
      expect(r.center.dx, moreOrLessEquals(sheet.center.dx, epsilon: 2));
    }
  }

  for (final s in screens) {
    for (final lang in ['ko', 'ja']) {
      for (final MapEntry(key: name, value: show) in popups.entries) {
        testWidgets('$name · ${s.$1} · $lang', (tester) async {
          screen(tester, s);
          Object? result = '안 닫힘';
          await tester.pumpWidget(
            app(
              Scaffold(
                body: Builder(
                  builder: (context) => TextButton(
                    onPressed: () async => result = await show(context),
                    child: const Text('open'),
                  ),
                ),
              ),
              _Api(),
              lang,
            ),
          );
          Future<void> open() async {
            result = '안 닫힘';
            await tester.tap(find.text('open'), warnIfMissed: false);
            await tester.pumpAndSettle();
          }

          await open();
          expectAtBottom(tester, s);
          expect(tester.takeException(), isNull);
          // 상품 이름은 회색 칸을 넘지 않는다(일본어 프라임이 넘쳐 잘렸다).
          final nameBox = find.byWidgetPredicate(
            (w) => w is Image && '${w.image}'.contains('frame_itemname'),
          );
          if (nameBox.evaluate().isNotEmpty) {
            final productName = find.byWidgetPredicate(
              (w) => w is Text && w.style?.fontSize == 60,
            );
            expect(
              tester.getRect(productName).right,
              lessThan(tester.getRect(nameBox).right),
            );
          }

          await tester.tap(button(0));
          await tester.pumpAndSettle();
          expect(result, true);

          await open();
          await tester.tap(button(1));
          await tester.pumpAndSettle();
          expect(result, false);

          // 바깥 누름 · 뒤로 가기 · 끌어내림.
          await open();
          await tester.tapAt(Offset(s.$2.width / s.$3 / 2, 4));
          await tester.pumpAndSettle();
          expect(result, isNull);

          await open();
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          expect(result, isNull);

          await open();
          await tester.fling(
            find.byType(ShopPopup),
            const Offset(0, 400),
            2000,
            warnIfMissed: false, // 팝업의 빈 자리(뒤의 시트가 받는다)
          );
          await tester.pumpAndSettle();
          expect(result, isNull);
          expect(find.byType(ShopPopup), findsNothing);
        });
      }

      testWidgets('구독 해지 · ${s.$1} · $lang', (tester) async {
        screen(tester, s);
        final api = _Api();
        await tester.pumpWidget(app(const PrimeScreen(), api, lang));
        await tester.pumpAndSettle();
        final manage = find.byWidgetPredicate(
          (w) => w is Image && '${w.image}'.contains('button_primemanagement'),
        );

        // 짧은 화면에서 줄어든 상점 화면도 가운데에 있다(왼쪽으로 쏠렸다).
        expect(
          tester.getCenter(manage).dx,
          moreOrLessEquals(s.$2.width / s.$3 / 2, epsilon: 6),
        );
        await tester.tap(manage);
        await tester.pumpAndSettle();
        expectAtBottom(tester, s);

        // 뒤로 가면 해지하지 않는다.
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(ShopPopup), findsNothing);
        expect(api.cancelled, 0);

        await tester.tap(manage);
        await tester.pumpAndSettle();
        await tester.tap(button(0));
        await tester.pumpAndSettle();
        expect(api.cancelled, 1);
      });
    }
  }
}
