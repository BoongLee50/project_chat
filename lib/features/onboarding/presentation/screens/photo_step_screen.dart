import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/router.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_frame.dart';
import '../widgets/photo_crop_screen.dart';
import '../widgets/photo_pick_sheet.dart';

/// 온보딩 STEP 7 — 프로필 사진(`그래픽 소스\로그인 화면\7. 프로필 사진 등록 화면`, 2026-11-28). **마지막 단계**.
///
/// 점선 칸(510×708 — **성별 따라** `button_profile_manphoto`/`womanphoto`, 2026-12-07 판)을 누르면 [프로필 사진 추가] 창 → 앨범/카메라 →
/// [사진 수정하기](확대·이동해 2:3으로 맞추기) → 칸에 **칸 크기·둥글기 그대로** 들어간다(점선은 가려진다).
/// 바꾸려면 사진을 다시 누른다 — 지우는 `X`는 없다(사용자 2026-11-28).
///
/// - 이 사진은 프로필 **자유 사진**(미리 보기 큰 칸, `main_photo_key`)이다(사용자 2026-11-28).
/// - 사진 없이 `>`면 MSG17 확인 팝업([네]면 사진 없이 가입 — 기획서 261128, 사용자 2026-11-28 "기획서대로").
/// - `>`를 누르면 가입을 마친다(`OnboardingController.submitProfile` — 약관 동의 · 프로필 · 지역 · 관심사 ·
///   자기소개 · 사진을 차례로 보낸다). 끝나면 라우터가 메인으로 보낸다. 실패하면 이유를 말한다.
class PhotoStepScreen extends ConsumerStatefulWidget {
  const PhotoStepScreen({super.key});

  @override
  ConsumerState<PhotoStepScreen> createState() => _PhotoStepScreenState();
}

class _PhotoStepScreenState extends ConsumerState<PhotoStepScreen> {
  static const _dir = 'assets/images/scene_login/step7';

  /// 사진 칸(점선 그림 자리 그대로, 시안 282,1280 · 510×708).
  static const _slot = Rect.fromLTWH(282, 1280, 510, 708);

  /// 점선 칸의 모서리 둥글기(그림 실측 ≈ 60).
  static const _slotRadius = 60.0;

  Future<void> _pick() async {
    final source = await PhotoPickSheet.show(context);
    if (source == null || !mounted) return;
    final file = await ImagePicker().pickImage(
      source: source,
      // 너무 큰 원본은 줄여서 받는다(편집 화면 메모리). 자를 때 다시 1080 폭으로 맞춘다.
      maxWidth: 2400,
      maxHeight: 2400,
      imageQuality: 92,
    );
    if (file == null || !mounted) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    final cropped = await PhotoCropScreen.open(context, bytes);
    if (cropped == null) return;
    ref.read(onboardingProvider.notifier).setPhoto(cropped);
  }

  Future<String?> _finish() async {
    final l10n = L10n.of(context);
    final notifier = ref.read(onboardingProvider.notifier);
    if (ref.read(onboardingProvider).busy) return null;
    // 기획서 261128 MSG17 — 사진 없이 [>]면 *"등록된 프로필 사진이 없습니다. 이대로 진행할까요?"*, [네]면 가입을 마친다.
    if (ref.read(onboardingProvider).photo == null &&
        !await ConfirmDialog.show(context, l10n.onboardingMsgPhotoNone)) {
      return null;
    }
    final error = await notifier.submitProfile();
    if (error == null) return null; // 세션이 바뀌면 라우터가 메인으로 보낸다.
    return errorMessage(l10n, error);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final form = ref.watch(onboardingProvider);
    final photo = form.photo;

    return Stack(
      children: [
        OnboardingFrame(
          step: 7,
          illustration: OnboardingArt.illustPhoto,
          illustrationAt: const Offset(555, 148),
          illustrationSize: const Size(449, 421),
          question: l10n.onboardingPhotoQuestion,
          questionTop: 1040,
          contentBottom: 2205,
          content: (s) => [
            OnboardingFrame.centeredLine(
              s,
              top: 1150,
              child: OnboardingFrame.grayText(l10n.onboardingPhotoSub, s),
            ),
            // 칸 하나 — 사진이 없으면 점선 그림, 있으면 **같은 크기·같은 둥글기(60)**로 사진만(점선은 그리지 않는다).
            // 사진을 다시 누르면 바꾼다 — 지우는 `X`는 두지 않는다(사용자 2026-11-28, 실기기 S20).
            // ⚠️ 칸은 늘 같은 자리의 위젯 하나 — 사진 유무로 칸 수를 바꾸지 않는다(뒤 조각 자리가 밀리지 않게).
            Positioned(
              left: _slot.left * s,
              top: _slot.top * s,
              width: _slot.width * s,
              height: _slot.height * s,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _pick,
                child: photo == null
                    ? ArtImage(
                        form.gender == 'MALE'
                            ? '$_dir/button_profile_manphoto.png'
                            : '$_dir/button_profile_womanphoto.png',
                        width: 510,
                        height: 708,
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(_slotRadius * s),
                        child: Image.memory(photo, fit: BoxFit.cover),
                      ),
              ),
            ),
            OnboardingFrame.bullet(
              s,
              left: 219,
              top: 2075,
              text: l10n.onboardingPhotoGuideFace,
            ),
            OnboardingFrame.bullet(
              s,
              left: 219,
              top: 2150,
              text: l10n.onboardingPhotoGuideEdit,
            ),
          ],
          onBack: () => context.go(Routes.onboardingIntro),
          onNext: _finish,
        ),
        if (form.busy)
          const Positioned.fill(
            child: ColoredBox(
              color: Color(0x33000000),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );
  }
}
