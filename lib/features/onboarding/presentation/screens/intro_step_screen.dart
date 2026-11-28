import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../../profile/data/models/profile_catalog.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_frame.dart';
import '../widgets/sliced_art.dart';

/// 온보딩 STEP 6 — 자기소개(`그래픽 소스\로그인 화면\6. 자기 소개 작성 화면`, 2026-11-28).
///
/// 큰 상자는 그림(`button_profile_introduction`, 906×621)을 **9조각으로 늘여** 깐다 — 글이 늘면 상자가 커지고
/// 질문부터 아래가 스크롤 칸이다(사용자 2026-11-28). 안의 글·안내·남은 글자 수는 **글자**다.
/// 비어 있으면 안내 다섯 줄(제목 한 줄 + 예시 질문 넷)을 보이고, 쓰기 시작하면 그 자리에 쓴 글이 나온다
/// (상자 안에서만 스크롤). 한도는 프로필과 같은 **300자**(코드포인트, 띄어쓰기 포함 — `ProfileCatalog.maxIntro`).
/// 비우면 MSG16 확인 팝업([네]면 넘어감), 1자면 막고 이유(기획서 261128 — 최소 2자, 사용자 2026-11-28 "기획서대로").
class IntroStepScreen extends ConsumerStatefulWidget {
  const IntroStepScreen({super.key});

  @override
  ConsumerState<IntroStepScreen> createState() => _IntroStepScreenState();
}

class _IntroStepScreenState extends ConsumerState<IntroStepScreen> {
  static const _dir = 'assets/images/scene_login/step6';
  static const _hintInk = Color(0xFF3A3B3D);

  /// 자기소개 최소 글자 수(기획서 261128 2-2 STEP6 — 비우는 것은 MSG16으로 묻고 허용).
  static const _minIntro = 2;

  late final TextEditingController _text = TextEditingController(
    text: ref.read(onboardingProvider).intro,
  );
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _openKeyboard() {
    if (_focus.hasFocus) {
      SystemChannels.textInput.invokeMethod<void>('TextInput.show');
    } else {
      _focus.requestFocus();
    }
  }

  void _save() => ref.read(onboardingProvider.notifier).setIntro(_text.text);

  /// 300자를 넘기려 하면 토스트로 이유를 말한다(프로필 [작성하기]와 같은 문구).
  void _tooLong() {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            L10n.of(context).onboardingMsgIntroMax(ProfileCatalog.maxIntro),
          ),
        ),
      );
  }

  /// 상자 — 그림(906×621)을 9조각으로 늘여 깔고, 안에 안내(빈칸일 때)·글·남은 글자 수.
  /// 최소 높이는 시안 그대로(621), 글이 늘면 그만큼 커진다(300자).
  Widget _box(L10n l10n, double s, int left, bool empty) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _openKeyboard,
      child: SizedBox(
        width: 906 * s,
        child: SlicedArt(
          asset: '$_dir/button_profile_introduction.png',
          slice: const Rect.fromLTRB(70, 70, 836, 551),
          child: Padding(
            // 시안: 글 169(상자 96 + 73) · 1306(상자 1245 + 61) · 남은 글자 수 오른쪽 939 · 아래 1827.
            padding: EdgeInsets.fromLTRB(73 * s, 55 * s, 63 * s, 39 * s),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: (621 - 55 - 39) * s),
              child: Stack(
                children: [
                  // ⚠️ 안내는 `if`로 넣고 빼지 말 것 — 첫 글자에서 빠지면 입력칸이 새로 만들어져 자판을 잃는다.
                  Positioned(
                    left: 0,
                    top: 0,
                    right: 0,
                    child: Visibility(
                      visible: empty,
                      child: IgnorePointer(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                l10n.onboardingIntroHint(
                                  ProfileCatalog.maxIntro,
                                ),
                                maxLines: 1,
                                style: TextStyle(
                                  color: _hintInk,
                                  fontSize: 42 * s,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            // 제목 줄(1306) → 예시 첫 줄(1440), 예시끼리는 80 간격.
                            SizedBox(height: 75 * s),
                            Text(
                              l10n.onboardingIntroExamples,
                              style: TextStyle(
                                color: OnboardingArt.gray,
                                fontSize: 42 * s,
                                fontWeight: FontWeight.w600,
                                height: 80 / 42,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // 글 — 줄 수만큼 자란다. 아래 남은 글자 수 자리(60)를 비운다.
                  Padding(
                    padding: EdgeInsets.only(bottom: 60 * s),
                    child: TextField(
                      controller: _text,
                      focusNode: _focus,
                      cursorColor: OnboardingArt.purple,
                      minLines: 1,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      inputFormatters: [
                        _RuneLimit(ProfileCatalog.maxIntro, _tooLong),
                      ],
                      onChanged: (_) => _save(),
                      style: TextStyle(
                        color: OnboardingArt.ink,
                        fontSize: 42 * s,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                      ),
                      decoration: const InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: IgnorePointer(
                      child: Text(
                        '$left',
                        style: TextStyle(
                          color: OnboardingArt.gray,
                          fontSize: 40 * s,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final left = ProfileCatalog.maxIntro - _text.text.runes.length;
    final empty = _text.text.isEmpty;

    return OnboardingFrame(
      step: 6,
      illustration: OnboardingArt.illustIntro,
      illustrationAt: const Offset(594, 167),
      illustrationSize: const Size(376, 393),
      // 질문부터 아래가 스크롤 칸 — 글이 늘면 상자가 같이 커진다(사용자 2026-11-28, 실기기 S20).
      bodyTop: 990,
      body: Builder(
        builder: (context) {
          final s = DesignCanvas.scaleOf(context);
          return SingleChildScrollView(
            // 칸 윗변(990) → 질문(1040).
            padding: EdgeInsets.only(top: 50 * s, bottom: 60 * s),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40 * s),
                  child: SizedBox(
                    width: double.infinity,
                    height: 110 * s,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: OnboardingFrame.questionText(
                        l10n.onboardingIntroQuestion,
                        s,
                      ),
                    ),
                  ),
                ),
                // 질문 줄 아래(1150) → 상자(1245).
                SizedBox(height: 95 * s),
                Center(child: _box(l10n, s, left, empty)),
                // 상자 아랫변 → 안내(상자 + 72).
                SizedBox(height: 72 * s),
                Padding(
                  padding: EdgeInsets.fromLTRB(136 * s, 0, 60 * s, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      OnboardingFrame.bulletText(
                        l10n.onboardingIntroGuidePrivacy,
                        s,
                      ),
                      SizedBox(height: 14 * s),
                      OnboardingFrame.bulletText(
                        l10n.onboardingIntroGuideEdit,
                        s,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      onBack: () {
        _save();
        context.go(Routes.onboardingNickname);
      },
      // 기획서 261128 STEP6: 2~300자. 비우면 MSG16 *"작성하지 않았습니다. 이대로 진행할까요?"* — [네]면 넘어간다.
      onNext: () async {
        _save();
        _focus.unfocus();
        final text = _text.text.trim();
        if (text.isEmpty) {
          if (!await ConfirmDialog.show(context, l10n.onboardingMsgIntroNone)) {
            return null;
          }
        } else if (text.runes.length < _minIntro) {
          return l10n.onboardingMsgIntroShort;
        }
        if (context.mounted) context.go(Routes.onboardingPhoto);
        return null;
      },
    );
  }
}

/// 코드포인트(공백·이모지 한 글자)로 세어 [max]를 넘는 입력을 막는다 — 서버·DB와 같은 셈.
/// 붙여 넣기로 넘치면 앞에서부터 [max]까지만 남기고, 넘겼다는 것을 [onExceeded]로 알린다.
class _RuneLimit extends TextInputFormatter {
  _RuneLimit(this.max, this.onExceeded);

  final int max;
  final VoidCallback onExceeded;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.runes.length <= max) return newValue;
    // 한글 조합 중에는 자르지 않는다 — 조합이 끝나면 다시 들어온다.
    if (newValue.composing.isValid) return newValue;

    WidgetsBinding.instance.addPostFrameCallback((_) => onExceeded());
    if (oldValue.text.runes.length >= max) return oldValue;

    final buffer = StringBuffer();
    var used = 0;
    for (final ch in newValue.text.characters) {
      final n = ch.runes.length;
      if (used + n > max) break;
      buffer.write(ch);
      used += n;
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
