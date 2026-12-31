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
/// 넷째를 누르면 버튼을 죽이지 않고 **안내 팝업**으로 기획서 MSG8 *"관심사는 3개까지만…"*(`onboardingMsgInterestMax`)
/// — 온보딩만 토스트였다가 12-24에 팝업으로 모았다(수정사항 12-23).
///
/// **위는 고정, 목록만 움직인다**(기획서 261228 · 사용자 2026-12-31): 질문 · **고른 관심사 세 칸**(「관심1~3」 말풍선 + 칩,
/// 누르면 해제) · 가로줄까지가 판이고, 스크롤은 **가로줄 바로 밑**부터다 — 목록은 줄 밑으로 사라진다. 자리는 [InterestLayout].
/// 아직 안 고른 칸은 **비활성** — 같은 보라 칩과 말풍선을 흐리게 둔다([InterestLayout.offOpacity], 수정사항 20261231).
///
/// - 좌표(시안): 묶음 아이콘 95 · 이름 238 · 칩 265×114가 한 줄에 셋(95 / 409 / 722), 줄 간격 136.
/// - 칩은 **틀 그림(`frame_interest_*`) + 이름 글자**다. 고른 칩은 보라 틀·흰 글자.
/// - 묶음 아이콘은 묶음마다 그림 한 장(표의 `1단계_이미지 파일` → `InterestGroup.art`, 규격 `OnboardingArt.groupIconSizes`).
/// - `STEP 4` 배지는 새 시안에 없다. 시안의 진행 표시가 둘째 칸인 것은 그림 실수 — 넷째 칸 그대로.
/// - 하나도 안 골라도 된다(사용자 2026-11-28) — [>]에서 MSG9 확인 팝업([네]면 다음).
///
/// [edit]면 **프로필 [관심사 편집]**(`프로필 화면/6. 프로필_관심사 편집 화면`, 시안 2026-12-31) — 같은 조각이 진행 표시가 없는 만큼
/// 조금 위에 앉는다. 지금 관심사를 골라 둔 채 열고, [완료]에서 같은 규칙(0개면 MSG9)을 거쳐 `PUT /me/interests`로 저장하고 닫는다.
/// (이 시안에만 왼쪽 위 `<`가 없는데 폴더에 그림은 왔다 — 다른 편집 화면처럼 둔다.)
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
        ConfirmDialog.notice(
          context,
          l10n.onboardingMsgInterestMax(ProfileCatalog.maxInterests),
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

    final at = edit ? InterestLayout.edit : InterestLayout.step;

    return OnboardingFrame(
      step: edit ? null : 4,
      showBadge: false,
      illustration: OnboardingArt.illustInterest,
      illustrationAt: const Offset(530, 137),
      illustrationSize: const Size(479, 440),
      question: l10n.onboardingInterestQuestion(ProfileCatalog.maxInterests),
      questionTop: at.question,
      content: (s) => _pickedSlots(s, l10n, at, selected, toggle),
      // 가로줄 아랫변 — 여기서부터 스크롤 칸(사용자 2026-12-31).
      bodyTop: at.listTop,
      body: _InterestList(top: at.listTop, selected: selected, onTap: toggle),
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

/// 위쪽(고정) 조각의 시안 y — 가입 STEP 4와 프로필 [관심사 편집]이 다른 것은 이것뿐이다.
enum InterestLayout {
  step(question: 800, bubble: 931, chip: 1004, line: 1153),
  edit(question: 727, bubble: 882, chip: 972, line: 1136);

  const InterestLayout({
    required this.question,
    required this.bubble,
    required this.chip,
    required this.line,
  });

  /// 질문 줄의 글자 칸 윗변(글자 자체는 시안 819 · 746).
  final double question;

  /// 「관심1~3」 말풍선 · 고른 칩 · 가로줄(두께 [lineHeight])의 윗변.
  final double bubble;
  final double chip;
  final double line;

  static const double lineHeight = 4;

  /// 목록(스크롤 칸)이 시작하는 곳 = 가로줄 아랫변.
  double get listTop => line + lineHeight;

  /// 목록 맨 위에 있을 때 첫 묶음 아이콘의 윗변(두 시안이 같다).
  static const double firstGroup = 1230;

  /// 안 고른 칸(말풍선 + 칩)의 알파 — 비활성 그림이 따로 오지 않았다. 오면 그 그림으로 바꾼다.
  static const double offOpacity = 0.35;

  /// 말풍선 글자를 이만큼 위로 — 한·일 글자가 모두 몸통 한가운데에 오게(그려서 잼).
  static const double bubbleTextLift = 3;

  static const List<double> bubbleX = [136, 456, 769];
  static const List<double> chipX = [95, 409, 722];
}

/// 고른 관심사 세 칸 + 가로줄. 고른 칸을 누르면 해제된다(기획서 261228 STEP4).
List<Widget> _pickedSlots(
  double s,
  L10n l10n,
  InterestLayout at,
  List<String> selected,
  ValueChanged<String> onTap,
) => [
  for (var i = 0; i < InterestLayout.chipX.length; i++) ...[
    DesignPositioned(
      left: InterestLayout.chipX[i],
      top: at.chip,
      child: i < selected.length
          ? InterestChip(
              label: ProfileCatalog.interestLabel(l10n, selected[i]),
              on: true,
              onTap: () => onTap(selected[i]),
            )
          // 회색 테두리 칩은 목록의 "안 고름"과 같아 비활성으로 안 읽힌다 → 보라 칩을 흐리게(약관 [다음]의 비활성과 같은 느낌).
          : const Opacity(
              opacity: InterestLayout.offOpacity,
              child: InterestChip(label: '', on: true),
            ),
    ),
    DesignPositioned(
      left: InterestLayout.bubbleX[i],
      top: at.bubble,
      child: IgnorePointer(
        child: Opacity(
          opacity: i < selected.length ? 1 : InterestLayout.offOpacity,
          child: Stack(
            children: [
              const ArtImage(
                OnboardingArt.interestStep,
                width: 167,
                height: 68,
              ),
              // 글자는 꼬리를 뺀 몸통(높이 60) 가운데 — 글꼴 위 여백만큼 당긴다([InterestLayout.bubbleTextLift]).
              Positioned(
                left: 0,
                top: -InterestLayout.bubbleTextLift * s,
                width: 167 * s,
                height: 60 * s,
                child: Center(
                  child: Text(
                    l10n.onboardingInterestSlot(i + 1),
                    maxLines: 1,
                    style: TextStyle(
                      color: OnboardingArt.purple,
                      fontSize: 37 * s,
                      fontWeight: FontWeight.w600,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  ],
  DesignPositioned(
    left: 95,
    top: at.line,
    child: Container(
      width: 891 * s,
      height: InterestLayout.lineHeight * s,
      color: OnboardingArt.purple,
    ),
  ),
];

/// 스크롤 칸 — 묶음마다 [아이콘 + 이름] 한 줄과 칩 셋씩.
class _InterestList extends StatelessWidget {
  const _InterestList({
    required this.top,
    required this.selected,
    required this.onTap,
  });

  /// 스크롤 칸 윗변(시안 y) — [InterestLayout.listTop].
  final double top;
  final List<String> selected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    final l10n = L10n.of(context);

    return SingleChildScrollView(
      // 끝은 버튼 위로 조금 띄운다.
      padding: EdgeInsets.fromLTRB(
        95 * s,
        (InterestLayout.firstGroup - top) * s,
        92 * s,
        60 * s,
      ),
      child: _groupsColumn(s, l10n, ProfileCatalog.interestGroups),
    );
  }

  Widget _groupsColumn(double s, L10n l10n, List<InterestGroup> groups) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var g = 0; g < groups.length; g++) ...[
          // 마지막 칩 아랫변(1602) → 다음 묶음 아이콘(1692).
          if (g > 0) SizedBox(height: 90 * s),
          SizedBox(
            height: 87 * s,
            child: Row(
              children: [
                // 아이콘은 왼쪽(95)에 맞추고 이름은 늘 x 238 — 가장 넓은 아이콘(게임 패드)이 126이라 안 붙는다.
                SizedBox(
                  width: 143 * s,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: switch (OnboardingArt.groupIconSize(groups[g].art)) {
                      final Size size => ArtImage(
                        groups[g].art,
                        width: size.width,
                        height: size.height,
                      ),
                      null => Icon(
                        groups[g].icon,
                        size: 87 * s,
                        color: OnboardingArt.purple,
                      ),
                    },
                  ),
                ),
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
          // 아이콘 아랫변(1317) → 칩 윗변(1352).
          SizedBox(height: 35 * s),
          Wrap(
            spacing: 49 * s, // 95+265 → 409
            runSpacing: 22 * s, // 1352+114 → 1488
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
