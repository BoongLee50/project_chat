import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../../profile/data/models/profile_catalog.dart';
import '../../../../core/error/error_messages.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../../profile/presentation/providers/profile_edit_provider.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_frame.dart';

/// 온보딩 STEP 4 — 관심사(`그래픽 소스/로그인 화면/4. 관심사 등록 화면`, 2026-11-21 · 목록 2026-11-28).
///
/// **목록은 기획 표**(기획서 261128 2-2 STEP4 · 드라이브 `interest_category_options.xlsx`): 8묶음 39종(`INT001`~,
/// `ProfileCatalog.interestGroups`) · **최대 3개**(0개도 된다 — 사용자 2026-11-28). 고른 것은 가입을 마칠 때 프로필 관심사로 저장된다.
/// 넷째를 누르면 버튼을 죽이지 않고 **토스트(스낵바)** 로 기획서 MSG8 *"관심사는 3개까지만…"*(`onboardingMsgInterestMax`)
/// — 프로필 [관심사] 시트는 팝업이지만 온보딩은 토스트다(사용자 2026-11-21).
///
/// - 좌표(시안): 묶음 아이콘 95 · 이름 276(아이콘 칸 148 + 33) · 칩 265×114가 한 줄에 셋(95 / 409 / 722), 줄 간격 147.
/// - 칩은 **틀 그림(`frame_interest_*`) + 이름 글자**다. 고른 칩은 보라 틀·흰 글자.
/// - 묶음 아이콘은 묶음마다 그림 한 장(표의 `1단계_이미지 파일` → `InterestGroup.art`, 규격 `OnboardingArt.groupIconSizes`).
/// - 39종이 한 화면을 넘는다 → 판(머리·진행 표시·`STEP 4`·`<` `>`)은 고정이고, **`STEP 4`와 질문 사이(y 990)부터**
///   아래가 스크롤 칸이다 — 질문 문구도 스크롤 안에 있다(사용자 2026-11-21).
/// - 하나도 안 골라도 된다(사용자 2026-11-28) — [>]에서 MSG9 확인 팝업([네]면 다음).
///
/// [edit]면 **프로필 [관심사 편집]**(`프로필 화면. 프로필_관심사 편집 화면`, 2026-12-07) — STEP 배지가 없어 스크롤 칸이 흰 판 윗변(700)부터다
/// (질문 768). 지금 관심사를 골라 둔 채 열고, [완료]에서 같은 규칙(0개면 MSG9)을 거쳐 `PUT /me/interests`로 저장하고 닫는다.
class InterestStepScreen extends ConsumerStatefulWidget {
  const InterestStepScreen({super.key, this.edit = false});

  /// 프로필 편집 모드.
  final bool edit;

  @override
  ConsumerState<InterestStepScreen> createState() => _InterestStepScreenState();
}

class _InterestStepScreenState extends ConsumerState<InterestStepScreen> {
  /// 편집 모드의 고른 것(온보딩은 가입 초안 `onboardingProvider`).
  late List<String> _picked = [
    for (final code
        in ref.read(sessionProvider).profile?.interests ?? const <String>[])
      ProfileCatalog.canonInterest(code),
  ];
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final edit = widget.edit;
    final selected = edit ? _picked : ref.watch(onboardingProvider).interests;

    void toggle(String code) {
      if (!selected.contains(code) &&
          selected.length >= ProfileCatalog.maxInterests) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                l10n.onboardingMsgInterestMax(ProfileCatalog.maxInterests),
              ),
            ),
          );
        return;
      }
      if (edit) {
        setState(
          () => _picked = selected.contains(code)
              ? [...selected.where((c) => c != code)]
              : [...selected, code],
        );
      } else {
        ref.read(onboardingProvider.notifier).toggleInterest(code);
      }
    }

    return OnboardingFrame(
      step: edit ? null : 4,
      illustration: OnboardingArt.illustInterest,
      illustrationAt: const Offset(530, 137),
      illustrationSize: const Size(479, 440),
      // `STEP 4` 배지 아랫변(943)과 질문(1040) 사이 — 여기서부터 스크롤 칸.
      bodyTop: edit ? _InterestList.editTop : _InterestList.stepTop,
      body: _InterestList(
        top: edit ? _InterestList.editTop : _InterestList.stepTop,
        questionTop: edit ? 768 : 1040,
        question: l10n.onboardingInterestQuestion(ProfileCatalog.maxInterests),
        selected: selected,
        onTap: toggle,
      ),
      onBack: () => edit
          ? Navigator.of(context).pop()
          : context.go(Routes.onboardingResidence),
      onNext: () async {
        // 0개도 된다(사용자 2026-11-28) — 기획서 MSG9 *"선택하지 않았습니다. 이대로 진행할까요?"*로 묻고 [네]면 넘어간다.
        if (selected.isEmpty &&
            !await ConfirmDialog.show(
              context,
              l10n.onboardingMsgInterestNone,
            )) {
          return null;
        }
        if (!context.mounted) return null;
        if (!edit) {
          context.go(Routes.onboardingNickname);
          return null;
        }
        if (_saving) return null;
        _saving = true;
        final error = await ref
            .read(profileEditActionsProvider)
            .updateInterests(selected);
        _saving = false;
        if (error != null) {
          return context.mounted ? errorMessage(l10n, error) : null;
        }
        if (context.mounted) Navigator.of(context).pop();
        return null;
      },
    );
  }
}

/// 스크롤 칸 — 질문 한 줄, 그 아래 묶음마다 [아이콘 + 이름] 한 줄과 칩 셋씩.
class _InterestList extends StatelessWidget {
  const _InterestList({
    required this.top,
    required this.questionTop,
    required this.question,
    required this.selected,
    required this.onTap,
  });

  /// 스크롤 칸 윗변(시안 y) — `STEP 4` 배지 아랫변 943과 질문 1040의 가운데쯤.
  static const double stepTop = 990;

  /// 프로필 편집(배지 없음) — 흰 판 윗변쯤. 질문은 768.
  static const double editTop = 700;

  final double top;
  final double questionTop;

  final String question;
  final List<String> selected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    final l10n = L10n.of(context);
    final groups = ProfileCatalog.interestGroups;

    return SingleChildScrollView(
      // 칸 윗변(990 · 편집 700) → 질문(1040 · 편집 768). 끝은 버튼 위로 조금 띄운다.
      padding: EdgeInsets.only(top: (questionTop - top) * s, bottom: 60 * s),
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
                child: OnboardingFrame.questionText(question, s),
              ),
            ),
          ),
          // 질문 줄 아래(1150) → 첫 묶음 아이콘(1218).
          SizedBox(height: 68 * s),
          Padding(
            padding: EdgeInsets.fromLTRB(95 * s, 0, 92 * s, 0),
            child: _groupsColumn(s, l10n, groups),
          ),
        ],
      ),
    );
  }

  Widget _groupsColumn(double s, L10n l10n, List<InterestGroup> groups) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var g = 0; g < groups.length; g++) ...[
          // 마지막 칩 아랫변(1651) → 다음 묶음 아이콘(1764).
          if (g > 0) SizedBox(height: 113 * s),
          SizedBox(
            height: 127 * s,
            child: Row(
              children: [
                // 아이콘 칸은 가장 넓은 아이콘(게임 패드 148) 폭, 그 가운데에 둔다. 이름은 칸 끝에서
                // 33 띄운 x 276 — 시안의 251은 폭 123짜리 카메라 기준(123 + 33)이라 넓은 아이콘이면 붙는다.
                SizedBox(
                  width: 148 * s,
                  child: Align(
                    alignment: Alignment.center,
                    child: switch (OnboardingArt.groupIconSize(groups[g].art)) {
                      final Size size => ArtImage(
                        groups[g].art,
                        width: size.width,
                        height: size.height,
                      ),
                      null => Icon(
                        groups[g].icon,
                        size: 100 * s,
                        color: OnboardingArt.purple,
                      ),
                    },
                  ),
                ),
                SizedBox(width: 33 * s),
                Expanded(
                  child: Text(
                    ProfileCatalog.groupTitle(l10n, groups[g].code),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: OnboardingArt.purple,
                      fontSize: 64 * s,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // 아이콘 아랫변(1345) → 칩 윗변(1390).
          SizedBox(height: 45 * s),
          Wrap(
            spacing: 49 * s, // 95+265 → 409
            runSpacing: 33 * s, // 1390+114 → 1537
            children: [
              for (final item in groups[g].items)
                InterestChip(
                  label: ProfileCatalog.interestLabel(l10n, item.code),
                  on: selected.contains(item.code),
                  onTap: () => onTap(item.code),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// 칩 하나 — 틀 그림(265×114) 위에 이름. 길면(일본어 등) 줄여서 틀 안에. 프로필 메인의 관심사 줄도 쓴다([onTap] 없이).
class InterestChip extends StatelessWidget {
  const InterestChip({
    super.key,
    required this.label,
    required this.on,
    this.onTap,
  });

  final String label;
  final bool on;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 265 * s,
        height: 114 * s,
        child: Stack(
          alignment: Alignment.center,
          children: [
            ArtImage(
              on ? OnboardingArt.chipOn : OnboardingArt.chipOff,
              width: 265,
              height: 114,
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24 * s),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    // 시안 실측 — 안 고른 칩 회색(130,129,132) · 고른 칩 흰색.
                    color: on ? Colors.white : const Color(0xFF828184),
                    fontSize: 46 * s,
                    fontWeight: on ? FontWeight.w800 : FontWeight.w600,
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
