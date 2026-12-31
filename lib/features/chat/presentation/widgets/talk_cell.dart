import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/util/korean_wrap.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/authed_image.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../../../shared/widgets/person_face.dart';
import 'talk_art.dart';

// 대화방 두 목록의 카드와, 친구 화면도 함께 쓰는 탭([ArtTabs]).

// ── 탭 ────────────────────────────────────────────────────
/// 그림 탭 두 개(고른 쪽 노랑 `_color` / 아닌 쪽 흰색 `_normal`) + 빨간 점 숫자.
///
/// 빨간 점은 **숫자가 있을 때만** 붙고, 숫자는 **99가 최대**다(기획사항 2026-09-19 —
/// "레드닷은 숫자표기 99가 최대치"). 기획서 261002도 "99개를 넘을 경우는 99개로 표기"로 맞춰졌다.
///
/// 탭 자리(`23, 356` / `571, 356`)·빨간 점 자리(`430, 377` / `977, 377`)는
/// 대화방과 친구 화면 시안이 **같다**.
class ArtTabs extends StatelessWidget {
  const ArtTabs({
    super.key,
    required this.index,
    required this.onChanged,
    required this.leftOn,
    required this.leftOff,
    required this.rightOn,
    required this.rightOff,
    required this.leftCount,
    required this.rightCount,
  });

  final int index;
  final ValueChanged<int> onChanged;
  final String leftOn;
  final String leftOff;
  final String rightOn;
  final String rightOff;
  final int leftCount;
  final int rightCount;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    final gap =
        TalkArt.tabReceiveLeft - TalkArt.tabListLeft - TalkArt.tabSize.width;

    Widget tab(int i, String on, String off, int count) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(i),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ArtImage(
            index == i ? on : off,
            width: TalkArt.tabSize.width,
            height: TalkArt.tabSize.height,
          ),
          if (count > 0)
            Positioned(
              left: TalkArt.redDotInTab.dx * s,
              top: TalkArt.redDotInTab.dy * s,
              child: RedDot(count: count),
            ),
        ],
      ),
    );

    return Row(
      children: [
        SizedBox(width: TalkArt.tabListLeft * s),
        tab(0, leftOn, leftOff, leftCount),
        SizedBox(width: gap * s),
        tab(1, rightOn, rightOff, rightCount),
      ],
    );
  }
}

/// 빨간 점 그림 위에 숫자(폰트 — 값이 변한다). 99가 최대.
class RedDot extends StatelessWidget {
  const RedDot({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    final text = count > 99 ? '99' : '$count';
    return Stack(
      alignment: Alignment.center,
      children: [
        ArtImage(
          TalkArt.redDot,
          width: TalkArt.redDotSize.width,
          height: TalkArt.redDotSize.height,
        ),
        Text(
          text,
          style: TextStyle(
            color: Colors.white,
            // 처음 값(한 자리 30 · 두 자리 26)에서 20% 키웠다(2026-10-04 사용자 결정).
            // 두 자리(`99`)도 점 지름(55) 안에 든다 — 글자 폭 ≈ 2 × 0.6 × 31 ≈ 37.
            fontSize: (text.length > 1 ? 31.2 : 36) * s,
            fontWeight: FontWeight.w800,
            height: 1,
          ),
        ),
      ],
    );
  }
}

// ── 목록 ───────────────────────────────────────────────────
/// 두 열 격자 — 끝이 가까워지면 [onNearEnd]로 다음 20개를 부른다.
class CellGrid extends StatelessWidget {
  const CellGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.onNearEnd,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final VoidCallback onNearEnd;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        // 두 줄쯤 남았을 때 미리 읽어 둔다.
        if (n.metrics.extentAfter < TalkArt.cellSize.height * 2 * s) {
          onNearEnd();
        }
        return false; // 당겨서 새로고침이 이 신호를 계속 받아야 한다
      },
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          TalkArt.cellLeft * s,
          TalkArt.tabsToGrid * s,
          TalkArt.cellLeft * s,
          TalkArt.cellGapY * s,
        ),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: TalkArt.cellGapX * s,
          mainAxisSpacing: TalkArt.cellGapY * s,
          childAspectRatio: TalkArt.cellSize.width / TalkArt.cellSize.height,
        ),
        itemCount: itemCount,
        itemBuilder: itemBuilder,
      ),
    );
  }
}

// ── 카드 ───────────────────────────────────────────────────
/// [대화 목록]·[받은 신청]의 한 칸 — 큰 **프로필 사진** + 파란 이름표(기획서 261228 6-1 · 6-2).
///
/// - 왼쪽 위: 접속 중이면 `● ON`, 아니면 시간(분·시간·일).
/// - 오른쪽 위 `N`: 확인 안 한 것이 있을 때만.
/// - [unreadText]: 안 읽은 글 — **11자까지 + `…`**. [받은 신청] 카드에는 없다(신청 글은 상세에서 본다).
/// - 이름표: 이름은 **8자까지** + 나이.
class TalkCell extends StatelessWidget {
  const TalkCell({
    super.key,
    required this.photoUrl,
    required this.gender,
    required this.nickname,
    required this.age,
    required this.online,
    required this.unconfirmed,
    required this.at,
    this.unreadText,
    required this.onTap,
  });

  final String? photoUrl;

  /// 사진이 없을 때의 얼굴 그림을 고른다(`MALE`/`FEMALE`).
  final String? gender;
  final String nickname;
  final int? age;
  final bool online;
  final bool unconfirmed;
  final DateTime? at;
  final String? unreadText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    final time = timeAgoWithin30Days(L10n.of(context), at);
    final unread = clipChars(unreadText ?? '', 11);
    final name = clipChars(nickname, 8);
    // 사진이 없거나 못 받으면 얼굴 그림(기획 답 2026-12-24 — 모든 화면 공통).
    // 바탕은 어둡게 — 시간이 흰 글자다. 얼굴은 안 읽은 글에 안 가리게 그 위쪽 가운데.
    final noPhoto = ColoredBox(
      color: AppColors.surfaceHigh,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: (TalkArt.cellSize.height - TalkArt.unreadTagAt.dy) * s,
        ),
        child: NoPhotoPanel(
          gender: gender,
          background: Colors.transparent,
          faceRatio: 0.74,
        ),
      ),
    );

    // 사진은 외곽선 **안쪽**까지만 — 선 두께만큼 밀어 넣고 곡률도 그만큼 줄인다(함정 #51·#52).
    final inset = TalkArt.cellLine * s;
    final radius = (TalkArt.cellRadius - TalkArt.cellLine) * s;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: EdgeInsets.all(inset),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: photoUrl == null
                  ? noPhoto
                  : AuthedImage(url: photoUrl!, fallback: noPhoto),
            ),
          ),
          Image.asset(TalkArt.cellFrame, fit: BoxFit.fill),
          Positioned(
            left: TalkArt.onlineAt.dx * s,
            top: TalkArt.onlineAt.dy * s,
            height: TalkArt.onlineSize.height * s,
            child: online
                ? ArtImage(
                    TalkArt.online,
                    width: TalkArt.onlineSize.width,
                    height: TalkArt.onlineSize.height,
                  )
                : Center(
                    child: Text(
                      time,
                      maxLines: 1,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 42 * s,
                        height: 1,
                        // 밝은 사진 위에서도 읽히게.
                        shadows: [
                          Shadow(
                            blurRadius: 4 * s,
                            color: const Color(0x99000000),
                          ),
                          Shadow(
                            blurRadius: 16 * s,
                            color: const Color(0xCC000000),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
          if (unconfirmed)
            Positioned(
              left: TalkArt.newMarkAt.dx * s,
              top: TalkArt.newMarkAt.dy * s,
              child: ArtImage(
                TalkArt.newMark,
                width: TalkArt.newMarkSize.width,
                height: TalkArt.newMarkSize.height,
              ),
            ),
          if (unread.isNotEmpty)
            _Tag(
              asset: TalkArt.unreadTag,
              at: TalkArt.unreadTagAt,
              size: TalkArt.unreadTagSize,
              alignment: Alignment.centerLeft,
              text: unread,
              fontSize: 41,
              weight: FontWeight.w500,
            ),
          _Tag(
            asset: TalkArt.nameTag,
            at: TalkArt.nameTagAt,
            size: TalkArt.nameTagSize,
            alignment: Alignment.center,
            text: age == null ? name : '$name $age',
            fontSize: 48,
            weight: FontWeight.w700,
          ),
        ],
      ),
    );
  }
}

/// 둥근 바탕 그림 위의 글 한 줄 — 넘치면 글자를 줄인다.
class _Tag extends StatelessWidget {
  const _Tag({
    required this.asset,
    required this.at,
    required this.size,
    required this.alignment,
    required this.text,
    required this.fontSize,
    required this.weight,
  });

  final String asset;
  final Offset at;
  final Size size;
  final Alignment alignment;
  final String text;
  final double fontSize;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    return Positioned(
      left: at.dx * s,
      top: at.dy * s,
      width: size.width * s,
      height: size.height * s,
      child: DecoratedBox(
        decoration: BoxDecoration(
          image: DecorationImage(image: AssetImage(asset), fit: BoxFit.fill),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: TalkArt.unreadTextInset * s,
          ),
          child: Align(
            alignment: alignment,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                maxLines: 1,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: fontSize * s,
                  fontWeight: weight,
                  height: 1.2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// [max]자까지 + `…`. 줄바꿈은 빈칸으로. 이모지가 반쪽으로 잘리지 않게 **보이는 글자 단위**로 자른다.
String clipChars(String text, int max) {
  final line = text.trim().replaceAll(RegExp(r'\s+'), ' ');
  final chars = line.characters;
  return chars.length <= max ? line : '${chars.take(max)}…';
}

/// 분·시간·일 단위. **30일이 넘으면 표시하지 않는다**(기획서 260919 6-1).
String timeAgoWithin30Days(L10n l10n, DateTime? at) {
  if (at == null) return '';
  final diff = DateTime.now().difference(at);
  if (diff.inDays >= 30) return '';
  if (diff.inMinutes < 1) return l10n.timeJustNow;
  if (diff.inMinutes < 60) return l10n.timeMinutesAgo(diff.inMinutes);
  if (diff.inHours < 24) return l10n.timeHoursAgo(diff.inHours);
  return l10n.timeDaysAgo(diff.inDays);
}

class CellLoading extends StatelessWidget {
  const CellLoading({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: CircularProgressIndicator(color: AppColors.moonlight),
  );
}

/// 빈 목록 안내 — **화면 중앙**(기획서 261228 6-1 · 6-2). 당겨서 새로고침은 그대로 된다.
class CellEmpty extends StatelessWidget {
  const CellEmpty({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: box.maxHeight,
          minWidth: box.maxWidth,
        ),
        child: Center(
          child: Padding(
            // 글자 크기·줄 간격·좌우 여백은 수정사항 12-21 `<대화방> <친구>` 값이다.
            padding: EdgeInsets.symmetric(
              horizontal: DesignCanvas.px(context, 70),
            ),
            child: Text(
              keepKoreanWords(message),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 14 * 1.3,
                height: 1.5 * 1.2,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
