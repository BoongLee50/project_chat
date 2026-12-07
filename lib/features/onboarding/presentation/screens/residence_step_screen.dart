import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../../profile/data/models/profile_catalog.dart';
import '../../../../core/error/error_messages.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../../profile/presentation/providers/profile_edit_provider.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_frame.dart';

/// 온보딩 STEP 3 — 거주 지역(`그래픽 소스\로그인 화면\3. 거주 지역 선택 화면`).
///
/// 세 줄: **거주 국가 · 거주 지역 · 세부 지역**. 칸 그림은 고른 줄이 보라(`selectregion`), 안 고른 줄이 회색.
/// 이름표·값은 글자다. 줄을 누르면 고르는 시트가 뜬다(🚧 시트 그림은 아직 없다 — 코드로 그린다).
///
/// - 거주 국가는 처음에 **앱 언어의 나라**로 골라 둔다(한국어 → 한국, 그 밖 → 일본). 바꿀 수 있다 —
///   이것이 `users.country`가 되고, 앱 언어(타이틀 버튼)와는 다른 것이다.
/// - 지역·세부 지역은 프로필 **활동 지역**과 같은 3단계 목록(`ProfileCatalog.areasOf`, 드라이브 `region_options.xlsx`,
///   2026-11-28)이고, **세부 지역 코드**가 활동 지역 1곳으로 저장된다(남이 보는 프로필도 나중에 세부까지 보여 준다).
/// - 순서를 지킨다: 나라를 바꾸면 지역·세부가, 지역을 바꾸면 세부가 비워진다. 지역을 안 고르고 세부를 누르면
///   막지 않고 먼저 지역을 고르라고 말한다. 세 줄을 다 골라야 넘어간다.
///
/// [edit]면 **프로필 [거주 지역 수정]**(`프로필 화면. 프로필_거주지역 수정 화면`, 2026-12-07) — 지금 나라·지역·세부를 채워 열고,
/// 같은 규칙(세 줄 다)을 거쳐 [완료]에서 `PUT /me/residence`(나라 + 세부 지역 한 곳)로 저장하고 닫는다.
class ResidenceStepScreen extends ConsumerStatefulWidget {
  const ResidenceStepScreen({super.key, this.edit = false});

  /// 프로필 편집 모드.
  final bool edit;

  @override
  ConsumerState<ResidenceStepScreen> createState() =>
      _ResidenceStepScreenState();
}

class _ResidenceStepScreenState extends ConsumerState<ResidenceStepScreen> {
  // 편집 모드의 값(온보딩은 가입 초안 `onboardingProvider`).
  String? _country;
  String? _region;
  String? _place;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.edit) {
      final profile = ref.read(sessionProvider).profile;
      final regions = profile?.regions ?? const <String>[];
      final code = regions.isEmpty
          ? null
          : ProfileCatalog.canonRegion(regions.first);
      _country =
          profile?.country ??
          (code == null ? null : ProfileCatalog.countryOf(code));
      _region = code == null ? null : ProfileCatalog.areaOf(code)?.code;
      _place = code == null ? null : ProfileCatalog.placeOf(code)?.code;
      return;
    }
    // 첫 진입이면 앱 언어의 나라로 골라 둔다(첫 프레임 뒤 — build 중 상태 변경 금지).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ref.read(onboardingProvider).country != null) return;
      final ko = Localizations.localeOf(context).languageCode == 'ko';
      ref.read(onboardingProvider.notifier).setCountry(ko ? 'KR' : 'JP');
    });
  }

  Future<String?> _pick(List<(String, String)> options, String? current) {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.6,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              for (final (code, label) in options)
                ListTile(
                  title: Text(
                    label,
                    style: TextStyle(
                      color: code == current
                          ? OnboardingArt.purple
                          : OnboardingArt.ink,
                      fontSize: 17,
                      fontWeight: code == current
                          ? FontWeight.w800
                          : FontWeight.w500,
                    ),
                  ),
                  trailing: code == current
                      ? const Icon(
                          Icons.check_rounded,
                          color: OnboardingArt.purple,
                        )
                      : null,
                  onTap: () => Navigator.of(ctx).pop(code),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final edit = widget.edit;
    final form = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);
    final country = edit ? _country : form.country;
    final region = edit ? _region : form.region;
    final place = edit ? _place : form.place;

    // 순서를 지킨다(나라 → 지역 → 세부) — 온보딩 초안의 setCountry/setRegion과 같은 규칙.
    void setCountry(String code) => edit
        ? setState(() {
            if (_country != code) {
              _region = null;
              _place = null;
            }
            _country = code;
          })
        : notifier.setCountry(code);
    void setRegion(String code) => edit
        ? setState(() {
            if (_region != code) _place = null;
            _region = code;
          })
        : notifier.setRegion(code);
    void setPlace(String code) =>
        edit ? setState(() => _place = code) : notifier.setPlace(code);

    Future<void> pickCountry() async {
      final code = await _pick([
        for (final c in ProfileCatalog.countries)
          (c, ProfileCatalog.countryLabel(l10n, c)),
      ], country);
      if (code != null) setCountry(code);
    }

    void toast(String message) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    Future<void> pickRegion() async {
      if (country == null) return;
      final code = await _pick([
        for (final area in ProfileCatalog.areasOf(country))
          (area.code, ProfileCatalog.areaLabel(l10n, area.code)),
      ], region);
      if (code != null) setRegion(code);
    }

    Future<void> pickDetail() async {
      final area = region == null ? null : ProfileCatalog.areaOf(region);
      if (area == null) {
        toast(l10n.onboardingResidenceRegionFirst);
        return;
      }
      final code = await _pick([
        for (final p in area.places)
          (p.code, ProfileCatalog.cityLabel(l10n, p.code)),
      ], place);
      if (code != null) setPlace(code);
    }

    return OnboardingFrame(
      step: edit ? null : 3,
      illustration: OnboardingArt.illustResidence,
      illustrationAt: const Offset(557, 150),
      illustrationSize: const Size(428, 403),
      question: l10n.onboardingResidenceQuestion,
      questionTop: 1040,
      note: l10n.onboardingResidenceNote,
      noteTop: 1885,
      content: (s) => [
        _Row(
          top: 1245,
          label: l10n.onboardingResidenceCountry,
          value: country == null
              ? null
              : ProfileCatalog.countryLabel(l10n, country),
          placeholder: l10n.onboardingResidencePick,
          onTap: pickCountry,
        ),
        _Row(
          top: 1465,
          label: l10n.onboardingResidenceRegion,
          value: region == null ? null : ProfileCatalog.areaLabel(l10n, region),
          placeholder: l10n.onboardingResidencePick,
          onTap: pickRegion,
        ),
        _Row(
          top: 1685,
          label: l10n.onboardingResidenceDetail,
          value: place == null ? null : ProfileCatalog.cityLabel(l10n, place),
          placeholder: l10n.onboardingResidencePick,
          onTap: pickDetail,
        ),
      ],
      onBack: () => edit
          ? Navigator.of(context).pop()
          : context.go(Routes.onboardingBirth),
      onNext: () async {
        // 기획서 261128 MSG5 · 6 · 7(국가는 앱 언어의 나라로 미리 골라 두어 MSG5는 거의 안 나온다 — 사용자 2026-11-28).
        if (country == null) return l10n.onboardingMsgCountry;
        if (region == null) return l10n.onboardingMsgRegion;
        if (place == null) return l10n.onboardingMsgDetail;
        if (!edit) {
          context.go(Routes.onboardingInterest);
          return null;
        }
        final profile = ref.read(sessionProvider).profile;
        final unchanged =
            profile?.country == country &&
            (profile?.regions ?? const <String>[]).length == 1 &&
            ProfileCatalog.canonRegion(profile!.regions.first) == place;
        if (!unchanged) {
          if (_saving) return null;
          _saving = true;
          final error = await ref
              .read(profileEditActionsProvider)
              .updateResidence(country: country, code: place);
          _saving = false;
          if (error != null) {
            return context.mounted ? errorMessage(l10n, error) : null;
          }
        }
        if (context.mounted) Navigator.of(context).pop();
        return null;
      },
    );
  }
}

/// 한 줄 — 칸 그림(906×138) 위에 이름표(x 166)와 값(x 475). 값이 있으면 보라 칸·보라 글자.
class _Row extends StatelessWidget {
  const _Row({
    required this.top,
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onTap,
  });

  final double top;
  final String label;
  final String? value;
  final String placeholder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    final picked = value != null;
    return Positioned(
      left: 96 * s,
      top: top * s,
      width: 907 * s,
      height: 138 * s,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Stack(
          children: [
            ArtImage(
              picked ? OnboardingArt.regionOn : OnboardingArt.regionOff,
              width: picked ? 906 : 907,
              height: 138,
            ),
            Positioned(
              left: 70 * s,
              top: 0,
              bottom: 0,
              width: 230 * s,
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(
                      color: const Color(0xFF4A4C4B),
                      fontSize: 52 * s,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 379 * s,
              top: 0,
              bottom: 0,
              right: 150 * s,
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value ?? placeholder,
                    style: TextStyle(
                      color: picked
                          ? const Color(0xFF683DC4)
                          : const Color(0xFF6B6B6F),
                      fontSize: 52 * s,
                      fontWeight: picked ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
