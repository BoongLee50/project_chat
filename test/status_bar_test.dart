import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:project_chat/app/app.dart';
import 'package:project_chat/app/router.dart';
import 'package:project_chat/core/providers.dart';
import 'package:project_chat/core/storage/token_storage.dart';

class _NoToken implements TokenStorage {
  @override
  Future<String?> readAccessToken() async => null;
  @override
  Future<String?> readRefreshToken() async => null;
  @override
  Future<void> save({required String accessToken, required String refreshToken}) async {}
  @override
  Future<void> clear() async {}
}

/// 흰 화면(채팅창 등)이 검게 바꾼 상태바 글자가, 닫고 어두운 화면으로 돌아오면 밝게 돌아온다.
void main() {
  testWidgets('흰 화면을 닫으면 상태바 글자가 다시 밝다', (t) async {
    final nav = GlobalKey<NavigatorState>();
    final router = GoRouter(navigatorKey: nav, routes: [
      // 셸처럼 상태바 색을 스스로 정하지 않는 어두운 화면.
      GoRoute(path: '/', builder: (_, _) => const Scaffold(backgroundColor: Colors.black)),
    ]);
    addTearDown(router.dispose);
    await t.pumpWidget(ProviderScope(
      overrides: [
        tokenStorageProvider.overrideWithValue(_NoToken()),
        routerProvider.overrideWithValue(router),
      ],
      child: const DalbittokApp(),
    ));
    await t.pumpAndSettle();
    Brightness? icons() => SystemChrome.latestStyle?.statusBarIconBrightness;
    expect(icons(), Brightness.light);

    nav.currentState!.push(MaterialPageRoute<void>(
      builder: (_) => const AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(backgroundColor: Colors.white),
      ),
    ));
    await t.pumpAndSettle();
    expect(icons(), Brightness.dark);

    nav.currentState!.pop();
    await t.pumpAndSettle();
    expect(icons(), Brightness.light);
  });
}
