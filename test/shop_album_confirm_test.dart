import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/features/store/data/datasources/store_api.dart';
import 'package:project_chat/features/store/data/models/store_models.dart';
import 'package:project_chat/features/store/presentation/screens/shop_item_screen.dart';
import 'package:project_chat/features/store/presentation/widgets/store_widgets.dart';
import 'package:project_chat/l10n/app_localizations.dart';

/// 앨범·자동 번역은 프라임으로 쓰는 중, 부스트도 하나 켜 둔 지갑.
class _Api implements StoreApi {
  final _now = DateTime.now();

  @override
  Future<ProductCatalog> catalog() async =>
      ProductCatalog.fromJson(const {'maxPhotosFree': 2, 'maxPhotosPass': 9});

  @override
  Future<Wallet> wallet() async {
    final pass = PassHolding(
      primeStartedAt: _now.subtract(const Duration(days: 1)),
      primeExpiresAt: _now.add(const Duration(days: 29)),
    );
    return Wallet(
      luna: 0,
      prime: true,
      autoRenew: true,
      entitlements: const {},
      boostInventory: const {},
      boosts: {
        StoreKind.postBoost: BoostHolding(
          prime: 9,
          activeSource: 'PRIME',
          activeStartedAt: _now,
          activeExpiresAt: _now.add(const Duration(minutes: 50)),
        ),
      },
      passes: {StoreKind.albumPass: pass, StoreKind.translatePass: pass},
      activeBoosts: const [],
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// 포스트 앨범 관리 화면의 맨 아래 버튼은 [나가기]가 아니라 [확인](수정사항 20261224).
void main() {
  Future<void> open(
    WidgetTester tester,
    String kind, {
    String lang = 'ko',
  }) async {
    tester.view.physicalSize = const Size(1080, 2424);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [storeApiProvider.overrideWithValue(_Api())],
        child: MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  Navigator.of(context).push(ShopItemScreen.route(kind)),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Finder exitArt() => find.byWidgetPredicate(
    (w) => w is ShopArtButton && w.asset.endsWith('button_popupexit.png'),
  );

  testWidgets('포스트 앨범은 [확인]이고 누르면 닫힌다', (tester) async {
    await open(tester, StoreKind.albumPass);
    expect(find.text('확인'), findsOneWidget);
    expect(exitArt(), findsNothing);

    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(find.byType(ShopItemScreen), findsNothing);
  });

  testWidgets('일본어는 確認', (tester) async {
    await open(tester, StoreKind.albumPass, lang: 'ja');
    expect(find.text('確認'), findsOneWidget);
    expect(exitArt(), findsNothing);
  });

  for (final kind in [StoreKind.postBoost, StoreKind.translatePass]) {
    testWidgets('$kind은 [나가기] 그대로', (tester) async {
      await open(tester, kind);
      expect(exitArt(), findsOneWidget);
      expect(find.byType(ShopConfirmButton), findsNothing);
    });
  }
}
