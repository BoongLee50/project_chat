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

/// 온보딩 STEP 6 — 자기소개(`그래픽 소스\로그인 화면\6. 자기 소개 작성 화면`, 2026-11-28).
///
/// 큰 상자는 그림(`button_profile_introduction`, 906×621), 안의 글·안내·남은 글자 수는 **글자**다.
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
      question: l10n.onboardingIntroQuestion,
      questionTop: 1040,
      contentBottom: 2110,
      content: (s) => [
        DesignPositioned(
          left: 96,
          top: 1245,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _openKeyboard,
            child: const ArtImage(
              '$_dir/button_profile_introduction.png',
              width: 906,
              height: 621,
            ),
          ),
        ),
        // ⚠️ 안내는 `if`로 넣고 빼지 말 것 — 첫 글자에서 빠지면 뒤 칸들의 자리가 밀려 입력칸이 새로 만들어지고
        // 포커스(자판)를 잃는다(에뮬에서 두세 글자만 들어갔다). 늘 두고 보이기만 끈다.
        Positioned(
          left: 169 * s,
          top: 1300 * s,
          right: (1080 - 950) * s,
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
                      l10n.onboardingIntroHint(ProfileCatalog.maxIntro),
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
        Positioned(
          left: 169 * s,
          top: 1300 * s,
          right: (1080 - 940) * s,
          height: (1780 - 1300) * s,
          child: TextField(
            controller: _text,
            focusNode: _focus,
            cursorColor: OnboardingArt.purple,
            maxLines: null,
            expands: true,
            keyboardType: TextInputType.multiline,
            inputFormatters: [_RuneLimit(ProfileCatalog.maxIntro, _tooLong)],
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
          right: (1080 - 940) * s,
          top: 1790 * s,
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
        OnboardingFrame.bullet(
          s,
          left: 136,
          top: 1938,
          text: l10n.onboardingIntroGuidePrivacy,
        ),
        OnboardingFrame.bullet(
          s,
          left: 136,
          top: 2055,
          text: l10n.onboardingIntroGuideEdit,
        ),
      ],
      onBack: () {
        _save();
        context.go(Routes.onboardingNickname);
      },
      // 자판이 올라와도 상자 아랫변(1866)까지는 보이게.
      keyboardLimit: 1870,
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
