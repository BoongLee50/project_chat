import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../providers/onboarding_provider.dart';

/// 약관 동의 — 로그인 다음, 온보딩 STEP 1 앞
/// (`그래픽 소스\로그인 화면\0. 이용약관 및 개인정보처리 방침 동의`, 2026-11-28).
///
/// 흰 화면 · 진행 표시 없음. 위는 보라 `달빛톡` 로고(그림, 한·일) + 한 줄 소개(글자),
/// 가운데 네 줄(전체 · 이용약관(필수) · 개인정보(필수) · 광고성 정보(선택)), 아래 안내 문단 + [다음].
///
/// - 체크는 그림 두 장(`button_profile_agreement` ✓ / `disagreement` ○). 줄 아무 데나 눌러도 바뀐다.
/// - [전체동의]는 세 줄을 한꺼번에 켜고 끈다. 세 줄이 다 켜지면 저절로 켜진다.
/// - 필수 두 줄 오른쪽 `>`는 약관 본문 — 🚧 본문은 추후 준비(사용자 2026-11-28), 지금은 "준비 중" 안내.
/// - [다음]은 필수 둘이 켜져야 보라(`nextactive_`), 아니면 연보라(`nextdeactive_`). 연보라를 눌러도
///   죽이지 않고 이유를 말한다. 동의 값은 가입 마무리 때 서버로 간다(V34).
/// - 되돌아갈 곳이 없다 — 로그인 직후다(STEP 1처럼 `<`가 없다).
/// - 가입 중에 껐다 켜면 여기서 기기에 이어 둔 단계로 바로 보낸다([OnboardingController.resume]).
class TermsStepScreen extends ConsumerStatefulWidget {
  const TermsStepScreen({super.key});

  @override
  ConsumerState<TermsStepScreen> createState() => _TermsStepScreenState();
}

class _TermsStepScreenState extends ConsumerState<TermsStepScreen> {
  static const _dir = 'assets/images/scene_login/terms';

  /// 글자색(시안 실측).
  static const _dark = Color(0xFF4F4E4E);
  static const _black = Color(0xFF111111);
  static const _gray = Color(0xFF6F6F70);

  late bool _terms = ref.read(onboardingProvider).termsAgreed;
  late bool _privacy = ref.read(onboardingProvider).privacyAgreed;
  late bool _marketing = ref.read(onboardingProvider).marketingAgreed;

  bool get _all => _terms && _privacy && _marketing;

  @override
  void initState() {
    super.initState();
    // 가입 중에 껐다 켰으면 하던 단계로(기획서 261128 2-2 — 기기에 이어 둔 것, 계정별).
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final route = await ref.read(onboardingProvider.notifier).resume();
      if (!mounted) return;
      final form = ref.read(onboardingProvider);
      setState(() {
        _terms = form.termsAgreed;
        _privacy = form.privacyAgreed;
        _marketing = form.marketingAgreed;
      });
      if (route != null && route != Routes.onboardingTerms) context.go(route);
    });
  }

  bool get _ready => _terms && _privacy;

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _next() {
    if (!_ready) {
      _toast(L10n.of(context).onboardingTermsRequired);
      return;
    }
    ref
        .read(onboardingProvider.notifier)
        .setConsents(terms: _terms, privacy: _privacy, marketing: _marketing);
    context.go(Routes.onboardingGender);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final s = DesignCanvas.scaleOf(context);
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    // 시안의 [다음] 아랫변(2289+139=2428) → 캔버스 아랫변(2640). 짧은 폰은 위 빈칸이 먼저 줄어든다.
    final bottomGap = (212 * s).clamp(safeBottom + 12, double.infinity);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            SizedBox(
              height: 1810 * s,
              child: Stack(
                children: [
                  const DesignPositioned(
                    left: 95,
                    top: 182,
                    child: ArtImage(
                      '$_dir/title_purplemain.png',
                      width: 426,
                      height: 171,
                    ),
                  ),
                  Positioned(
                    left: 95 * s,
                    top: 430 * s,
                    right: 95 * s,
                    child: Text(
                      l10n.onboardingTermsTagline,
                      style: TextStyle(
                        color: _dark,
                        fontSize: 60 * s,
                        fontWeight: FontWeight.w700,
                        height: 1.05,
                      ),
                    ),
                  ),
                  _row(
                    s,
                    checkTop: 1088,
                    label: l10n.onboardingTermsAll,
                    on: _all,
                    onTap: () => setState(() {
                      final v = !_all;
                      _terms = _privacy = _marketing = v;
                    }),
                  ),
                  const DesignPositioned(
                    left: 77,
                    top: 1248,
                    child: ArtImage(
                      '$_dir/icon_porfile_agreefillbar.png',
                      width: 891,
                      height: 4,
                    ),
                  ),
                  _row(
                    s,
                    checkTop: 1320,
                    label: l10n.onboardingTermsService,
                    on: _terms,
                    onTap: () => setState(() => _terms = !_terms),
                    onDetail: () => _toast(l10n.onboardingTermsDetailSoon),
                  ),
                  _row(
                    s,
                    checkTop: 1492,
                    label: l10n.onboardingTermsPrivacy,
                    on: _privacy,
                    onTap: () => setState(() => _privacy = !_privacy),
                    onDetail: () => _toast(l10n.onboardingTermsDetailSoon),
                  ),
                  _row(
                    s,
                    checkTop: 1660,
                    label: l10n.onboardingTermsMarketing,
                    on: _marketing,
                    onTap: () => setState(() => _marketing = !_marketing),
                  ),
                  Positioned(
                    left: 211 * s,
                    top: 1758 * s,
                    right: 60 * s,
                    child: IgnorePointer(
                      child: Text(
                        l10n.onboardingTermsMarketingDesc,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: _gray, fontSize: 36 * s),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 95 * s),
                      child: Text(
                        l10n.onboardingTermsNotice,
                        style: TextStyle(
                          color: _dark,
                          fontSize: 40 * s,
                          height: 1.2,
                        ),
                      ),
                    ),
                    // 문단 끝(≈2217) → [다음](2289).
                    SizedBox(height: 72 * s),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _next,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          ArtImage(
                            _ready
                                ? '$_dir/button_profile_nextactive_.png'
                                : '$_dir/button_profile_nextdeactive_.png',
                            width: 808,
                            height: 139,
                          ),
                          Text(
                            l10n.onboardingTermsNext,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 58 * s,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: bottomGap),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 한 줄 — 체크(77, 92×92) · 이름(211) · 필수 줄은 오른쪽 `>`(927, 40×67).
  Widget _row(
    double s, {
    required double checkTop,
    required String label,
    required bool on,
    required VoidCallback onTap,
    VoidCallback? onDetail,
  }) {
    return Positioned(
      left: 60 * s,
      right: 0,
      top: (checkTop - 14) * s,
      height: 120 * s,
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Row(
                children: [
                  SizedBox(width: 17 * s),
                  ArtImage(
                    on
                        ? '$_dir/button_profile_agreement.png'
                        : '$_dir/button_profile_disagreement.png',
                    width: 92,
                    height: 92,
                  ),
                  SizedBox(width: (211 - 77 - 92) * s),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: TextStyle(
                          color: _black,
                          fontSize: 50 * s,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (onDetail != null)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onDetail,
              child: Padding(
                padding: EdgeInsets.fromLTRB(30 * s, 0, (1080 - 967) * s, 0),
                child: const ArtImage(
                  '$_dir/icon_preview.png',
                  width: 40,
                  height: 67,
                ),
              ),
            )
          else
            SizedBox(width: 60 * s),
        ],
      ),
    );
  }
}
