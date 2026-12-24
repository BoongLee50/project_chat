import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../data/models/auth_models.dart';
import '../../data/social/social_sign_in.dart';
import '../providers/session_provider.dart';
import '../widgets/title_art.dart';

/// 타이틀(로그인) 화면 — [로그인 선택] 상태(`그래픽 소스\로그인 화면\타이틀 화면`, 2026-11-21).
///
/// - **기기 언어가 나라다**(사용자 결정 2026-11-21): 한국어 → 카카오 · 애플 · 구글 / 그 밖(일본어 · 기본값) → 라인 · 애플 · 구글.
///   그림·글자도 그 언어로 나온다. 프로필에서 고르는 거주 국가와는 다른 것이다.
/// - 버튼을 누르면 ① 공급자 토큰을 받고([SocialSignIn]) ② `POST /auth/social`로 우리 계정에 로그인한다.
///   개발 빌드는 목 토큰을 보내고 서버의 mock provider가 받아 준다(docs/01 §1.1).
/// - 로그인 뒤: 새 회원은 **약관 화면**(🚧 미구현 — 지금은 바로 온보딩 STEP 1) → 온보딩 일곱 단계.
///
/// 같은 판의 [자동 로그인] 상태(버튼 없이 타이틀만 가운데)는 [TitleSplashScreen].
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  @override
  void initState() {
    super.initState();
    // 다른 기기 로그인으로 밀려나 이 화면이 **새로 그려진 것**이면 사유가 이미 세션에 담겨 있다 —
    // 아래 `ref.listen`은 바뀌는 순간만 들으므로 여기서 한 번 본다.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(sessionProvider).error ==
          SessionState.sessionReplacedError) {
        _showReplaced();
      }
    });
  }

  /// 기획서 261207 2-2(12-12 재저장분) — 밀려난 기기에 *"다른 기기에서 로그인하여 접속이 종료되었습니다"*.
  /// 알리기만 하는 팝업이라 제목 없는 [확인] 짧은 카드.
  Future<void> _showReplaced() async {
    if (!mounted) return;
    ref.read(sessionProvider.notifier).clearError();
    await ConfirmDialog.alert(context, L10n.of(context).loginSessionReplaced);
  }

  @override
  Widget build(BuildContext context) {
    // 로그인 실패 메시지를 스낵바로 표시.
    ref.listen(sessionProvider, (previous, next) {
      final error = next.error;
      if (error == SessionState.sessionReplacedError) {
        if (previous?.error != error) _showReplaced();
        return;
      }
      if (error != null && error != previous?.error) {
        final message = error == SessionState.bannedError
            ? L10n.of(context).onboardingMsgBanned
            : error;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      }
    });

    final l10n = L10n.of(context);
    final ja = Localizations.localeOf(context).languageCode != 'ko';
    final busy = ref.watch(sessionProvider).busy;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    // ① 공급자 토큰(개발 빌드는 목) → ② 서버 로그인. 창을 닫으면 아무 일도 없던 것으로,
    // 아직 연결 안 된 공급자면 이유를 말한다(버튼을 죽이지 않는다).
    Future<void> signIn(SocialProvider provider) async {
      if (busy) return;
      final String token;
      try {
        token = await ref.read(socialSignInProvider).obtainToken(provider);
      } on SocialSignInCancelled {
        return;
      } on SocialSignInUnavailable {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(l10n.loginProviderUnavailable)),
            );
        }
        return;
      }
      await ref
          .read(sessionProvider.notifier)
          .signIn(provider: provider, providerToken: token);
    }

    // 애플은 **한국·일본 모두, 안드로이드에도** 둔다(기획서 261128 2-1 · 사용자 2026-11-28).
    // 🚧 안드로이드의 진짜 애플 로그인은 웹 방식이라 Services ID + 돌아올 주소(서버)가 더 든다 — SDK 2단계(09 §2-2 F).
    final buttons = <(String, double, SocialProvider)>[
      ja
          ? (TitleArt.buttonLine, 142, SocialProvider.line)
          : (TitleArt.buttonKakao, 137, SocialProvider.kakao),
      (TitleArt.buttonApple, 136, SocialProvider.apple),
      (TitleArt.buttonGoogle, 136, SocialProvider.google),
    ];

    return Scaffold(
      body: TitleFrame(
        builder: (context, place) {
          // 아래 안내 — 화면이 시안보다 짧아 잘리는 폰에서도 시스템 바에 묻히지 않게 끌어올린다.
          final noticeY = place
              .y(TitleArt.noticeTop(ja))
              .clamp(0.0, place.screen.height - safeBottom - 80 * place.scale);
          // 그만큼 올라온 안내가 버튼과 겹치면(16:9 폰) 버튼 셋도 함께 올린다 — 긴 화면은 0(시안 그대로).
          final lift = (place.y(TitleArt.buttonTops.last + 136 + 40) - noticeY)
              .clamp(0.0, double.infinity);
          return [
            place.art(
              TitleArt.title,
              left: TitleArt.titleLeft(ja),
              top: TitleArt.titleTopLogin,
              size: TitleArt.titleSize,
            ),
            for (var i = 0; i < buttons.length; i++)
              Positioned(
                left: place.x(TitleArt.buttonLeft),
                top: place.y(TitleArt.buttonTops[i]) - lift,
                child: Opacity(
                  opacity: busy ? 0.6 : 1,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => signIn(buttons[i].$3),
                    child: ArtImage(
                      buttons[i].$1,
                      width: TitleArt.buttonWidth,
                      height: buttons[i].$2,
                      scale: place.scale,
                    ),
                  ),
                ),
              ),
            // 글자(폰트).
            Positioned(
              left: 0,
              right: 0,
              top: noticeY,
              child: Text(
                l10n.loginChooseMethod,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: TitleArt.noticeSize(ja) * place.scale,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            if (busy)
              const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
          ];
        },
      ),
    );
  }
}

/// 타이틀 화면 [자동 로그인] 상태 — 저장된 토큰을 확인하는 동안(스플래시) 보인다.
/// 버튼 없이 타이틀만 가운데(시안 `타이틀 화면_자동 로그인_좌표값.png`).
class TitleSplashScreen extends StatelessWidget {
  const TitleSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ja = Localizations.localeOf(context).languageCode != 'ko';
    return Scaffold(
      body: TitleFrame(
        builder: (context, place) => [
          place.art(
            TitleArt.title,
            left: TitleArt.titleLeft(ja),
            top: TitleArt.titleTopAuto,
            size: TitleArt.titleSize,
          ),
        ],
      ),
    );
  }
}
