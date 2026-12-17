import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../shared/widgets/portrait_frame.dart';
import 'push_notifications.dart';
import 'router.dart';
import 'theme/app_theme.dart';

/// 앱 루트 위젯.
///
/// 상태관리는 Riverpod(main.dart의 ProviderScope), 라우팅은 go_router.
/// 진입 화면은 세션 상태에 따라 [routerProvider]가 결정한다.
///
/// 언어는 **기기 설정**을 따른다(한국어/일본어 지원, **그 외는 일본어** — 사용자 결정 2026-11-21).
/// 이 언어가 곧 "어느 나라에서 접근했나"다 — 타이틀 화면의 로그인 버튼(한국: 카카오 · 일본: 라인)과
/// 모든 그림·글자가 이것으로 갈린다. 프로필에서 사용자가 고르는 거주 국가와는 **다른 것**이다.
/// 앱 안에서 직접 고르는 설정은 아직 없다 — 🔜 **프로필 [언어 변경]**(한국어 · 일본어, 사용자 2026-11-21 예정)이
/// 생기면 [locale]에 사용자 선택을 넣고, 바꾼 뒤엔 타이틀 화면으로 돌아가 그림·글자를 다시 그린다.
class DalbittokApp extends ConsumerWidget {
  const DalbittokApp({super.key});

  /// 시스템 바 기본값 — 어두운 앱이라 **밝은 글자**, 바탕은 투명.
  ///
  /// 흰 화면은 자기 자리에 `AnnotatedRegion(SystemUiOverlayStyle.dark)`를 둔다 — 안쪽 것이 이긴다.
  /// 그 화면이 닫히면 저절로 이 기본값으로 돌아오므로, 화면마다 `dispose`에서 되돌릴 필요가 없다.
  static const systemBars = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light, // 안드로이드
    statusBarBrightness: Brightness.dark, // iOS
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.light,
    systemNavigationBarDividerColor: Colors.transparent,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 대화 요청 푸시 — 로그인에 맞춰 토큰을 등록하고, 앱이 떠 있는지를 서버에 알린다.
    ref.watch(pushNotificationsProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => L10n.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      localizationsDelegates: L10n.localizationsDelegates,
      supportedLocales: L10n.supportedLocales,
      // 지원하지 않는 언어(영어 등)는 **일본어**로 떨어뜨린다(사용자 결정 2026-11-21 — 디폴트는 일본).
      // 예전엔 원문이 한국어라 한국어로 못박았었다. ARB 원문(템플릿)은 여전히 한국어다.
      localeResolutionCallback: (locale, supported) {
        final code = locale?.languageCode;
        if (code != null && supported.any((l) => l.languageCode == code)) {
          return Locale(code);
        }
        return const Locale('ja');
      },
      // 폰트는 언어마다 다르다(AppTheme.darkFor) — 여기서 지금 언어로 테마를 다시 씌운다.
      // 넓은 창(태블릿·펼친 폴드·가로)에서는 세로 화면을 가운데 상자로(PortraitFrame) — 폰은 그대로.
      builder: (context, child) => Theme(
        data: AppTheme.darkFor(Localizations.localeOf(context).languageCode),
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: systemBars,
          child: PortraitFrame(child: child!),
        ),
      ),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
