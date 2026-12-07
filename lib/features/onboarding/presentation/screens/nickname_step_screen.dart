import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../../profile/presentation/providers/profile_edit_provider.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_frame.dart';

/// 온보딩 STEP 5 — 닉네임(`그래픽 소스\로그인 화면\5. 닉네임 등록 화면`, 2026-11-28).
///
/// 입력칸은 보라 테두리 그림(`button_profile_nickname`, 906×168) 위에 글자를 얹는다. 오른쪽은 **남은 글자 수**(10부터).
/// `>`에서 길이(2~10자)를 먼저 보고, 서버(`GET /profile/nickname:check`)가 형식·중복·금지어를 판정한다 —
/// 못 넘어가면 그 이유를 말한다(서버 `ErrorCode` 문구).
///
/// [edit]면 **프로필 [닉네임 수정]**(`프로필 화면. 프로필_닉네임 수정 화면`, 2026-12-07) — 같은 화면에서 STEP 표시를 빼고
/// 지금 닉네임을 채워 연다. [완료]에서 같은 검사를 거쳐 `PUT /me/nickname`으로 바꾸고 닫는다(그대로면 그냥 닫는다).
/// 기획서 261128: *"등록된 닉네임은 앱내 [프로필] 목록에서 변경이 가능하다"* — 횟수 제한은 없다.
class NicknameStepScreen extends ConsumerStatefulWidget {
  const NicknameStepScreen({super.key, this.edit = false});

  /// 프로필 편집 모드.
  final bool edit;

  @override
  ConsumerState<NicknameStepScreen> createState() => _NicknameStepScreenState();
}

class _NicknameStepScreenState extends ConsumerState<NicknameStepScreen> {
  static const _min = 2;
  static const _max = 10;
  static const _dir = 'assets/images/scene_login/step5';

  late final TextEditingController _text = TextEditingController(
    text: widget.edit
        ? ref.read(sessionProvider).profile?.nickname ?? ''
        : ref.read(onboardingProvider).nickname ?? '',
  );
  final FocusNode _focus = FocusNode();
  bool _checking = false;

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

  /// 칸을 누르면 자판 — 뒤로 키로 자판만 내려 포커스가 남은 경우도(함정 #88).
  void _openKeyboard() {
    if (_focus.hasFocus) {
      SystemChannels.textInput.invokeMethod<void>('TextInput.show');
    } else {
      _focus.requestFocus();
    }
  }

  Future<String?> _next() async {
    final l10n = L10n.of(context);
    final value = _text.text.trim();
    final len = value.characters.length;
    // 기획서 261128 메시지: 빈칸 MSG14 · 길이 MSG10(2~10자 — "10자 이내"가 맞다, 사용자 2026-11-28) ·
    // 특수문자 MSG11 · 중복 MSG12 · 금지어 MSG13.
    if (len == 0) return l10n.onboardingMsgNicknameEmpty;
    if (len < _min || len > _max) return l10n.onboardingMsgNicknameLength;
    if (_checking) return null;
    if (widget.edit &&
        value == (ref.read(sessionProvider).profile?.nickname ?? '')) {
      _focus.unfocus();
      if (mounted) Navigator.of(context).pop();
      return null;
    }
    _checking = true;
    final error = widget.edit
        ? await ref.read(profileEditActionsProvider).updateNickname(value)
        : await ref.read(onboardingProvider.notifier).checkNickname(value);
    _checking = false;
    if (error != null) {
      return switch (error.code) {
        'NICKNAME_FORMAT' => l10n.onboardingMsgNicknameFormat,
        'NICKNAME_DUPLICATE' => l10n.onboardingMsgNicknameTaken,
        'NICKNAME_INVALID' => l10n.onboardingMsgNicknameBanned,
        _ => errorMessage(l10n, error),
      };
    }
    _focus.unfocus();
    if (widget.edit) {
      if (mounted) Navigator.of(context).pop();
      return null;
    }
    ref.read(onboardingProvider.notifier).setNickname(value);
    if (mounted) context.go(Routes.onboardingIntro);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final left = _max - _text.text.characters.length;

    return OnboardingFrame(
      step: widget.edit ? null : 5,
      illustration: OnboardingArt.illustNickname,
      illustrationAt: const Offset(522, 204),
      illustrationSize: const Size(460, 365),
      question: l10n.onboardingNicknameQuestion,
      questionTop: 1040,
      contentBottom: 1730,
      content: (s) => [
        OnboardingFrame.centeredLine(
          s,
          top: 1150,
          child: OnboardingFrame.grayText(l10n.onboardingNicknameSub, s),
        ),
        DesignPositioned(
          left: 96,
          top: 1276,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _openKeyboard,
            child: const ArtImage(
              '$_dir/button_profile_nickname.png',
              width: 906,
              height: 168,
            ),
          ),
        ),
        Positioned(
          left: 166 * s,
          top: 1276 * s,
          width: (870 - 166) * s,
          height: 168 * s,
          child: Center(
            child: TextField(
              controller: _text,
              focusNode: _focus,
              cursorColor: OnboardingArt.purple,
              inputFormatters: [LengthLimitingTextInputFormatter(_max)],
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _focus.unfocus(),
              style: TextStyle(
                color: OnboardingArt.ink,
                fontSize: 56 * s,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: l10n.onboardingNicknameHint,
                hintStyle: TextStyle(
                  color: OnboardingArt.gray,
                  fontSize: 56 * s,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: (1080 - 958) * s,
          top: 1276 * s,
          height: 168 * s,
          child: Center(
            child: Text(
              '$left',
              style: TextStyle(
                color: OnboardingArt.gray,
                fontSize: 54 * s,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        OnboardingFrame.bullet(
          s,
          left: 153,
          top: 1515,
          text: l10n.onboardingNicknameGuideLength,
        ),
        OnboardingFrame.bullet(
          s,
          left: 153,
          top: 1590,
          text: l10n.onboardingNicknameGuideChars,
        ),
        OnboardingFrame.bullet(
          s,
          left: 153,
          top: 1665,
          text: l10n.onboardingNicknameGuideEdit,
        ),
      ],
      onBack: () {
        if (widget.edit) {
          Navigator.of(context).pop();
          return;
        }
        ref.read(onboardingProvider.notifier).setNickname(_text.text.trim());
        context.go(Routes.onboardingInterest);
      },
      // 자판이 올라와도 입력칸과 안내 세 줄(≈1720)은 가리지 않는다.
      keyboardLimit: 1720,
      onNext: _next,
    );
  }
}
