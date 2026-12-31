import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/util/korean_wrap.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../../../shared/widgets/person_face.dart';
import 'friend_art.dart';

/// 사진 위 오른쪽 표시 — 핀과 N은 **같은 자리**라 하나만 선다.
enum FriendMark { none, pin, news }

/// [친구 목록]·[받은 신청]의 한 칸 — 동그란 **얼굴 사진** + 파란 이름표(기획서 261228 7-1 · 7-2).
class FriendCircle extends StatelessWidget {
  const FriendCircle({
    super.key,
    required this.photoUrl,
    required this.gender,
    required this.nickname,
    required this.age,
    required this.online,
    required this.time,
    required this.mark,
    required this.onTap,
  });

  final String? photoUrl;
  final String? gender;
  final String nickname;
  final int? age;
  final bool online;

  /// 접속 중이 아닐 때 `ON` 자리에 쓰는 글. 비어 있으면 아무것도 없다.
  final String time;
  final FriendMark mark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    const ring = FriendArt.ringSize;
    const left = (424 - ring) / 2;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: left * s,
            top: 0,
            width: ring * s,
            height: ring * s,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: SizedBox.square(
                  dimension: FriendArt.photoSize * s,
                  child: PersonFace(photoUrl: photoUrl, gender: gender),
                ),
              ),
            ),
          ),
          if (online || time.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              top: (FriendArt.presenceCenter - 30) * s,
              height: 60 * s,
              child: Center(
                child: online
                    ? ArtImage(
                        FriendArt.online,
                        width: FriendArt.onlineSize.width,
                        height: FriendArt.onlineSize.height,
                      )
                    : Text(
                        time,
                        maxLines: 1,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 40 * s,
                          height: 1.2,
                          // 밝은 사진 위에서도 읽히게.
                          shadows: [
                            Shadow(
                              blurRadius: 10 * s,
                              color: const Color(0xB3000000),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          if (mark != FriendMark.none)
            Positioned(
              left: (left + FriendArt.markAt.dx) * s,
              top: FriendArt.markAt.dy * s,
              child: ArtImage(
                mark == FriendMark.pin ? FriendArt.pin : FriendArt.newMark,
                width: FriendArt.markSize.width,
                height: FriendArt.markSize.height,
              ),
            ),
          Positioned(
            left: 0,
            top: FriendArt.nameTagTop * s,
            width: FriendArt.nameTagSize.width * s,
            height: FriendArt.nameTagSize.height * s,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(FriendArt.nameTag),
                  fit: BoxFit.fill,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 26 * s),
                child: Center(
                  // 긴 이름(최대 10자)은 자르지 않고 줄인다 — 누구인지 알아봐야 한다.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      age == null ? nickname : '$nickname $age',
                      maxLines: 1,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 48 * s,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 두 열 격자 — 끝이 가까워지면 [onNearEnd]로 다음 20개를 부른다.
class FriendCircleGrid extends StatelessWidget {
  const FriendCircleGrid({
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
        if (n.metrics.extentAfter < FriendArt.rowPitch * 2 * s) onNearEnd();
        return false; // 당겨서 새로고침이 이 신호를 계속 받아야 한다
      },
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          FriendArt.gridLeft * s,
          FriendArt.tabsToGrid * s,
          FriendArt.gridLeft * s,
          40 * s,
        ),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: FriendArt.gridGapX * s,
          mainAxisSpacing: (FriendArt.rowPitch - FriendArt.cellHeight) * s,
          mainAxisExtent: FriendArt.cellHeight * s,
        ),
        itemCount: itemCount,
        itemBuilder: itemBuilder,
      ),
    );
  }
}

/// 빈 목록 안내 — **화면 중앙**(기획서 261228 7-1). 당겨서 새로고침은 그대로 된다.
class FriendListNotice extends StatelessWidget {
  const FriendListNotice({super.key, required this.message});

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

/// 분·시간·일 단위. [hideAfter]를 **넘기면** 쓰지 않는다(빈 글).
String friendTime(L10n l10n, DateTime? at, {Duration? hideAfter}) {
  if (at == null) return '';
  final diff = DateTime.now().difference(at);
  if (hideAfter != null && diff > hideAfter) return '';
  if (diff.inMinutes < 1) return l10n.timeJustNow;
  if (diff.inMinutes < 60) return l10n.timeMinutesAgo(diff.inMinutes);
  if (diff.inHours < 24) return l10n.timeHoursAgo(diff.inHours);
  return l10n.timeDaysAgo(diff.inDays);
}
