import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimens.dart';
import '../../../../app/main_shell.dart';
import '../../../../app/open_popups.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/network/server_image.dart';
import '../../../../core/providers.dart';
import '../../../../core/util/freshness.dart';
import '../../../../shared/widgets/authed_image.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../data/models/feed_item.dart';
import '../../../daily/presentation/screens/daily_intro_screen.dart';
import '../../../postinfo/presentation/screens/profile_view_screen.dart';
import '../../../profile/data/models/profile_catalog.dart';
import '../../../store/presentation/screens/prime_screen.dart';
import '../providers/garden_provider.dart';
import '../widgets/comments_sheet.dart';
import '../widgets/card_frame.dart';
import '../widgets/card_intro.dart';
import '../widgets/chat_request_flow.dart';
import '../widgets/garden_art.dart';
import '../widgets/photo_lock.dart';
import '../widgets/swipe_deck.dart';
import '../../../../l10n/app_localizations.dart';

/// 달빛가든 — 포스트 사진 피드. 메인 셸의 l10n.gardenTitle 탭 본문. (기획서 4장)
///
/// 필터(성별·연령대·국가)·좋아요·스킵(스와이프)·댓글을 서버와 연동한다.
/// 대화 신청은 chat 도메인 구현 후 연결 예정.
class GardenScreen extends ConsumerWidget {
  const GardenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final feed = ref.watch(feedProvider);
    final scale = DesignCanvas.scaleOf(context);

    // 피드는 소켓으로 알려줄 방법이 없어, 탭에 다시 들어왔을 때 낡았으면 조용히 다시 읽는다.
    // (스킵했던 사람이 사진·프로필을 갱신하면 다시 뜨는 걸 여기서 반영한다)
    // 셸이 SafeArea로 상태바만큼 밀어 놨지만, 시안은 배경이 **화면 맨 위까지** 올라간다.
    // SafeArea 안에서는 padding·viewPadding이 둘 다 깎여 상태바 높이를 알 수 없으므로,
    // 화면(View)에서 직접 읽는다.
    final statusBar = MediaQueryData.fromView(View.of(context)).padding.top;

    return RefreshOnVisible(
      isVisible: ref.watch(selectedTabProvider) == MainTab.garden,
      onStale: () async {
        // 🚨 댓글창·팝업을 쓰는 중에는 바꾸지 않는다 — 댓글에 넣을 사진을 고르러 나갔다 오면
        // 창 뒤의 카드가 딴 사람으로 바뀌어, 닫았을 때 다른 카드가 나왔다(12-24 에뮬에서 겪음).
        if (ref.read(openPopupsProvider).count.value > 0) return;
        await ref.read(feedProvider.notifier).refreshIfStale();
      },
      child: Stack(
        // 배경을 상태바 뒤까지 올리려면 Stack이 자르지 않아야 한다(기본값은 자름).
        clipBehavior: Clip.none,
        children: [
          // 시안 배경(정원 야경) — 상태바 뒤까지 덮고 아래는 어둠으로 이어진다.
          Positioned(
            top: -statusBar,
            left: 0,
            right: 0,
            child: Image.asset(
              GardenArt.background,
              fit: BoxFit.fitWidth,
              alignment: Alignment.topCenter,
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              // 하단 5탭과 **좌우 폭을 맞춘다** — 시안에서 카드·필터·내비가 같은 선(23)에 있다.
              DesignCanvas.contentLeft * scale,
              // 시안 타이틀 위치(y=106).
              DesignCanvas.titleTopInSafeArea(context),
              DesignCanvas.contentLeft * scale,
              // 카드 아래 여백 — 포스트 화면과 **같은 값**이어야 카드 크기가 같다.
              DesignCanvas.cardBottomGap * scale,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 머리글(제목·안내 문구·Prime) + 필터 줄까지 간격을 **한 칸**으로 — 높이는 포스트와 같다.
                const _GardenHeader(),
                const _FilterBar(),
                SizedBox(height: GardenArt.filtersToCard * scale),
                Expanded(
                  child: feed.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.moonlight,
                      ),
                    ),
                    error: (error, _) => _Message(
                      icon: Icons.cloud_off,
                      title: l10n.gardenLoadFailed,
                      detail: '$error',
                      onRetry: () => ref.read(feedProvider.notifier).refresh(),
                    ),
                    // 🚨 **볼 사람이 없으면 배경만 남긴다 — 빈 상태 화면을 만들지 않는다**
                    // (기획 확정 2026-09-19).
                    //
                    // 기획서에 빈 상태가 **처음부터 없다.** 4-1은 대신
                    // *"모든 포스트 사진 풀이 소진 되었을 경우, 다시 반복하여 출력"* 이라
                    // **비는 상황 자체를 상정하지 않는다**(그 반복은 위 서비스가 이미 한다 —
                    // 후보가 바닥나면 스킵·15분 제외를 풀고 다시 채운다).
                    //
                    // 🚨 **그리고 앞으로도 안 만든다 — 빈 자리는 봇 데이터가 채울 예정이다.**
                    // *"유저가 없다면 봇 데이터를 출력"*(기획 2026-09-19). 그래서 안내 문구도
                    // 안내 그림도 요청하지 않았다. 자세한 것과 미리 정해야 할 것은
                    // [09 §4](docs/09-next-task-handoff.md)를 볼 것.
                    //
                    // 📌 `gardenEmptyTitle`/`gardenEmptyDetail` ARB 두 줄이 아직 남아 있지만
                    // **일부러 안 쓴다**(기획서에 없는, 우리가 지어낸 문구였다).
                    // 봇이 늦어져 임시 안내가 필요해지면 되살릴 수 있게 남겨 뒀다.
                    // (비어도 묶음은 둔다 — 마지막 카드가 날아가는 도중에 사라지지 않게.)
                    data: (items) => _FeedPager(items: items),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── 헤더 ─────────────────────────────────────────────────
/// 제목 · 안내 문구 · Prime(2026-11-15 시안 — 루나 버튼이 빠져 **Prime 혼자 오른쪽**, 제목 아래 **안내 문구**가 돌아왔다).
///
/// 🚨 **칸 높이는 포스트와 똑같이 둔다** — 머리글 줄(102~185) + 필터 줄까지 간격(185~356).
/// 이 높이가 두 화면 카드의 시작 위치를 정한다(`DesignCanvas.aboveCard`). 그 안에서 제목·문구·Prime은
/// **시안 좌표 그대로** 얹는다(Prime은 칸보다 위로 8 넘친다). 예전 Row 배치는 줄 높이를 가장 큰 그림이 정해
/// Prime이 83 → 92로 커지면 카드가 9만큼 밀렸다.
class _GardenHeader extends StatelessWidget {
  const _GardenHeader();

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    // 칸 원점 = 시안 (contentLeft, headerTop). 좌표를 그 기준으로 옮긴다.
    double x(double v) => (v - DesignCanvas.contentLeft) * s;
    double y(double v) => (v - DesignCanvas.headerTop) * s;

    return SizedBox(
      width: double.infinity,
      height: (DesignCanvas.headerHeight + DesignCanvas.headerToRow) * s,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 타이틀은 **이미지**다(글자가 구워져 있음). 일본어판은 이미지를 교체한다.
          Positioned(
            left: x(GardenArt.titleAt.dx),
            top: y(GardenArt.titleAt.dy),
            child: ArtImage(
              GardenArt.title,
              width: GardenArt.titleSize.width,
              height: GardenArt.titleSize.height,
            ),
          ),
          // 안내 문구 — 그림으로 오지 않아 폰트로 그린다(언어는 ARB가 바꾼다).
          // (Plan_4에서 빠졌다가 2026-11-15 시안에서 돌아왔다. 이번엔 Prime이 혼자라 문구와 겹치지 않는다)
          Positioned(
            left: x(GardenArt.subtitleAt.dx),
            top: y(GardenArt.subtitleAt.dy),
            child: Text(
              L10n.of(context).gardenSubtitle,
              maxLines: 1,
              style: TextStyle(
                color: Colors.white,
                fontSize: GardenArt.subtitleFontSize * s,
                fontWeight: FontWeight.w500,
                height: 1.0,
              ),
            ),
          ),
          Positioned(
            left: x(GardenArt.btnPrimeAt.dx),
            top: y(GardenArt.btnPrimeAt.dy),
            child: GestureDetector(
              onTap: () => Navigator.of(context).push(PrimeScreen.route()),
              child: ArtImage(
                GardenArt.btnPrime,
                width: GardenArt.btnPrimeSize.width,
                height: GardenArt.btnPrimeSize.height,
              ),
            ),
          ),
          // 🗑 루나상점 버튼은 없어졌다(기획서 261111 — 루나 폐지, 사용자 2026-11-14).
        ],
      ),
    );
  }
}

// ── 필터 바 ──────────────────────────────────────────────
class _FilterBar extends ConsumerWidget {
  const _FilterBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final filter = ref.watch(feedFilterProvider);
    final controller = ref.read(feedFilterProvider.notifier);

    // 시안(4-1)의 이 줄은 **네 칸**이다 — 성별·나이·국가 칩 셋 + **[달빛 한마디] 버튼**.
    //
    // ✅ 2026-09-14 전달본부터 **값마다 칩 그림**이 온다(`여자`·`20대`·`한국`).
    // 폰트로 덮어 그리던 방식을 걷어냈다 — 아이콘까지 값에 맞게 바뀌어야 하기 때문이다.
    return LayoutBuilder(
      builder: (context, constraints) {
        // 간격은 시안 좌표에서 나온다(칩 끝 → 다음 칩 시작, 2026-11-15 시안).
        final gGenderAge =
            GardenArt.filterAgeAt.dx -
            (GardenArt.filterGenderAt.dx +
                GardenArt.filterGenderSize.width); // 240 → 251
        final gAgeCountry =
            GardenArt.filterCountryAt.dx -
            (GardenArt.filterAgeAt.dx +
                GardenArt.filterAgeSize.width); // 478 → 488
        final gCountryDaily =
            GardenArt.btnDailyQuestionAt.dx -
            (GardenArt.filterCountryAt.dx +
                GardenArt.filterCountrySize.width); // 705 → 705

        // 🚨 **줄 폭을 상수로 굳히지 말 것.** 예전엔 시안의 1031을 박아 뒀는데,
        // `달빛 한마디` 그림이 330 → 335로 커진 전달본에서 **줄이 1.9px 넘쳐 잘렸다.**
        // 실제로 놓을 것들의 합으로 재면 그림 규격이 또 바뀌어도 저절로 맞는다.
        final designRow =
            GardenArt.filterGenderSize.width +
            gGenderAge +
            GardenArt.filterAgeSize.width +
            gAgeCountry +
            GardenArt.filterCountrySize.width +
            gCountryDaily +
            GardenArt.btnDailyQuestionSize.width;

        final s = constraints.maxWidth / designRow;
        final gapGenderAge = gGenderAge * s;
        final gapAgeCountry = gAgeCountry * s;
        final gapCountryDaily = gCountryDaily * s;

        return Row(
          children: [
            _ArtMenu<String>(
              art: GardenArt.filterGender,
              size: GardenArt.filterGenderSize,
              scale: s,
              // 고르지 않았으면 그림에 구워진 `성별`이 그대로 보인다.
              artByValue: GardenArt.filterGenderByValue,
              options: {
                l10n.commonAll: null,
                l10n.genderFemale: 'FEMALE',
                l10n.genderMale: 'MALE',
              },
              current: filter.gender,
              onPick: controller.selectGender,
            ),
            SizedBox(width: gapGenderAge),
            _ArtMenu<int>(
              art: GardenArt.filterAge,
              size: GardenArt.filterAgeSize,
              scale: s,
              artByValue: GardenArt.filterAgeByValue,
              options: {
                l10n.commonAll: null,
                l10n.ageDecade(10): 10,
                l10n.ageDecade(20): 20,
                l10n.ageDecade(30): 30,
                l10n.ageDecade(40): 40,
              },
              current: filter.ageDecade,
              onPick: controller.selectAge,
            ),
            SizedBox(width: gapAgeCountry),
            _ArtMenu<String>(
              art: GardenArt.filterCountry,
              size: GardenArt.filterCountrySize,
              scale: s,
              artByValue: GardenArt.filterCountryByValue,
              options: {
                l10n.commonAll: null,
                l10n.countryKorea: 'KR',
                l10n.countryJapan: 'JP',
              },
              current: filter.country,
              onPick: controller.selectCountry,
            ),
            SizedBox(width: gapCountryDaily),
            // 네 번째 칸 — 드롭다운이 아니라 화면을 바꾸는 버튼이다(기획 4-1 "데일리 참여 이벤트").
            //
            // 2026-11-15 그림은 **칩들보다 크다**(121 vs 92~94) — 시안에서 24 위(332)에서 시작해 위로 삐져나온다.
            // 줄 높이는 칩이 정하게 두고 이 그림만 위로 넘치게 그린다 — 줄이 커지면 카드가 밀린다.
            SizedBox(
              width: GardenArt.btnDailyQuestionSize.width * s,
              height: GardenArt.filterAgeSize.height * s,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    top:
                        (GardenArt.btnDailyQuestionAt.dy -
                            GardenArt.filterGenderAt.dy) *
                        s,
                    child: GestureDetector(
                      onTap: () =>
                          Navigator.of(context).push(DailyIntroScreen.route()),
                      child: ArtImage(
                        GardenArt.btnDailyQuestion,
                        width: GardenArt.btnDailyQuestionSize.width,
                        height: GardenArt.btnDailyQuestionSize.height,
                        scale: s,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// 시안 칩(이미지)을 누르면 드롭다운이 뜬다.
/// **칩은 통째로 이미지, 목록 글자는 ARB** — 이 앱의 UI 언어 두 종류가 한 위젯에 같이 있다.
///
/// ✅ **2026-09-14 전달본부터 값마다 칩 그림이 온다.** 그전에는 라벨 그림 한 장에
/// 고른 값을 **폰트로 덮어 그렸는데**, 이제 `여자`·`20대`·`한국`이 각각 한 장이라
/// **아이콘까지 값에 맞게 바뀐다**(여성 아이콘·태극기). 폰트로는 못 하던 것이다.
///
/// 🚨 **그림이 있는 값만 고를 수 있다.** [artByValue]에 없는 값이 오면 라벨 그림으로
/// 되돌아간다 — 칩이 비어 보이지 않게 하기 위해서다(값을 늘리려면 그림을 먼저 받는다).
class _ArtMenu<T> extends StatelessWidget {
  const _ArtMenu({
    required this.art,
    required this.size,
    required this.scale,
    required this.options,
    required this.current,
    required this.onPick,
    this.artByValue = const {},
  });

  /// 아무것도 고르지 않았을 때의 칩(`성별`·`나이`·`국가`).
  final String art;

  /// 고른 값 → 그 값이 박힌 칩 그림.
  final Map<T, String> artByValue;

  /// 시안 원본 픽셀(1080 캔버스 기준).
  final Size size;

  /// 필터 바가 한 줄에 딱 맞도록 계산한 배율.
  final double scale;

  /// 표시명 → 값(전체는 null)
  final Map<String, T?> options;
  final T? current;
  final ValueChanged<T?> onPick;

  @override
  Widget build(BuildContext context) {
    final w = size.width * scale;
    final h = size.height * scale;

    return PopupMenuButton<String>(
      color: AppColors.surfaceHigh,
      onSelected: (name) => onPick(options[name]),
      itemBuilder: (context) => [
        for (final entry in options.entries)
          PopupMenuItem(
            value: entry.key,
            child: Text(
              entry.key,
              style: TextStyle(
                color: entry.value == current
                    ? AppColors.moonlight
                    : AppColors.textPrimary,
                fontSize: 15,
              ),
            ),
          ),
      ],
      child: SizedBox(
        width: w,
        height: h,
        // 고른 값의 칩이 있으면 그것을, 없으면 라벨 칩을 그린다.
        child: ArtImage(
          (current == null ? null : artByValue[current as T]) ?? art,
          width: size.width,
          height: size.height,
          scale: scale,
        ),
      ),
    );
  }
}

// ── 피드 카드 ────────────────────────────────────────────
/// 좌우 스와이프로 스킵하며 다음 카드로 넘어간다(기획서 4-1). 움직임은 [SwipeDeck], 여기서는 목록과 사진 받기.
class _FeedPager extends ConsumerStatefulWidget {
  const _FeedPager({required this.items});

  final List<FeedItem> items;

  @override
  ConsumerState<_FeedPager> createState() => _FeedPagerState();
}

class _FeedPagerState extends ConsumerState<_FeedPager> {
  /// 첫 사진을 미리 받아 둘 **다음 사람 수**. 한 장이 100KB 안팎이라 셋이면 300KB쯤이고,
  /// 1초에 한 명씩 넘겨도 다음 사진이 먼저 와 있다.
  static const _peopleAhead = 3;

  /// 넘긴 뒤 이만큼 이하로 남으면 다음 쪽을 받는다 — 미리 받을 세 명이 늘 있게.
  /// 📌 서버는 쪽을 보낼 때 그 10명을 "노출"로 센다. 너무 이르면 못 본 사람까지 세므로 더 키우지 말 것.
  static const _loadMoreAt = 4;

  /// 마지막으로 미리 받기를 시작한 묶음 — 좋아요·댓글 수만 바뀐 것에는 다시 돌지 않는다.
  String _preloaded = '';

  @override
  void initState() {
    super.initState();
    _preloadSoon();
  }

  @override
  void didUpdateWidget(_FeedPager old) {
    super.didUpdateWidget(old);
    _preloadSoon();
  }

  void _preloadSoon() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) _preload();
  });

  /// 곧 볼 사진을 미리 받는다. **먼저** 이 사람의 둘째 장과 다음 사람들의 첫 장, **그다음** 이 사람의 나머지 —
  /// 빠르게 넘기는 동안에는 안 볼 나머지 장을 받느라 다음 사람이 늦어지지 않는다.
  ///
  /// 같은 사진은 두 번 받지 않는다: 받는 중이면 하나로 합치고, 받은 것은 폰에 남는다([ServerImageLoader]).
  Future<void> _preload() async {
    final item = widget.items.firstOrNull;
    if (item == null) return;
    final rest = item.photoUrls.skip(1);
    final soon = [
      ...rest.take(1),
      for (final next in widget.items.skip(1).take(_peopleAhead))
        ...next.photoUrls.take(1),
    ];
    final batch = [item.userId, ...soon].join('\n');
    if (batch == _preloaded) return;
    _preloaded = batch;
    await Future.wait(soon.map(_fetch));
    if (!mounted || _preloaded != batch) return;
    await Future.wait(rest.skip(1).map(_fetch));
  }

  Future<void> _fetch(String url) => precacheImage(
    ServerImage(url, ref.read(serverImageLoaderProvider)),
    context,
    onError: (_, _) {}, // 미리 받기는 덤 — 볼 때 다시 받는다.
  );

  Future<void> _skip(FeedItem item) async {
    final notifier = ref.read(feedProvider.notifier);
    final left = widget.items.length - 1;
    final skipping = notifier.skip(item);
    if (left <= _loadMoreAt) notifier.loadMore();
    final error = await skipping;
    if (error != null && mounted) {
      ConfirmDialog.notice(context, errorMessage(L10n.of(context), error));
    }
  }

  @override
  Widget build(BuildContext context) => SwipeDeck<FeedItem>(
    items: widget.items,
    idOf: (item) => item.userId,
    builder: (_, item) => _FeedCard(item: item),
    onSwiped: _skip,
  );
}

/// 한 사람의 카드.
class _FeedCard extends ConsumerStatefulWidget {
  const _FeedCard({required this.item});

  final FeedItem item;

  @override
  ConsumerState<_FeedCard> createState() => _FeedCardState();
}

class _FeedCardState extends ConsumerState<_FeedCard> {
  FeedItem get _item => widget.item;

  /// 지금 보고 있는 사진(0부터). 사람마다 카드가 따로라 새 사람은 늘 처음 장부터다.
  int _page = 0;

  /// 넘길 수 있는 장수 — **잠긴 장도 센다**(무료는 3번째부터 흐린 안내 장이 된다).
  int _pageCount(FeedItem item) => item.totalPhotos > item.photoUrls.length
      ? item.totalPhotos
      : item.photoUrls.length;

  /// 사진 넘기기 — **사진 어디를 눌러도 다음 장**, 마지막 장 다음은 **처음 장**으로 돈다.
  ///
  /// 📌 사용자 결정 2026-11-15: 기획 4-1의 "우측 탭은 다음, 좌측 탭은 이전"을 바꿨다 — 좌우를 가려 누르기 번거롭다.
  /// 이전 장으로 가는 길은 없다(한 바퀴 돌면 된다). 잠긴 장(3번째부터)도 똑같이 한 장으로 센다.
  /// 2026-10-04부터 팝업 없이 **카드에서 바로** 넘긴다.
  void _nextPage(FeedItem item) {
    final count = _pageCount(item);
    if (count < 2) return;
    setState(() => _page = (_page + 1) % count);
  }

  Future<void> _like() async {
    final error = await ref.read(feedProvider.notifier).like(_item);
    if (error != null && mounted) {
      _notice(errorMessage(L10n.of(context), error));
    }
  }

  /// 대화 신청 팝업(기획 4-3) — 댓글의 `⋯` 메뉴와 같은 길이다([runChatRequestFlow]).
  Future<void> _requestChat(FeedItem item) =>
      runChatRequestFlow(context, ref, userId: item.userId, onError: _notice);

  void _notice(String message) {
    ConfirmDialog.notice(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final item = _item;
    final photos = item.photoUrls;
    // 서버가 준 것보다 뒤의 장은 **잠긴 장**이다(무료 + 오늘 내 포스트 없음 → 앞 2장만 온다).
    final locked = _page >= photos.length;
    // 메인 사진에는 자기소개, 나머지(잠긴 장도)와 소개를 안 쓴 사람은 관심사(기획서 261228 4-1).
    final intro = _page == 0 ? CardIntro.textOf(item.intro) : null;
    final interestArts = [
      for (final code in item.interests) ?GardenArt.interestArt[code],
    ];

    return LayoutBuilder(
      builder: (context, cardBox) => Stack(
        fit: StackFit.expand,
        // 앨범패스 외곽선은 여백만큼 **상자 밖으로** 그린다 — 자르면 다시 안으로 들어간다.
        clipBehavior: Clip.none,
        children: [
          // 사진은 **선 안쪽으로 밀어 넣어** 어떤 경우에도 밖으로 못 나가게 한다.
          Padding(
            padding: EdgeInsets.all(
              CardFrame.photoInset(context, item.decorated),
            ),
            child: ClipRRect(
              // 외곽선 그림의 **실측 곡률**에서 밀어 넣은 만큼 뺀 값.
              // 카드가 세로로 눌린 만큼 자르는 쪽도 같이 눌러야 해 **타원 반경**을 쓴다.
              borderRadius: CardFrame.clipRadius(
                context,
                Size(cardBox.maxWidth, cardBox.maxHeight),
                item.decorated,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (photos.isEmpty)
                    const ColoredBox(color: AppColors.surface)
                  else
                    GestureDetector(
                      // ⚠️ opaque가 없으면 **탭이 아예 안 들어온다.** GestureDetector의 기본값은
                      // deferToChild이고 Image는 자기 자신을 히트테스트하지 않아, 사진 위를 눌러도
                      // 아무 일이 일어나지 않는다(함정 #38).
                      behavior: HitTestBehavior.opaque,
                      // **누르고 뗐을 때만** 사진을 넘긴다(`onTapUp` = tap-up). 어디를 눌러도 다음 장([_nextPage]).
                      // 이 카드의 좌우 스와이프는 **사람을 넘기는 동작**이라, 손가락이 닿자마자
                      // 넘기면 스와이프하려던 손짓이 사진을 넘겨 버린다. 탭 인식기는 손가락이
                      // 조금이라도 밀리면 스스로 물러나므로 두 제스처가 부딪히지 않는다.
                      onTapUp: (_) => _nextPage(item),
                      child: locked
                          ? PhotoLockBackdrop(mainPhotoUrl: photos.first)
                          : AuthedImage(url: photos[_page]),
                    ),

                  // 가독성 스크림.
                  //
                  // ⚠️ **IgnorePointer가 반드시 있어야 한다.** `DecoratedBox`는 자기 자신을
                  // 히트테스트하고(`RenderDecoratedBox.hitTestSelf` → `BoxDecoration.hitTest`는
                  // 사각형 안이면 true), 이게 카드 전체를 덮고 있어서 **아래 사진의 탭을 전부
                  // 먹어 버린다.** 좌우로 넘겨 보는 기능이 그동안 조용히 죽어 있던 원인이다(함정 #38).
                  const IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x99000000),
                            Color(0x00000000),
                            Color(0x00000000),
                            Color(0xE6000000),
                          ],
                          stops: [0.0, 0.22, 0.5, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // 잠긴 장(3번째부터)이면 안내 + [새 사진 등록하기]. 이름·좋아요 줄은 그대로 위에 남는다.
                  if (locked && photos.isNotEmpty) const PhotoLockGuide(),

                  // 상단: 이름 · 국기 · PICK · ON · NEW (+ 아래 줄에 활동 지역)
                  Positioned(
                    top: 16,
                    left: 16,
                    // 장수 표기(카드 위에 따로 그린다)와 겹치지 않게 그 자리까지 비운다.
                    right: _pageCount(item) > 1
                        ? cardBox.maxWidth -
                              GardenArt.pageCountAt.dx *
                                  DesignCanvas.scaleOf(context)
                        : 16,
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
                                      [
                                        item.nickname,
                                        if (item.age != null) '${item.age}',
                                      ].join(' '),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  // 국기 — 한·일은 시안 그림(2026-09-14에 일장기도 받았다).
                                  // 그 밖의 나라는 이모지로 둔다(기기마다 모양이 다르지만 그림이 없다).
                                  if (item.flag.isNotEmpty) ...[
                                    const SizedBox(width: 8),
                                    if (GardenArt.flagOf(item.country)
                                        case final flag?)
                                      ArtImage(
                                        flag,
                                        width: GardenArt.flagSize.width,
                                        height: GardenArt.flagSize.height,
                                      )
                                    else
                                      Text(
                                        item.flag,
                                        style: const TextStyle(fontSize: 20),
                                      ),
                                  ],
                                  if (item.pick) ...[
                                    const SizedBox(width: 8),
                                    const ArtImage(
                                      GardenArt.badgePick,
                                      width: 144,
                                      height: 71,
                                    ),
                                  ],
                                  // 접속 중 — 그림 `● ON`(2026-12-01). 시안의 오른쪽 위 자리는 `1/9`가 쓴다.
                                  if (item.online) ...[
                                    const SizedBox(width: 8),
                                    ArtImage(
                                      GardenArt.badgeOnline,
                                      width: GardenArt.badgeOnlineSize.width,
                                      height: GardenArt.badgeOnlineSize.height,
                                    ),
                                  ],
                                  // 가입 7일 이내 — 그림 `NEW`(12-09 164×73). 시안에 자리가 없어 ON 뒤.
                                  if (item.newUser) ...[
                                    const SizedBox(width: 8),
                                    ArtImage(
                                      GardenArt.badgeNew,
                                      width: GardenArt.badgeNewSize.width,
                                      height: GardenArt.badgeNewSize.height,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                        // 활동 지역(기획 §2-5) — 있는 사람만. 코드는 서버가, 문구는 여기서.
                        // 핀 아이콘 없이 **흰 글자만**, 이름 아래 한 줄(기획 수정 2026-10-04).
                        if (item.region != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              ProfileCatalog.regionLabel(
                                L10n.of(context),
                                item.region!,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // 하단: 자기소개(메인 사진) 또는 관심사 + 좋아요/댓글/대화 신청
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (intro != null)
                          Padding(
                            // 시안의 글은 아이콘 줄(왼쪽 20)보다 조금 안쪽에서 시작한다.
                            padding: EdgeInsets.only(
                              left: math.max(
                                0,
                                GardenArt.introLeft *
                                        DesignCanvas.scaleOf(context) -
                                    20,
                              ),
                            ),
                            child: CardIntro(
                              intro: intro,
                              onDetail: () =>
                                  showProfileView(context, item.userId),
                              onTap: () => _nextPage(item),
                            ),
                          )
                        // 관심사 — **그림이 있는 것만** 보인다(기획 수정 2026-10-04).
                        // 그림이 온 건 아직 `영화` 한 장이라 대부분의 카드는 이 줄이 비어 있다.
                        // 그림이 오면 `GardenArt.interestArt`에 한 줄 넣으면 저절로 나타난다.
                        else if (interestArts.isNotEmpty) ...[
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final art in interestArts)
                                ArtImage(
                                  art,
                                  width: GardenArt.interestSize.width,
                                  height: GardenArt.interestSize.height,
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                        Row(
                          children: [
                            _ArtCount(
                              asset: GardenArt.iconHeart,
                              width: 72,
                              height: 67,
                              label: '${item.likes}',
                              // 하루 한 번 — 이미 눌렀으면 흐려지고 다시 눌러도 늘지 않는다.
                              done: item.likedByMe,
                              onTap: _like,
                            ),
                            const SizedBox(width: 20),
                            _ArtCount(
                              asset: GardenArt.iconComment,
                              width: GardenArt.iconCommentSize.width,
                              height: GardenArt.iconCommentSize.height,
                              label: '${item.comments}',
                              onTap: () => showPostCommentsSheet(context, item),
                            ),
                            const Spacer(),
                            // 대화 신청 — 100자 메시지를 적어 보낸다(기획서 4-3)
                            GestureDetector(
                              onTap: () => _requestChat(item),
                              child: const ArtImage(
                                GardenArt.btnChatRequest,
                                width: 144,
                                height: 145,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 카드 외곽선 — 클립 **바깥**에 얹어야 모서리가 안 깎인다.
          // 앨범 패스·프라임을 가진 사람의 포스트는 **무지개빛**이다(기획 화면 26·29).
          CardFrame(decorated: item.decorated),

          // 몇 장째인지(`1/9`) — **포스트 카드와 같은 크기·자리**(사용자 2026-11-15, `PostArt.countAt`·`countFontSize`).
          // 두 카드는 자리·폭이 같아(23, 475 ~ 1055) 카드 기준 좌표를 그대로 쓴다. 함께 맞출 것.
          //
          // **잠겨 있어도 전체 장수는 알린다** — 몇 장이 더 있는지 보여야
          // 눌러 볼 마음이 생기고, 그게 사진 등록을 유도하는 장치다.
          // 글자는 탭을 사진으로 흘려보낸다(눌러도 다음 장).
          if (_pageCount(item) > 1)
            Positioned(
              left: GardenArt.pageCountAt.dx * DesignCanvas.scaleOf(context),
              top: GardenArt.pageCountAt.dy * DesignCanvas.scaleOf(context),
              child: IgnorePointer(
                child: Text(
                  '${_page + 1}/${_pageCount(item)}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize:
                        GardenArt.pageCountFontSize *
                        DesignCanvas.scaleOf(context),
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 시안 아이콘 + 숫자. 숫자는 **폰트**라 그대로 두고 아이콘만 그림으로 바꿨다.
class _ArtCount extends StatelessWidget {
  const _ArtCount({
    required this.asset,
    required this.width,
    required this.height,
    required this.label,
    required this.onTap,
    this.done = false,
  });

  final String asset;
  final double width;
  final double height;
  final String label;
  final VoidCallback onTap;

  /// 이미 누른 상태(좋아요). **하루 한 번**이라 다시 눌러도 소용없다는 걸 흐리게 알린다 —
  /// 눌리는데 아무 일도 안 일어나면 고장으로 읽힌다.
  final bool done;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // 이미지는 자기를 히트테스트하지 않는다(함정 #38).
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Opacity(
        opacity: done ? 0.55 : 1.0,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ArtImage(asset, width: width, height: height),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.detail,
    required this.onRetry,
  });

  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.pagePad),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.textMuted, size: 48),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: Text(l10n.commonRetry)),
          ],
        ),
      ),
    );
  }
}
