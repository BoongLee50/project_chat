import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/design_canvas.dart';
import 'garden_art.dart';

/// 가든 카드 **메인 사진**에 얹는 자기소개(기획서 261228 4-1) — 40자까지 + `...`(시안 그대로 — 앱 글꼴의 `…`는 가운데에 뜬다), 끝에 「상세보기 ›」.
///
/// 「상세보기」만 버튼이다([onDetail] → [프로필 보기]). 글을 누르면 사진과 같이 다음 장([onTap]) —
/// "사진 어디를 눌러도 다음 장"(사용자 2026-11-15)이 글 자리에서만 안 되면 안 된다.
class CardIntro extends StatelessWidget {
  const CardIntro({
    super.key,
    required this.intro,
    required this.onDetail,
    required this.onTap,
  });

  final String intro;
  final VoidCallback onDetail;
  final VoidCallback onTap;

  static const int maxLength = 40;
  static const double _arrow = 1.4;

  /// 카드에 보일 글. 줄바꿈은 한 칸으로 편다(카드에서는 두세 줄뿐이다). 쓴 것이 없으면 `null`.
  static String? textOf(String? intro) {
    final flat = (intro ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
    if (flat.isEmpty) return null;
    final chars = flat.characters; // 이모지를 반으로 자르지 않게
    return chars.length <= maxLength
        ? flat
        : '${chars.take(maxLength).toString().trimRight()}...';
  }

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    final style = TextStyle(
      color: Colors.white,
      fontSize: GardenArt.introFontSize * s,
      fontWeight: FontWeight.w700,
      height: GardenArt.introLineHeight / GardenArt.introFontSize,
      // 밝은 옷·하늘 위에서도 읽히게(시안의 어두운 테두리).
      shadows: [
        Shadow(blurRadius: 6 * s, color: const Color(0xCC000000)),
        Shadow(blurRadius: 14 * s, color: const Color(0x99000000)),
      ],
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Text.rich(
        TextSpan(
          style: style,
          children: [
            TextSpan(text: '$intro '),
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: Semantics(
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onDetail,
                  child: Text.rich(
                    TextSpan(
                      text: '${L10n.of(context).gardenIntroDetail} ',
                      children: [
                        // 글꼴의 `›`는 시안보다 작다 — 키우되 줄 높이는 그대로.
                        TextSpan(
                          text: '›',
                          style: TextStyle(
                            fontSize: style.fontSize! * _arrow,
                            height: style.height! / _arrow,
                          ),
                        ),
                      ],
                    ),
                    style: style,
                    // 바깥 글이 이미 글자 크기 설정을 따른다 — 두 번 키우지 않게.
                    textScaler: TextScaler.noScaling,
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
