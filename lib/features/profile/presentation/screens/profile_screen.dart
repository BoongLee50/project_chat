import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/main_shell.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/error/api_exception.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/authed_image.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../../onboarding/presentation/screens/interest_step_screen.dart';
import '../../../onboarding/presentation/screens/intro_step_screen.dart';
import '../../../onboarding/presentation/screens/nickname_step_screen.dart';
import '../../../onboarding/presentation/screens/residence_step_screen.dart';
import '../../../onboarding/presentation/widgets/onboarding_frame.dart';
import '../../../onboarding/presentation/widgets/photo_crop_screen.dart';
import '../../../onboarding/presentation/widgets/photo_pick_sheet.dart';
import '../../data/datasources/profile_api.dart';
import '../../data/models/me_profile.dart';
import '../../data/models/profile_catalog.dart';
import '../providers/profile_edit_provider.dart';
import 'profile_preview_screen.dart';

/// 프로필 — 메인 셸의 다섯째 탭. **새 프로필 UI 메인**(`그래픽 소스\프로필 화면\1. 프로필 메인 화면`, 2026-12-07).
///
/// 위(보라 머리)는 닉네임 · [미리보기] · 얼굴 사진(동그라미 + 카메라)이고, 아래는 **줄 다섯**이다 —
/// 닉네임 · 프로필 사진(자유 사진) · 자기 소개 · 관심사 · 거주 지역. 줄마다 오른쪽 `>`가 있고 줄을 누르면 고친다:
///
/// | 줄 | 누르면 |
/// |---|---|
/// | 얼굴 사진(카메라) | [프로필 사진 추가] 시트 → [사진 편집하기](동그라미) → 바로 올린다 |
/// | 닉네임 | [닉네임 수정](STEP 5 화면의 편집 모드) |
/// | 프로필 사진 | 시트 → [사진 편집하기](2:3) → 바로 올린다 |
/// | 자기 소개 · 관심사 · 거주 지역 | 각 STEP 화면의 편집 모드(STEP 배지 없이, 아래 [완료]) |
///
/// - 편집 화면은 **온보딩 화면을 그대로 쓴다** — 시안이 같은 그림·같은 좌표다(대조 도구 SHARED).
/// - 옛 [작성하기]의 진행도(25%씩)·사진 [제거]는 새 시안에 없다 → 없앴다(07 §4 12-07 [프로필]).
/// - 아래가 길어(자기소개 300자) **머리 아래만 스크롤한다**(기획 2026-10-04의 예외 그대로).
/// - 🚧 로그아웃은 시안에 자리가 없다 — 머리 오른쪽 위 `…`에 그대로 둔다(사용자 2026-11-15).
///
/// 좌표는 시안 `1. 프로필 메인 화면_좌표값.png`(1080 캔버스).
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

/// 메인 화면 그림.
abstract final class ProfileMainArt {
  static const _dir = 'assets/images/scene_profile/main';

  /// 머리 배경(보라 + 필기체 `Profile`, 1080×718).
  static const top = '$_dir/back_porfile_maintop.png';
  static const preview = '$_dir/button_preview.png'; // 371×112, 한·일
  static const camera = '$_dir/button_profile_face.png'; // 145×145
  static const faceFrame = '$_dir/frame_profile_face.png'; // 414×420 흰 동그라미
  static const faceMan = '$_dir/frame_profile_manface.png'; // 398×405
  static const faceWoman = '$_dir/frame_profile_womanface.png';
  static const photoMan = '$_dir/button_profile_mansphoto.png'; // 310×430
  static const photoWoman = '$_dir/button_profile_womansphoto.png';
  static const next = '$_dir/button_next_grey.png'; // 40×67

  /// 줄 사이 보라 선(891×4) — 약관 동의 화면 그림과 같다(SHARED).
  static const divider =
      'assets/images/scene_login/terms/icon_porfile_agreefillbar.png';

  /// 값 글자색(시안 실측 회색) · 자기소개 본문(옅은 회색).
  static const value = Color(0xFF828184);
  static const body = Color(0xFF8E8E93);
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  /// 사진을 올리는 중인 칸(그 칸에 스피너).
  ProfilePhotoSlot? _uploading;

  /// 머리 높이(시안 y) — 흰 판 윗변(≈629)의 둥근 곳 아래, 첫 줄(731) 위.
  static const double _headerHeight = 700;

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _open(Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

  /// 사진 바꾸기 — 시트(앨범/카메라) → 편집(얼굴은 동그라미) → 바로 올린다.
  Future<void> _changePhoto(ProfilePhotoSlot slot) async {
    if (_uploading != null) return;
    final source = await PhotoPickSheet.show(context);
    if (source == null || !mounted) return;
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 2400,
      maxHeight: 2400,
      imageQuality: 92,
    );
    if (file == null || !mounted) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    final cropped = await PhotoCropScreen.open(
      context,
      bytes,
      face: slot == ProfilePhotoSlot.face,
      confirmLeave: true,
    );
    if (cropped == null || !mounted) return;
    setState(() => _uploading = slot);
    final ApiException? error = await ref
        .read(profileEditActionsProvider)
        .updatePhoto(cropped, slot: slot, contentType: 'image/png');
    if (!mounted) return;
    setState(() => _uploading = null);
    if (error != null) _toast(errorMessage(L10n.of(context), error));
  }

  /// `<` — 백키와 같이 **바로 전에 있던 주메뉴 탭**으로(수정사항 20261212 — 프로필은 주메뉴가 사라지는 뎁스).
  void _back() => ref.read(selectedTabProvider.notifier).state = ref.read(
    previousTabProvider,
  );

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(sessionProvider).profile;
    if (profile == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.moonlight),
      );
    }
    final s = DesignCanvas.scaleOf(context);
    final male = profile.gender == 'MALE';
    // 시안은 머리 배경이 **화면 맨 위(상태바 뒤)부터**다 — 셸의 SafeArea가 밀어 둔 만큼 끌어올린다.
    // SafeArea 안에서는 상태바 높이를 알 수 없어 화면(View)에서 읽는다(포스트·가든과 같은 방식, 함정 #32).
    final view = MediaQueryData.fromView(View.of(context));
    final statusBar = view.padding.top;
    // 프로필은 주메뉴가 없는 뎁스라(수정사항 20261212) 셸의 SafeArea가 아래(제스처 막대 자리)를 비워 두면
    // 셸 바탕(검정)이 띠로 보인다 — 흰 판을 화면 맨 아래까지 이어 칠한다.
    final navBar = view.padding.bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: Colors.white,
        child: Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: -navBar,
              height: navBar,
              child: AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle.light.copyWith(
                  systemNavigationBarColor: Colors.white,
                  systemNavigationBarIconBrightness: Brightness.dark,
                ),
                child: const ColoredBox(color: Colors.white),
              ),
            ),
            Column(
              children: [
                SizedBox(
                  height: (_headerHeight * s - statusBar).clamp(
                    0.0,
                    double.infinity,
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: -statusBar,
                        height: _headerHeight * s,
                        child: _Header(
                          profile: profile,
                          male: male,
                          statusBar: statusBar,
                          uploading: _uploading == ProfilePhotoSlot.face,
                          onBack: _back,
                          onPreview: () => Navigator.of(
                            context,
                          ).push(ProfilePreviewScreen.route()),
                          onFace: () => _changePhoto(ProfilePhotoSlot.face),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.moonlight,
                    onRefresh: () =>
                        ref.read(sessionProvider.notifier).refresh(),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      // 머리 아랫변(700) → 첫 줄(731). 아래는 마지막 줄 밑을 넉넉히.
                      padding: EdgeInsets.only(
                        top: (731 - _headerHeight) * s,
                        bottom: 120 * s,
                      ),
                      child: _Rows(
                        profile: profile,
                        male: male,
                        photoUploading: _uploading == ProfilePhotoSlot.main,
                        onNickname: () =>
                            _open(const NicknameStepScreen(edit: true)),
                        onPhoto: () => _changePhoto(ProfilePhotoSlot.main),
                        onIntro: () => _open(const IntroStepScreen(edit: true)),
                        onInterests: () =>
                            _open(const InterestStepScreen(edit: true)),
                        onResidence: () =>
                            _open(const ResidenceStepScreen(edit: true)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 머리 — 보라 배경 · 흰 판 윗변 · `<` · 닉네임 · [미리보기] · 얼굴 사진 + 카메라 · 로그아웃(`…`).
class _Header extends ConsumerWidget {
  const _Header({
    required this.profile,
    required this.male,
    required this.statusBar,
    required this.uploading,
    required this.onBack,
    required this.onPreview,
    required this.onFace,
  });

  final MeProfile profile;
  final bool male;

  /// 상태바 높이 — `<`·`…`는 그 아래로(누를 수 있게).
  final double statusBar;
  final bool uploading;
  final VoidCallback onBack;
  final VoidCallback onPreview;
  final VoidCallback onFace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = DesignCanvas.scaleOf(context);
    final l10n = L10n.of(context);
    final empty = ArtImage(
      male ? ProfileMainArt.faceMan : ProfileMainArt.faceWoman,
      width: 398,
      height: 405,
    );

    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        const Positioned(
          left: 0,
          top: 0,
          child: ArtImage(ProfileMainArt.top, width: 1080, height: 718),
        ),
        // 흰 판의 둥근 윗변 — 온보딩과 같은 그림·같은 자리.
        Positioned(
          left: -1 * s,
          top: 629 * s,
          child: const ArtImage(
            OnboardingArt.cardTop,
            width: 1083,
            height: 365,
          ),
        ),
        // `<`(65,64) — 상태바에 걸리면 그 아래로. 누르는 자리는 넉넉히.
        Positioned(
          left: 35 * s,
          top: (64 * s > statusBar ? 64 * s : statusBar) - 30 * s,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onBack,
            child: Padding(
              padding: EdgeInsets.all(30 * s),
              child: const ArtImage(
                OnboardingArt.editBack,
                width: 52,
                height: 98,
              ),
            ),
          ),
        ),
        // 닉네임 — 필기체 `Profile` 아래, [미리보기] 폭(95~466)의 가운데.
        Positioned(
          left: 95 * s,
          top: 318 * s,
          width: 371 * s,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              profile.nickname ?? '',
              maxLines: 1,
              style: TextStyle(
                color: Colors.white,
                fontSize: 84 * s,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
          ),
        ),
        DesignPositioned(
          left: 95,
          top: 441,
          child: Semantics(
            button: true,
            label: l10n.profileMainPreview,
            excludeSemantics: true,
            child: GestureDetector(
              onTap: onPreview,
              child: const ArtImage(
                ProfileMainArt.preview,
                width: 371,
                height: 112,
              ),
            ),
          ),
        ),
        // 얼굴 사진 — 흰 동그라미(528,131) 안에 사진(537,138 · 398×405). 없으면 성별 그림.
        const DesignPositioned(
          left: 528,
          top: 131,
          child: ArtImage(ProfileMainArt.faceFrame, width: 414, height: 420),
        ),
        Positioned(
          left: 537 * s,
          top: 138 * s,
          width: 398 * s,
          height: 405 * s,
          child: GestureDetector(
            onTap: onFace,
            child: ClipOval(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (profile.photoUrl == null)
                    empty
                  else
                    AuthedImage(url: profile.photoUrl!, fallback: empty),
                  if (uploading)
                    const ColoredBox(
                      color: Colors.black38,
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        DesignPositioned(
          left: 842,
          top: 395,
          child: Semantics(
            button: true,
            label: l10n.profileMainFaceChange,
            excludeSemantics: true,
            child: GestureDetector(
              onTap: onFace,
              child: const ArtImage(
                ProfileMainArt.camera,
                width: 145,
                height: 145,
              ),
            ),
          ),
        ),
        // 🚧 로그아웃 — 시안에 자리가 없다. 다른 곳으로 옮길 때까지 머리 오른쪽 위에 둔다(사용자 2026-11-15).
        Positioned(
          right: 4 * s,
          top: statusBar,
          child: PopupMenuButton<String>(
            icon: const Icon(Icons.more_horiz, color: Colors.white),
            color: AppColors.surfaceHigh,
            onSelected: (value) {
              if (value == 'signOut') {
                ref.read(sessionProvider.notifier).signOut();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'signOut',
                child: Text(
                  l10n.profileLogout,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 줄 다섯 — 이름(95) · 값(446) · `>`(946), 줄 사이 보라 선(95, 891×4).
class _Rows extends StatelessWidget {
  const _Rows({
    required this.profile,
    required this.male,
    required this.photoUploading,
    required this.onNickname,
    required this.onPhoto,
    required this.onIntro,
    required this.onInterests,
    required this.onResidence,
  });

  final MeProfile profile;
  final bool male;
  final bool photoUploading;
  final VoidCallback onNickname;
  final VoidCallback onPhoto;
  final VoidCallback onIntro;
  final VoidCallback onInterests;
  final VoidCallback onResidence;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    final l10n = L10n.of(context);
    final intro = profile.intro?.trim() ?? '';
    final region = profile.regions.isEmpty ? null : profile.regions.first;

    // 시안: 이름 → 선 · 선 → 다음 이름(60).
    Widget divider() => Padding(
      padding: EdgeInsets.only(left: 95 * s, top: 0, bottom: 56 * s),
      child: const Align(
        alignment: Alignment.centerLeft,
        child: ArtImage(ProfileMainArt.divider, width: 891, height: 4),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 닉네임(731) → 선(874).
        _Row(
          label: l10n.profileMainNickname,
          value: profile.nickname,
          onTap: onNickname,
        ),
        SizedBox(height: 75 * s),
        divider(),
        // 프로필 사진(934) — 칸(446,934 · 310×430) → 선(1451).
        _Row(
          label: l10n.profileMainPhoto,
          onTap: onPhoto,
          // ⚠️ Align으로 감쌀 것 — 값 칸(Expanded)의 폭으로 늘어나 2:3이 깨졌다(에뮬 확인).
          valueChild: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 310 * s,
              height: 430 * s,
              child: _MainPhoto(
                url: profile.mainPhotoUrl,
                empty: ArtImage(
                  male ? ProfileMainArt.photoMan : ProfileMainArt.photoWoman,
                  width: 310,
                  height: 430,
                ),
                uploading: photoUploading,
              ),
            ),
          ),
        ),
        SizedBox(height: 87 * s),
        divider(),
        // 자기 소개(1511) — 글(1616) → 선(1889).
        _Row(label: l10n.profileMainIntro, onTap: onIntro),
        if (intro.isNotEmpty)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onIntro,
            child: Padding(
              padding: EdgeInsets.fromLTRB(95 * s, 37 * s, 150 * s, 0),
              child: Text(
                intro,
                style: TextStyle(
                  color: ProfileMainArt.body,
                  fontSize: 44 * s,
                  height: 1.1,
                ),
              ),
            ),
          ),
        SizedBox(height: 100 * s),
        divider(),
        // 관심사(1949) — 칩(2051, 265×114 · 칩 사이 24) → 선(2256).
        _Row(label: l10n.profileInterests, onTap: onInterests),
        if (profile.interests.isNotEmpty)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onInterests,
            child: Padding(
              padding: EdgeInsets.fromLTRB(95 * s, 34 * s, 60 * s, 0),
              child: Wrap(
                spacing: 24 * s,
                runSpacing: 24 * s,
                children: [
                  for (final code in profile.interests)
                    InterestChip(
                      label: ProfileCatalog.interestLabel(l10n, code),
                      on: true,
                    ),
                ],
              ),
            ),
          ),
        SizedBox(height: 91 * s),
        divider(),
        // 거주 지역(2316) — "경기도, 성남".
        _Row(
          label: l10n.onboardingResidenceRegion,
          value: region == null
              ? null
              : ProfileCatalog.areaPlaceLabel(l10n, region),
          onTap: onResidence,
        ),
      ],
    );
  }
}

/// 한 줄 — 이름(95) · 값(446, 글자 또는 [valueChild]) · `>`(946). 줄 전체를 누를 수 있다.
class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.onTap,
    this.value,
    this.valueChild,
  });

  final String label;
  final String? value;
  final Widget? valueChild;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    final style = TextStyle(
      fontSize: 58 * s,
      fontWeight: FontWeight.w800,
      height: 1.15,
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 95 * s),
          SizedBox(
            width: (446 - 95 - 16) * s,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                label,
                maxLines: 1,
                style: style.copyWith(color: OnboardingArt.ink),
              ),
            ),
          ),
          SizedBox(width: 16 * s),
          Expanded(
            child:
                valueChild ??
                Text(
                  value ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style.copyWith(color: ProfileMainArt.value),
                ),
          ),
          SizedBox(width: 16 * s),
          const ArtImage(ProfileMainArt.next, width: 40, height: 67),
          SizedBox(width: (1080 - 946 - 40) * s),
        ],
      ),
    );
  }
}

/// 프로필(자유) 사진 칸 — 없으면 점선 그림, 있으면 그 칸 모양(둥글기 ≈36)으로 사진만.
class _MainPhoto extends StatelessWidget {
  const _MainPhoto({
    required this.url,
    required this.empty,
    required this.uploading,
  });

  final String? url;
  final Widget empty;
  final bool uploading;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    final radius = BorderRadius.circular(36 * s);
    return Stack(
      fit: StackFit.expand,
      children: [
        if (url == null)
          empty
        else
          ClipRRect(
            borderRadius: radius,
            // 맨 `Image.network`는 안 된다 — `/files?key=`는 상대경로 + JWT라 AuthedImage로.
            child: AuthedImage(url: url!, fallback: empty),
          ),
        if (uploading)
          ClipRRect(
            borderRadius: radius,
            child: const ColoredBox(
              color: Colors.black38,
              child: Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }
}
