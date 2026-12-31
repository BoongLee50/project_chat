import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/authed_image.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../../../shared/widgets/person_face.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../../chat/presentation/widgets/request_popup.dart'
    show PopupLockGuide;
import '../../../chat/presentation/widgets/talk_art.dart' show RequestDetailArt;
import '../../../garden/presentation/widgets/photo_lock.dart';
import '../../../postinfo/data/models/post_info.dart';
import '../../../postinfo/presentation/providers/post_info_provider.dart';
import '../../../postinfo/presentation/screens/profile_view_screen.dart';
import '../../../profile/data/models/profile_catalog.dart';
import '../../../profile/presentation/widgets/profile_preview_view.dart';
import 'friend_art.dart';

/// 목록에서 받아 온 상대 정보 — [포스트 정보]를 못 읽어도 이것으로 그린다.
class FriendPerson {
  const FriendPerson({
    required this.userId,
    required this.nickname,
    this.age,
    this.gender,
    this.country,
    this.region,
    this.photoUrl,
  });

  final String userId;
  final String nickname;
  final int? age;
  final String? gender;
  final String? country;
  final String? region;
  final String? photoUrl;
}

/// [친구 포스트 정보] · [친구 신청 포스트 정보]의 공통 몸통(기획서 261228 7-1 · 7-2).
///
/// 흰 전체 화면: `<` · `[프로필]` / **포스트 사진**(좌우로 넘긴다, `1/9` · 이름·나이 · 나라·지역) /
/// `[원문]` · 글 / 동그란 버튼 둘. 자리는 대화방 [받은 신청] 상세와 픽셀까지 같다([RequestDetailArt]).
///
/// - 글은 **번역문이 기본**이고 `[원문]`을 누르면 원문으로 바뀐다. `[원문]`은 **나라가 다를 때만** 보인다
///   (같으면 자리만 남는다 — 기획 답 2026-12-24).
/// - 🚨 **스크롤하지 않는다.** 글이 길거나 화면이 낮으면 사진이 그만큼 줄어든다.
/// - `[프로필]`에서 신고·차단했으면 그 사람은 목록에서도 사라졌다 — 이 화면을 닫는다.
class FriendPostView extends ConsumerStatefulWidget {
  const FriendPostView({
    super.key,
    required this.person,
    required this.text,
    required this.translate,
    required this.left,
    required this.right,
    this.pinned = false,
  });

  final FriendPerson person;

  /// 친구의 소개 또는 신청 한마디(원문). 비어 있을 수 있다.
  final String text;

  /// 글을 내 언어로 옮긴다. 던지면 원문만 보여 준다.
  final Future<String> Function(String text, String target) translate;

  final Widget left;
  final Widget right;

  /// 고정한 친구면 사진 오른쪽 아래에 핀.
  final bool pinned;

  @override
  ConsumerState<FriendPostView> createState() => FriendPostViewState();
}

class FriendPostViewState extends ConsumerState<FriendPostView> {
  final _pages = PageController();
  int _page = 0;

  String? _translated;
  bool _showOriginal = false;

  /// 채팅창(흰 바탕)으로 넘어가는 중 — 상태바 글자를 밝게 되돌리지 않는다.
  bool keepDarkStatusBar = false;

  @override
  void initState() {
    super.initState();
    // 내 언어(Localizations)는 initState에서 못 읽는다 — 첫 프레임 뒤에 부른다.
    WidgetsBinding.instance.addPostFrameCallback((_) => _translate());
  }

  @override
  void dispose() {
    _pages.dispose();
    // 목록(어두운 바탕)에는 상태바 글자색을 정하는 위젯이 없다 — 여기서 되돌린다.
    if (!keepDarkStatusBar) {
      SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
    }
    super.dispose();
  }

  Future<void> _translate() async {
    if (widget.text.trim().isEmpty || !mounted) return;
    final target = Localizations.localeOf(context).languageCode;
    try {
      final result = await widget.translate(widget.text, target);
      if (mounted) setState(() => _translated = result);
    } catch (_) {
      // 번역이 안 되면 원문만 보인다.
    }
  }

  /// [프로필 보기]를 연다. 그 창은 닫히며 상태바 글자를 밝게 되돌리므로 다 사라진 뒤 다시 어둡게 한다.
  Future<void> openProfile() async {
    final route = profileViewRoute(widget.person.userId);
    final gone = await Navigator.of(context).push(route);
    if (gone == true) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    await route.completed;
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
      }
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final info = ref.watch(postInfoProvider(widget.person.userId));
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: info.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.moonlight),
          ),
          error: (_, _) => _body(context, null),
          data: (data) => _body(context, data),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, PostInfo? info) {
    final s = DesignCanvas.scaleOf(context);
    final text = widget.text;
    final translated = _translated;

    // 어느 한쪽 나라를 모르면 번역문이 원문과 다를 때만 보인다.
    final myCountry = ref.watch(sessionProvider).profile?.country;
    final partnerCountry = info?.country ?? widget.person.country;
    final showViewOriginal =
        text.trim().isNotEmpty &&
        (myCountry != null && partnerCountry != null
            ? myCountry != partnerCountry
            : translated != null && translated.trim() != text.trim());

    // 시안은 2640 높이다. 낮은 폰은 모자란 만큼 ① 맨 아래 여백 ② 글 아래 빈 자리 순으로 줄이고,
    // 그래도 모자라면 사진(`Expanded`)이 줄어든다.
    final media = MediaQuery.of(context);
    final drop = math.max(0.0, media.padding.top - 90 * s);
    var lack = math.max(0.0, 2640 * s + drop - media.size.height);
    final fullBelow = RequestDetailArt.below * s;
    final below = math.max(media.padding.bottom + 24 * s, fullBelow - lack);
    lack = math.max(0.0, lack - math.max(0.0, fullBelow - below));
    final textArea = math.max(0.0, RequestDetailArt.textArea * s - lack);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(drop: drop, onProfile: openProfile),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: RequestDetailArt.photoMargin * s,
            ),
            child: _PhotoCard(
              info: info,
              person: widget.person,
              controller: _pages,
              page: _page,
              onPageChanged: (i) => setState(() => _page = i),
              pinned: widget.pinned,
            ),
          ),
        ),
        SizedBox(height: RequestDetailArt.photoToOriginal * s),
        SizedBox(
          height: RequestDetailArt.viewOriginalSize.height * s,
          child: !showViewOriginal
              ? null
              : Padding(
                  padding: EdgeInsets.only(left: RequestDetailArt.textLeft * s),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () =>
                          setState(() => _showOriginal = !_showOriginal),
                      child: ArtImage(
                        RequestDetailArt.viewOriginal,
                        width: RequestDetailArt.viewOriginalSize.width,
                        height: RequestDetailArt.viewOriginalSize.height,
                      ),
                    ),
                  ),
                ),
        ),
        SizedBox(height: RequestDetailArt.originalToText * s),
        _Message(
          text: _showOriginal || translated == null ? text : translated,
          minHeight: textArea,
          maxHeight: RequestDetailArt.textMaxHeight(
            s,
            screenHeight: media.size.height,
            drop: drop,
            below: below,
          ),
        ),
        SizedBox(
          height: RequestDetailArt.acceptSize.height * s,
          child: Stack(
            children: [
              Positioned(
                left: RequestDetailArt.refuseLeft * s,
                top: 0,
                child: widget.left,
              ),
              Positioned(
                left: RequestDetailArt.acceptLeft * s,
                top: 0,
                child: widget.right,
              ),
            ],
          ),
        ),
        SizedBox(height: below),
      ],
    );
  }
}

/// 아래 동그란 버튼(그림). [onTap]이 `null`이면 처리하는 중이라 흐리다.
class FriendPostButton extends StatelessWidget {
  const FriendPostButton(
    this.asset, {
    super.key,
    this.height = 200,
    required this.onTap,
  });

  final String asset;
  final double height;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ArtImage(
        asset,
        width: 197,
        height: height,
        opacity: onTap == null ? 0.5 : 1,
      ),
    ),
  );
}

/// 머리 줄 — `<` · `[프로필]`. 아래 끝이 사진 윗변(305)이다.
class _Header extends StatelessWidget {
  const _Header({required this.drop, required this.onProfile});

  /// 상태바가 시안보다 높은 기기에서 내리는 거리.
  final double drop;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    // `<`가 가늘어 손가락이 빗나가기 쉽다 — 누르는 자리만 넓힌다.
    const pad = 30.0;

    return SizedBox(
      height: RequestDetailArt.photoTop * s + drop,
      child: Stack(
        children: [
          Positioned(
            left: (RequestDetailArt.backAt.dx - pad) * s,
            top: (RequestDetailArt.backAt.dy - pad) * s + drop,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).maybePop(),
              child: Padding(
                padding: EdgeInsets.all(pad * s),
                child: ArtImage(
                  RequestDetailArt.back,
                  width: RequestDetailArt.backSize.width,
                  height: RequestDetailArt.backSize.height,
                ),
              ),
            ),
          ),
          Positioned(
            right: RequestDetailArt.profileRight * s,
            top: RequestDetailArt.profileTop * s + drop,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onProfile,
              child: ArtImage(
                RequestDetailArt.profile,
                width: RequestDetailArt.profileSize.width,
                height: RequestDetailArt.profileSize.height,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 사진 칸 — 상대의 **오늘 포스트 사진**. 탭(오른쪽 반 다음 · 왼쪽 반 이전)·밀기로 넘긴다.
class _PhotoCard extends StatelessWidget {
  const _PhotoCard({
    required this.info,
    required this.person,
    required this.controller,
    required this.page,
    required this.onPageChanged,
    required this.pinned,
  });

  final PostInfo? info;
  final FriendPerson person;
  final PageController controller;
  final int page;
  final ValueChanged<int> onPageChanged;
  final bool pinned;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final s = DesignCanvas.scaleOf(context);

    // 오늘 포스트가 없으면 서버가 **프로필 사진 한 장**을 준다(PostInfo.photoUrls).
    final fallback = person.photoUrl;
    final photos =
        info?.photoUrls ?? (fallback == null ? const <String>[] : [fallback]);
    final total = info?.totalPhotos ?? photos.length;
    final showPage = (info?.hasTodayPost ?? false) && total > 0;
    // 넘길 수 있는 장수 — **잠긴 장도 센다**(달빛가든 카드와 같은 규칙).
    final pageCount = math.max(total, photos.length);

    final age = info?.age ?? person.age;
    final region = info != null && info!.regions.isNotEmpty
        ? info!.regions.first
        : person.region;
    final country = info?.country ?? person.country;
    final place = region != null
        ? ProfileCatalog.regionLabel(l10n, region)
        : (country == null ? null : ProfileCatalog.countryLabel(l10n, country));

    // 이름·나라가 흰 글자라 얼굴 그림의 바탕은 어둡게.
    final noPhoto = NoPhotoPanel(
      gender: info?.gender ?? person.gender,
      background: AppColors.surfaceHigh,
    );

    TextStyle white(double size) => TextStyle(
      color: Colors.white,
      fontSize: size * s,
      fontWeight: FontWeight.w700,
      height: 1,
      shadows: [Shadow(blurRadius: 14 * s, color: const Color(0x99000000))],
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(RequestDetailArt.photoRadius * s),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (photos.isEmpty)
            noPhoto
          else
            LayoutBuilder(
              builder: (context, box) => GestureDetector(
                // opaque가 없으면 사진 위 탭이 안 들어온다(함정 #38).
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) {
                  final next =
                      page + (d.localPosition.dx > box.maxWidth / 2 ? 1 : -1);
                  if (next < 0 || next >= pageCount) return;
                  controller.animateToPage(
                    next,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                  );
                },
                child: PageView.builder(
                  controller: controller,
                  itemCount: pageCount,
                  onPageChanged: onPageChanged,
                  itemBuilder: (context, i) => i < photos.length
                      ? AuthedImage(url: photos[i], fallback: noPhoto)
                      : PhotoLockBackdrop(mainPhotoUrl: photos.first),
                ),
              ),
            ),
          // 잠긴 장(오늘 내 포스트가 없을 때)이면 안내 + [새 사진 등록하기].
          if (page >= photos.length && photos.isNotEmpty)
            const PopupLockGuide(),
          // 글자·핀은 손가락을 받지 않는다 — 사진 넘기는 탭이 그대로 지나간다.
          Positioned(
            left: RequestDetailArt.nameLeft * s,
            right: 40 * s,
            top: RequestDetailArt.nameTop * s,
            child: IgnorePointer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                info?.nickname ?? person.nickname,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: white(80),
                              ),
                            ),
                            if (age != null) ...[
                              SizedBox(width: 30 * s),
                              Text('$age', style: white(80)),
                            ],
                          ],
                        ),
                      ),
                      if (showPage) ...[
                        SizedBox(width: 30 * s),
                        Text('${page + 1}/$total', style: white(76)),
                      ],
                    ],
                  ),
                  if (place != null) ...[
                    SizedBox(height: 30 * s),
                    Text(
                      place,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: white(62),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (pinned)
            Positioned(
              right: FriendArt.pinLargeRight * s,
              bottom: FriendArt.pinLargeBottom * s,
              child: IgnorePointer(
                child: ArtImage(
                  FriendArt.pinLarge,
                  width: FriendArt.pinLargeSize.width,
                  height: FriendArt.pinLargeSize.height,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 소개·신청 한마디 — **프로필의 자기소개와 같은 크기**다(수정사항 20261231).
///
/// 시안 자리(306)를 넘치면 사진이 줄어들고, [maxHeight]도 넘으면 글자를 줄여 다 담는다(스크롤 없음).
/// 신청 한마디(100자)는 줄지 않는다. 친구의 소개는 300자까지라 줄 수 있다 — 통째로 축소하면
/// 오른쪽이 비고 글자가 더 작아지므로, **줄을 다시 나누며** 들어가는 가장 큰 크기를 찾는다.
class _Message extends StatelessWidget {
  const _Message({
    required this.text,
    required this.minHeight,
    required this.maxHeight,
  });

  final String text;
  final double minHeight;
  final double maxHeight;

  TextStyle _fit(BuildContext context, double width, double height) {
    final full = ProfilePreviewView.introStyle(DesignCanvas.scaleOf(context));
    final base = DefaultTextStyle.of(context).style;
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.localeOf(context),
    );
    bool fits(double size) {
      painter
        ..text = TextSpan(
          text: text,
          style: base.merge(full.copyWith(fontSize: size)),
        )
        ..layout(maxWidth: width);
      return painter.height <= height;
    }

    var size = full.fontSize!;
    if (!fits(size)) {
      // 절반보다 작아져야 하는 글(줄바꿈만 잔뜩 넣은 글)은 아래 `FittedBox`가 마저 줄인다.
      var low = size / 2;
      for (var i = 0; i < 8; i++) {
        final mid = (low + size) / 2;
        fits(mid) ? low = mid : size = mid;
      }
      size = low;
    }
    painter.dispose();
    return full.copyWith(fontSize: size);
  }

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    const side = RequestDetailArt.textLeft;
    const gap = 44.0;
    final width = MediaQuery.sizeOf(context).width - side * 2 * s;
    final most = math.max(minHeight, maxHeight);

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight, maxHeight: most),
      child: Padding(
        padding: EdgeInsets.fromLTRB(side * s, 0, side * s, gap * s),
        child: Align(
          alignment: Alignment.topLeft,
          heightFactor: 1,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: Text(text, style: _fit(context, width, most - gap * s)),
            ),
          ),
        ),
      ),
    );
  }
}
