import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/providers/session_provider.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/onboarding/presentation/providers/onboarding_provider.dart';
import '../features/onboarding/presentation/screens/birth_date_step_screen.dart';
import '../features/onboarding/presentation/screens/gender_step_screen.dart';
import '../features/onboarding/presentation/screens/interest_step_screen.dart';
import '../features/onboarding/presentation/screens/intro_step_screen.dart';
import '../features/onboarding/presentation/screens/nickname_step_screen.dart';
import '../features/onboarding/presentation/screens/photo_step_screen.dart';
import '../features/onboarding/presentation/screens/residence_step_screen.dart';
import '../features/onboarding/presentation/screens/terms_step_screen.dart';
import 'main_shell.dart';
import 'open_popups.dart';

/// 라우트 경로 상수.
abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  // 온보딩(가입 정보 입력) — 그래픽 소스 `로그인 화면`(2026-11-21 · 11-28): 약관 동의 → STEP 1~7.
  // STEP 7에서 가입을 마친다(`OnboardingController.submitProfile`).
  static const onboardingTerms = '/onboarding/terms'; // 약관 동의(로그인 다음)
  static const onboardingGender = '/onboarding/gender'; // STEP 1
  static const onboardingBirth = '/onboarding/birth'; // STEP 2
  static const onboardingResidence = '/onboarding/residence'; // STEP 3
  static const onboardingInterest = '/onboarding/interest'; // STEP 4
  static const onboardingNickname = '/onboarding/nickname'; // STEP 5
  static const onboardingIntro = '/onboarding/intro'; // STEP 6
  static const onboardingPhoto = '/onboarding/photo'; // STEP 7
  static const home = '/home';
}

/// 세션 상태에 따라 진입 지점을 결정하는 라우터.
///
/// 인증 게이트: 미로그인 → 로그인, 프로필 미완성 → 온보딩, 완료 → 메인 셸.
/// (시간 게이트(17~06)는 서버 `/system/gate` 기준으로 화면 단에서 처리)
final routerProvider = Provider<GoRouter>((ref) {
  // 세션이 바뀔 때마다 redirect를 다시 평가하도록 알림.
  final refresh = ValueNotifier(0);
  ref.onDispose(refresh.dispose);
  ref.listen(sessionProvider, (_, _) => refresh.value++);

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    observers: [ref.read(openPopupsProvider)],
    redirect: (context, state) {
      final status = ref.read(sessionProvider).status;
      final location = state.matchedLocation;
      final inOnboarding = location.startsWith('/onboarding');

      return switch (status) {
        SessionStatus.loading =>
          location == Routes.splash ? null : Routes.splash,
        SessionStatus.unauthenticated =>
          location == Routes.login ? null : Routes.login,
        // 온보딩 중에는 단계 화면 사이 이동을 허용. 시작은 [약관 동의](로그인 다음, 2026-11-28).
        SessionStatus.onboarding =>
          inOnboarding ? null : Routes.onboardingTerms,
        SessionStatus.authenticated =>
          location == Routes.home ? null : Routes.home,
      };
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        // 저장된 토큰을 확인하는 동안 = 타이틀 화면 [자동 로그인] 상태.
        builder: (context, state) => const TitleSplashScreen(),
      ),
      GoRoute(
        path: Routes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: Routes.onboardingTerms,
        builder: (context, state) => const TermsStepScreen(),
      ),
      GoRoute(
        path: Routes.onboardingGender,
        builder: (context, state) => const GenderStepScreen(),
      ),
      GoRoute(
        path: Routes.onboardingBirth,
        builder: (context, state) => const BirthDateStepScreen(),
      ),
      GoRoute(
        path: Routes.onboardingResidence,
        builder: (context, state) => const ResidenceStepScreen(),
      ),
      GoRoute(
        path: Routes.onboardingInterest,
        builder: (context, state) => const InterestStepScreen(),
      ),
      GoRoute(
        path: Routes.onboardingNickname,
        builder: (context, state) => const NicknameStepScreen(),
      ),
      GoRoute(
        path: Routes.onboardingIntro,
        builder: (context, state) => const IntroStepScreen(),
      ),
      GoRoute(
        path: Routes.onboardingPhoto,
        builder: (context, state) => const PhotoStepScreen(),
      ),
      GoRoute(
        path: Routes.home,
        builder: (context, state) => const MainShell(),
      ),
    ],
  );
  // 온보딩 단계에 들어올 때마다 알려 준다 — 가입 중 단계를 기기에 이어 두는 데 쓴다(2026-11-28).
  void onRoute() {
    final path = router.routerDelegate.currentConfiguration.uri.path;
    if (path.startsWith('/onboarding')) {
      ref.read(onboardingProvider.notifier).enterStep(path);
    }
  }

  router.routerDelegate.addListener(onRoute);
  ref.onDispose(() => router.routerDelegate.removeListener(onRoute));
  return router;
});
