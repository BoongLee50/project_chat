import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/main_shell.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimens.dart';
import '../../../../core/error/api_exception.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/util/freshness.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/authed_image.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../widgets/post_art.dart';
import '../../../garden/presentation/widgets/card_frame.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../../garden/presentation/widgets/comments_sheet.dart';
import '../../../garden/presentation/widgets/garden_art.dart';
import '../../../store/data/models/store_models.dart';
import '../../../store/presentation/providers/store_provider.dart';
import '../../../store/presentation/screens/boost_screen.dart';
import '../../../store/presentation/screens/prime_screen.dart';
import '../../data/models/my_post.dart';
import '../providers/post_provider.dart';
import 'post_album_screen.dart';

/// 홈 — 오늘의 포스트. 메인 셸의 '포스트' 탭 본문. (기획서 3장, 01 문서 §1.3)
///
/// 사진 등록/삭제·메인 지정·공유하기를 서버와 연동한다.
///
/// 시안(3-1)의 구성은 셋뿐이다 — **상단 바 / 패스·부스트 두 버튼 / 포스트 카드**.
/// 이름·지역·PICK·좋아요·댓글·[포스트 공유하기]는 전부 **카드 안에 얹힌다.**
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final postState = ref.watch(myPostProvider);

    // 앨범 패스를 사면 등록 규칙(사진 장수·시간 제한)이 달라진다. 서버가 판정하므로
    // 패스 보유 여부가 바뀐 순간 포스트 상태를 다시 읽어야 화면이 따라온다.
    ref.listen(walletProvider, (previous, next) {
      final before = previous?.valueOrNull?.has(StoreKind.albumPass);
      final after = next.valueOrNull?.has(StoreKind.albumPass);
      if (before != null && after != null && before != after) {
        ref.read(myPostProvider.notifier).refresh();
      }
    });

    // 시안 배경(밤 풍경) — 달빛가든과 같은 방식으로 **상태바 뒤까지** 올린다.
    // SafeArea 안에서는 padding·viewPadding이 둘 다 깎여 상태바 높이를 알 수 없으므로
    // 화면(View)에서 직접 읽는다(함정 #32).
    final statusBar = MediaQueryData.fromView(View.of(context)).padding.top;

    // 받은 좋아요·댓글 수는 탭에 다시 들어왔을 때(또는 앱 복귀) 낡았으면 조용히 다시 읽는다.
    return RefreshOnVisible(
      isVisible: ref.watch(selectedTabProvider) == MainTab.post,
      onStale: () => ref.read(myPostProvider.notifier).refreshIfStale(),
      child: Stack(
      clipBehavior: Clip.none,
      // ⚠️ `expand`가 없으면 Stack이 **느슨한 제약**을 주고, 그 안의 SingleChildScrollView가
      // **내용 높이만큼만 줄어든다** — 본문이 위로 뭉치고 하단 내비가 화면 중간에 뜬다.
      // (달빛가든은 Column+Expanded라 느슨해도 채워져서 이 문제가 안 보였다)
      fit: StackFit.expand,
      children: [
        Positioned(
          top: -statusBar,
          left: 0,
          right: 0,
          child: Image.asset(
            PostArt.background,
            fit: BoxFit.fitWidth,
            alignment: Alignment.topCenter,
          ),
        ),
        RefreshIndicator(
      color: AppColors.moonlight,
      backgroundColor: AppColors.surface,
      onRefresh: () => ref.read(myPostProvider.notifier).refresh(),
      child: postState.when(
        loading: () => const _CenteredScroll(
          child: CircularProgressIndicator(color: AppColors.moonlight),
        ),
        error: (error, _) => _CenteredScroll(
          child: Padding(
            padding: const EdgeInsets.all(AppDimens.pagePad),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off,
                  color: AppColors.textMuted,
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.homeLoadFailed,
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.homePullToRefresh,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
        data: (post) => _PostBody(post: post),
      ),
        ),
      ],
      ),
    );
  }
}

/// RefreshIndicator가 동작하려면 항상 스크롤 가능해야 한다.
class _CenteredScroll extends StatelessWidget {
  const _CenteredScroll({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: constraints.maxHeight,
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _PostBody extends ConsumerWidget {
  const _PostBody({required this.post});

  final MyPost post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 시안(3-1)의 세로 구성은 셋뿐이다 — 상단 바 / 패스·부스트 두 버튼 / 포스트 카드.
    // 이름·좋아요·공유 버튼은 **카드 안**에 얹힌다.
    //
    // ⚠️ **좌우는 반드시 시안 값(23)을 써야 한다.** `AppDimens.pagePad`(24 **논리**px)를
    // 쓰면 배율이 안 걸려 카드가 **하단 주메뉴보다 좁아진다** — 시안에서 둘은 같은 선에 있다.
    // (달빛가든은 처음부터 시안 값을 써서 이 어긋남이 없었다)
    final s = DesignCanvas.scaleOf(context);
    final topPad = DesignCanvas.titleTopInSafeArea(context);
    // 카드 아래 여백 — 달빛가든과 **같은 값**이어야 카드 크기가 같다.
    final bottomPad = DesignCanvas.cardBottomGap * s;

    // ⚠️ 카드 높이는 **실제로 위에 쌓인 것들의 높이**를 빼서 구한다.
    // 시안의 `cardTop`(475)을 그대로 빼면, 위 여백이 상태바만큼 줄어든 만큼(위 주석 참고)
    // 카드가 그만큼 짧아져 **아래에 빈 공간이 남는다.**
    //
    // 계산은 **달빛가든과 같은 함수**로 한다 — 값이 갈라지면 같은 카드인데 크기가 달라진다.
    final aboveCard = DesignCanvas.aboveCard(
      context,
      rowHeight: PostArt.btnAlbumPassSize.height,
      rowToCard: PostArt.buttonsToCard,
    );

    // 🚨 **이 화면은 스크롤하지 않는다**(기획 2026-09-19).
    // 시안이 한 화면에 딱 맞는 고정 구성이라 스크롤할 내용이 없는데,
    // `AlwaysScrollableScrollPhysics`가 남아 있어서 위아래로 끌면 **화면 전체가 늘어났다**
    // (안드로이드 12+의 stretch 오버스크롤). 내용이 화면을 정확히 채우므로 움직일 것도 없이
    // 늘어나기만 한다 — 스크롤이 **있는 것처럼 보이는데 아무 데도 못 가는** 상태였다.
    //
    // 📌 `SingleChildScrollView`를 통째로 걷어내지 않고 physics만 막는 이유는,
    // 화면이 아주 짧은 기기에서 높이가 모자랄 때 **오버플로 줄무늬 대신 잘리게** 하기 위해서다.
    // (당겨서 새로고침은 이 화면에서 사라진다 — 로딩·오류 화면에는 그대로 남아 있고,
    //  본문은 낡으면 스스로 다시 읽는다)
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          DesignCanvas.contentLeft * s,
          topPad,
          DesignCanvas.contentLeft * s,
          bottomPad,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 머리글(제목·안내 문구·Prime) + 아래 간격을 **한 칸**으로 — 높이는 가든과 같다.
            const _Header(),
            const _PassBoostRow(),
            SizedBox(height: PostArt.buttonsToCard * s),
            SizedBox(
              // 카드는 **남은 높이를 채운다.** 시안 높이(1797)를 그대로 쓰면
              // 화면이 짧은 기기에서 넘치고 긴 기기에서는 아래가 뜬다.
              // 작은 기기에서 찌그러지지 않게 최소 높이만 둔다.
              height: (constraints.maxHeight - aboveCard - bottomPad)
                  .clamp(320.0, 1600.0),
              child: _PostPhotoCard(post: post),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 상단 바 ──────────────────────────────────────────────
/// 타이틀 · Prime · 루나상점. **셋 다 그림이다**(Plan_4).
///
/// 달빛가든 머리글과 **같은 자리·같은 그림**을 쓴다(시안에서 두 화면의 상단이 동일하다) —
/// Prime·루나 버튼은 달빛가든 폴더로 전달됐고 양쪽이 그 자리를 함께 가리킨다.
///
/// 🆕 2026-11-15 시안: 루나 버튼이 빠져 **Prime 혼자 오른쪽**(277×92)이고, 제목 아래 **안내 문구**가 생겼다.
///
/// 🚨 **칸 높이는 가든과 똑같이 둔다** — 머리글 줄(102~185) + 버튼 줄까지 간격(185~356).
/// 이 높이가 `DesignCanvas.aboveCard()`(가든과 공용)에 들어가 카드 크기를 정하기 때문이다.
/// 그 안에서 제목·문구·Prime은 **시안 좌표 그대로** 얹는다(Prime은 칸보다 위로 8 넘친다).
/// Row로 두던 때는 제목이 본문 왼쪽 끝(23)에 붙어 시안(47)보다 24 왼쪽이었다.
class _Header extends StatelessWidget {
  const _Header();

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
          Positioned(
            left: x(PostArt.titleAt.dx),
            top: y(PostArt.titleAt.dy),
            child: ArtImage(
              PostArt.title,
              width: PostArt.titleSize.width,
              height: PostArt.titleSize.height,
            ),
          ),
          // 안내 문구 — 그림으로 오지 않아 폰트로 그린다(언어는 ARB가 바꾼다).
          Positioned(
            left: x(PostArt.subtitleAt.dx),
            top: y(PostArt.subtitleAt.dy),
            // 배경 카메라 그림에 닿지 않게 폭을 막고, 넘치면 글자만 줄인다(일본어).
            width: (PostArt.subtitleRight - PostArt.subtitleAt.dx) * s,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                L10n.of(context).homeSubtitle,
                maxLines: 1,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: PostArt.subtitleFontSize * s,
                  fontWeight: FontWeight.w500,
                  height: 1.0,
                ),
              ),
            ),
          ),
          Positioned(
            left: x(PostArt.btnPrimeAt.dx),
            top: y(PostArt.btnPrimeAt.dy),
            child: GestureDetector(
              onTap: () => Navigator.of(context).push(PrimeScreen.route()),
              child: ArtImage(
                PostArt.btnPrime,
                width: PostArt.btnPrimeSize.width,
                height: PostArt.btnPrimeSize.height,
              ),
            ),
          ),
          // 🗑 루나상점 버튼은 없어졌다(기획서 261111 — 루나 폐지, 사용자 2026-11-14).
        ],
      ),
    );
  }
}

// ── 포스트 사진 카드 ─────────────────────────────────────
class _PostPhotoCard extends ConsumerStatefulWidget {
  const _PostPhotoCard({required this.post});

  final MyPost post;

  @override
  ConsumerState<_PostPhotoCard> createState() => _PostPhotoCardState();
}

class _PostPhotoCardState extends ConsumerState<_PostPhotoCard> {
  int _index = 0;
  bool _busy = false;

  List<PostPhoto> get _photos => widget.post.photos;

  /// 사진 버튼. 올릴 수 있으면 선택 시트를 열고, 막혀 있으면 **왜 막혔는지** 알려준다.
  ///
  /// 서버가 쓰는 오류 코드를 그대로 재사용하므로 문구가 한 곳(ARB)에서 관리되고
  /// 일본어도 자동으로 따라온다.
  Future<void> _captureOrExplain() async {
    final reason = widget.post.addPhotoBlockedReason;
    if (reason == null) return _pick();

    _notice(
      errorMessage(
        L10n.of(context),
        // 서버가 막았을 때와 같은 문장을 만들려면 숫자도 같은 자리(field)에 넣어야 한다.
        ApiException(
          message: '',
          code: reason,
          field: '${widget.post.maxPhotos}',
        ),
      ),
    );
  }

  /// [촬영] — 촬영·앨범 중에 고르고 [사진 편집]에서 맞춘 뒤 [완료]하면 바로 등록된다
  /// (기획서 261207 3-1 "로그인 STEP 7 방식"). 새 사진은 **맨 뒤 칸**에 붙는다(1번 칸 = TOP은 그대로).
  Future<void> _pick() async {
    if (_busy) return;
    final bytes = await pickAndCropPostPhoto(
      context,
      sheetTitle: L10n.of(context).homeAlbumSheetAdd,
    );
    if (bytes == null || !mounted) return;

    setState(() => _busy = true);
    final error = await ref.read(myPostProvider.notifier).addPhoto(bytes);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) _notice(errorMessage(L10n.of(context), error));
  }

  Future<void> _delete() async {
    if (_busy || _photos.isEmpty) return;
    // Plan_4에서 확인 팝업이 생겼다 — 사진 삭제는 되돌릴 수 없다.
    // 제목 「사진 삭제」는 시안(`팝업창/사진 삭제 팝업`), 본문은 기획서 3-1 문구(공통 규칙 §5 문구 정본).
    // 지울 사진은 **묻기 전에** 정한다 — 팝업이 떠 있는 동안 앱에 복귀하면 목록이 새로 읽혀
    // (18시가 지났으면 비어서) 엉뚱한 사진을 지우거나 빈 목록에서 고르게 된다.
    final target = _photos[_index.clamp(0, _photos.length - 1)];
    final l10n = L10n.of(context);
    final ok = await ConfirmDialog.show(
      context,
      l10n.homeDeletePhotoConfirm,
      title: l10n.homeDeletePhotoTitle,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    final error = await ref
        .read(myPostProvider.notifier)
        .deletePhoto(target.id);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _index = 0;
    });
    if (error != null) _notice(errorMessage(L10n.of(context), error));
  }

  /// 보고 있는 사진을 대표 사진으로 세운다(달빛가든에 이 사진이 나간다).
  Future<void> _setMain() async {
    if (_busy || _photos.isEmpty) return;
    setState(() => _busy = true);
    final target = _photos[_index.clamp(0, _photos.length - 1)];
    final error = await ref
        .read(myPostProvider.notifier)
        .setMainPhoto(target.id);
    if (!mounted) return;
    setState(() => _busy = false);
    _notice(
      error != null
          ? errorMessage(L10n.of(context), error)
          : L10n.of(context).homeMainPhotoSet,
    );
  }

  void _notice(String message) {
    ConfirmDialog.notice(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = _photos.isNotEmpty;
    // 🆕 **등록한 사진 뒤에 빈 칸 하나**(수정사항 20261212 — "포스트 화면에서도 비어 있는 칸을 불러와 넣을 수 있게").
    // 넘겨 가다 빈 칸에 닿으면 그 칸을 눌러 바로 사진을 넣는다. 새 사진은 맨 뒤에 붙으므로
    // 빈 칸은 하나만 보인다 — 여러 개를 보이면 고른 칸과 들어가는 칸이 달라진다.
    // 한도(9)가 다 차면 빈 칸은 없다.
    final slotCount = _photos.length < widget.post.maxPhotos
        ? _photos.length + 1
        : _photos.length;
    final index = slotCount == 0 ? 0 : _index.clamp(0, slotCount - 1);
    // 지금 보고 있는 칸이 사진인가(아니면 빈 칸).
    final onPhoto = index < _photos.length;

    // 시안(3-1)은 **모든 것이 사진 위에 얹힌 한 장**이다 — 이름·지역·PICK은 좌상단,
    // [메인]·장수·삭제는 우상단, 좋아요·댓글은 좌하단, [포스트 공유하기]는 우하단.
    // 카드 바깥에 줄을 따로 두면 시안과 다른 화면이 된다.
    // 앨범 패스·프라임을 가지고 있으면 **내 포스트에도** 꾸미기 외곽선이 붙는다
    // (기획 화면 26·29). 산 사람이 자기 화면에서 먼저 확인할 수 있어야 한다.
    final wallet = ref.watch(walletProvider).valueOrNull;
    final decorated =
        wallet != null && (wallet.prime || wallet.has(StoreKind.albumPass));

    // 카드 안 요소는 **화면 폭 배율**로 그린다(카드 폭이 곧 화면 폭에 비례하므로).
    final cardScale = DesignCanvas.scaleOf(context);

    return LayoutBuilder(
      builder: (context, cardBox) => Stack(
      fit: StackFit.expand,
      // 앨범패스 외곽선은 여백만큼 **상자 밖으로** 그린다 — 자르면 다시 안으로 들어간다.
      clipBehavior: Clip.none,
      children: [
        // 사진은 **선 안쪽으로 밀어 넣어** 어떤 경우에도 밖으로 못 나가게 한다.
        Padding(
          padding: EdgeInsets.all(CardFrame.photoInset(context, decorated)),
          child: ClipRRect(
      // 외곽선 그림의 **실측 곡률**에서 밀어 넣은 만큼 뺀 값(달빛가든 카드와 같다).
      borderRadius: CardFrame.clipRadius(
        context,
        Size(cardBox.maxWidth, cardBox.maxHeight),
        decorated,
      ),
      child: SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (onPhoto)
              // 좌/우 탭으로 등록된 사진을 순차 검색(기획서 3-1). 마지막 사진 다음은 빈 칸.
              // ⚠️ **내 포스트는 달빛가든과 다르다** — 가든 카드는 좌우 스와이프가 "사람"이라
              // 사진 넘기기를 창으로 뺐지만, 여기는 겹치는 제스처가 없어 탭으로 넘긴다.
              GestureDetector(
                // Image는 자기 자신을 히트테스트하지 않아 기본값(deferToChild)으로는
                // 탭이 안 들어온다 — 좌우로 넘겨 보는 기능이 조용히 죽는다(함정 #38).
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) {
                  final width = context.size?.width ?? 1;
                  final next = details.localPosition.dx > width / 2
                      ? index + 1
                      : index - 1;
                  setState(() => _index = next.clamp(0, slotCount - 1));
                },
                child: AuthedImage(url: _photos[index].url),
              )
            else
              // 빈 칸 — 누르면 [사진 선택] → [사진 편집] → 이 칸에 등록. 사진이 있으면
              // 왼쪽 끝(30%)은 앞 사진으로 돌아간다(오른쪽은 더 갈 칸이 없다).
              // 문구는 첫 칸(빈 포스트)과 둘째 칸부터가 다르다(수정사항 20261224).
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) {
                  final width = context.size?.width ?? 1;
                  if (index > 0 && details.localPosition.dx < width * 0.3) {
                    setState(() => _index = index - 1);
                    return;
                  }
                  _captureOrExplain();
                },
                child: hasPhoto ? const _EmptySlot() : const _EmptyPhoto(),
              ),

            // 가독성 스크림 — 위아래 글자가 사진에 묻히지 않게.
            // ⚠️ IgnorePointer가 없으면 아래 사진의 탭을 전부 먹는다(함정 #38).
            // 빈 상태 배경도 사진이라 아래 글자가 묻힌다 — **항상** 스크림을 깐다.
            const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xB3000000),
                        Color(0x00000000),
                        Color(0x00000000),
                        Color(0xCC000000),
                      ],
                      stops: [0.0, 0.25, 0.55, 1.0],
                    ),
                  ),
                ),
              ),

            if (_busy)
              Container(
                color: Colors.black45,
                alignment: Alignment.center,
                child: const CircularProgressIndicator(
                  color: AppColors.moonlight,
                ),
              ),

          ],
        ),
      ),
        ),
        ),
        // ── 카드 위에 얹히는 것들 ──────────────────────────────
        // 🚨 **사진을 자르는 안쪽 상자가 아니라 카드 상자에 얹는다.**
        // 안쪽 상자는 사진이 선 밖으로 못 나가게 `photoInset`만큼 줄여 둔 것이라,
        // 거기에 얹으면 시안 좌표가 그만큼 밀리고 **앨범패스 여부에 따라 밀리는 양도 달라진다.**
        // 좌상단 — `[TOP]`.
        //
        // ⚠️ **이름·나이·지역이 빠졌다.** 좌표 시안과 완성 화면 둘 다 이 자리에
        // [TOP]과 PICK만 둔다. 내 포스트 화면에서 내 이름을 다시 보여줄 이유가 없다 —
        // 이름이 필요한 건 남을 보는 달빛가든 카드 쪽이다.
        //
        // 🚨 **PICK은 [TOP] 바로 옆이 아니다.** 시안에서 [TOP]이 308에서 끝나는데
        // PICK은 414에서 시작한다(사이 106). Row로 붙여 두면 시안과 달라진다.
        if (onPhoto)
          Positioned(
            left: PostArt.topChipAt.dx * cardScale,
            top: PostArt.topChipAt.dy * cardScale,
            child: _MainPhotoChip(
              isMain: _photos[index].id == widget.post.mainPhotoId,
              // 잠긴 사진은 TOP으로 세울 수 없다 — 죽이지 않고 누르면 이유를 말한다.
              onTap: _photos[index].locked
                  ? () => _notice(
                      errorMessage(
                        L10n.of(context),
                        const ApiException(
                          message: '',
                          code: 'POST_PHOTO_LOCKED',
                        ),
                      ),
                    )
                  : _setMain,
            ),
          ),
        // 사진 잠금 마크 — 유료 → 무료로 돌아와 한도를 넘은 사진(기획서 261011 3-1).
        // 사진은 그대로 보여 준다(내 사진이다). 남에게 안 나간다는 표시만 붙인다.
        if (onPhoto && _photos[index].locked)
          Positioned(
            left: PostArt.lockAt.dx * cardScale,
            top: PostArt.lockAt.dy * cardScale,
            child: Semantics(
              label: L10n.of(context).errorPostPhotoLocked,
              child: ArtImage(
                PostArt.iconLock,
                width: PostArt.iconLockSize.width,
                height: PostArt.iconLockSize.height,
              ),
            ),
          ),
        // 부스트를 켠 동안만 PICK이 붙는다(기획 3-1).
        if (onPhoto)
          Positioned(
            left: PostArt.pickAt.dx * cardScale,
            top: PostArt.pickAt.dy * cardScale,
            child: const _PickBadge(),
          ),

        // 우상단 — 삭제(시안 `903, 631`). **모서리에 붙지 않는다.**
        if (onPhoto)
          Positioned(
            right: PostArt.deleteRight * cardScale,
            top: PostArt.deleteTop * cardScale,
            child: GestureDetector(
              onTap: _delete,
              child: ArtImage(
                PostArt.btnDelete,
                width: PostArt.btnDeleteSize.width,
                height: PostArt.btnDeleteSize.height,
              ),
            ),
          ),

        // 몇 장째인지 — 2026-11-15 시안에서 **휴지통 바로 위, 크게**(903, 527)로 자리가 생겼다.
        // 사람마다·순간마다 달라지는 **상태**라 폰트가 맡는다(14 §3).
        if (hasPhoto)
          Positioned(
            left: PostArt.countAt.dx * cardScale,
            top: PostArt.countAt.dy * cardScale,
            child: Text(
              // 무료로 돌아와 한도(2)보다 많이 남아 있으면 `3/2`가 되므로 큰 쪽을 분모로.
              '${index + 1}/${_photos.length > widget.post.maxPhotos ? _photos.length : widget.post.maxPhotos}',
              style: TextStyle(
                color: Colors.white,
                fontSize: PostArt.countFontSize * cardScale,
                fontWeight: FontWeight.w800,
                height: 1.0,
              ),
            ),
          ),

        // 촬영 버튼 — 시안에서 **한 줄 위, 가로 가운데**다(1838, 카드 바닥에서 270 위).
        // 좋아요·공유와 같은 줄에 두면 시안과 달라지고 서로 밀어낸다.
        //
        // 그림으로 오지 않아 코드로 그린다(무지개 링 + 흰 카메라).
        // 장수를 넘기면 흐려지지만 **눌리기는 한다** — 아무 반응이 없으면 고장으로 보인다.
        Positioned(
          left: 0,
          right: 0,
          bottom: PostArt.cameraBottom * cardScale,
          child: Center(
            child: _CameraButton(
              enabled: widget.post.canAddPhoto,
              onTap: _captureOrExplain,
            ),
          ),
        ),

        // 맨 아랫줄 — 좋아요(좌) · 댓글(가운데 왼쪽) · 공유하기(우).
        //
        // 🚨 **셋의 자리가 시안에 각각 박혀 있다.** 하트 64 · 말풍선 324 · 공유 577이고
        // 아랫변은 셋 다 2202~2204다. 예전엔 하트·말풍선을 한 Row로 붙여 두었는데,
        // 시안은 **둘 사이를 260이나 벌려** 놓았다 — 그 틈이 좋아요 수가 놓이는 자리다.
        Positioned(
          left: PostArt.heartLeft * cardScale,
          bottom: PostArt.bottomIconsBottom * cardScale,
          child: _LikeCount(post: widget.post),
        ),
        Positioned(
          left: PostArt.commentLeft * cardScale,
          bottom: PostArt.bottomIconsBottom * cardScale,
          child: _CommentCount(post: widget.post),
        ),
        Positioned(
          right: PostArt.shareRight * cardScale,
          bottom: PostArt.shareBottom * cardScale,
          child: _AlbumManageButton(post: widget.post),
        ),

        // 카드 외곽선은 클립 **바깥**에 얹어야 모서리가 안 깎인다.
        // 달빛가든 카드와 **같은 위젯**을 쓴다(여백 보정도 거기 들어 있다).
        CardFrame(decorated: decorated),
      ],
      ),
    );
  }
}

/// 부스트를 켠 동안만 붙는 PICK 배지(기획 3-1). Plan_4에서 그림으로 왔다.
///
/// 달빛가든 카드의 PICK과 **같은 그림**이라 `common/`에 둔다 — 내 화면과 남의 화면에서
/// 다르게 보이면 "내가 산 게 저렇게 나가는구나"를 확인할 수 없다.
class _PickBadge extends ConsumerWidget {
  const _PickBadge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletProvider).valueOrNull;
    if (wallet == null || !wallet.isBoostOn(StoreKind.postBoost)) {
      return const SizedBox.shrink();
    }
    return ArtImage(
      PostArt.badgePick,
      width: PostArt.badgePickSize.width,
      height: PostArt.badgePickSize.height,
    );
  }
}

/// 카드 좌하단 — 달빛가든에서 받은 좋아요 수(기획 3-1, "사진 종류와 상관없음").
class _LikeCount extends StatelessWidget {
  const _LikeCount({required this.post});

  final MyPost post;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // ✅ 하트가 **그림으로 왔다**(달빛가든과 같은 그림 — 두 화면에서 달라 보이면 안 된다).
        ArtImage(
          GardenArt.iconHeart,
          width: GardenArt.iconHeartSize.width,
          height: GardenArt.iconHeartSize.height,
        ),
        const SizedBox(width: 8),
        Text('${post.likes}', style: _countStyle),
      ],
    );
  }
}

/// 카드 좌하단 — 댓글 수. 누르면 [포스트 댓글]이 열린다(기획 3-1).
class _CommentCount extends ConsumerWidget {
  const _CommentCount({required this.post});

  final MyPost post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(sessionProvider).profile;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // 내 포스트라 댓글의 대상도 나다.
      onTap: profile == null
          ? null
          : () async {
              await showCommentsSheet(
                context,
                kind: CommentTargetKind.post,
                targetId: profile.id,
                ownerId: profile.id,
                title: L10n.of(context).commentsTitle(profile.nickname ?? ''),
              );
              // 창에서 답글을 달았을 수 있다 — 닫히면 숫자를 다시 읽는다.
              // (예전엔 "낡았으면 다시 읽기"만 믿어서 댓글이 늘어도 숫자가 그대로였다)
              ref.read(myPostProvider.notifier).refresh();
            },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ArtImage(
            GardenArt.iconComment,
            width: GardenArt.iconCommentSize.width,
            height: GardenArt.iconCommentSize.height,
          ),
          const SizedBox(width: 8),
          Text('${post.comments}', style: _countStyle),
        ],
      ),
    );
  }
}

const _countStyle = TextStyle(
  color: Colors.white,
  fontSize: 15,
  fontWeight: FontWeight.w700,
);

/// 대표 사진 표시 겸 지정 버튼(Plan_3 §3-1 `[메인]`).
///
/// 메인이면 **채워진 배지**로 상태만 보여주고 누를 수 없다 — 이미 메인인 걸 다시 눌러 봐야
/// 아무 일도 안 일어나는데, 눌리면 고장으로 읽힌다.
/// 달빛가든에 나갈 대표 사진을 지정하는 버튼. **Plan_4에서 `[메인]` → `[TOP]`** 으로 바뀌었고
/// 그림도 함께 왔다(선택/비선택 두 벌).
///
/// 이미 TOP이면 누를 게 없으므로 탭을 걸지 않는다 — 눌러도 같은 상태가 되는 버튼은
/// "반응이 없다"로 보인다.
class _MainPhotoChip extends StatelessWidget {
  const _MainPhotoChip({required this.isMain, required this.onTap});

  final bool isMain;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final chip = Semantics(
      label: L10n.of(context).homeSetMainPhoto,
      button: !isMain,
      selected: isMain,
      child: ArtImage(
        isMain ? PostArt.btnTopOn : PostArt.btnTopOff,
        width: PostArt.btnTopSize.width,
        height: PostArt.btnTopSize.height,
      ),
    );

    return isMain ? chip : GestureDetector(onTap: onTap, child: chip);
  }
}

/// 상단 두 버튼 — `[포스트 앨범 패스 | 상태]` `[⚡ 부스트 | 상태]` (기획 3-1).
///
/// 둘 다 **상태에 따라 오른쪽 라벨만 바뀐다**:
/// - 앨범 패스: 미구매 `구매` / 사용 중 `4일`
/// - 부스트: 미구매 `구매` / 보유했지만 미사용 `가능` / 사용 중 `45분`
///
/// 라벨을 상태로 쓰지 않고 **지갑 상태에서 매번 계산**한다 — 문구는 언어를 타므로
/// 상태 판정의 기준이 될 수 없다(함정 #25).
class _PassBoostRow extends ConsumerStatefulWidget {
  const _PassBoostRow();

  @override
  ConsumerState<_PassBoostRow> createState() => _PassBoostRowState();
}

class _PassBoostRowState extends ConsumerState<_PassBoostRow> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    // 부스트 남은 시간이 흘러가는 걸 보여준다. 켜진 부스트가 없으면 굳이 다시 그리지 않는다.
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted) return;
      final wallet = ref.read(walletProvider).valueOrNull;
      if (wallet != null && wallet.activeBoosts.isNotEmpty) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final wallet = ref.watch(walletProvider).valueOrNull ?? Wallet.empty;

    final passDays = wallet.remainingDays(StoreKind.albumPass);
    final boost = wallet.activeBoost(StoreKind.postBoost);
    final boostStock = wallet.stockOf(StoreKind.postBoost);

    // ⚠️ **양 끝을 본문 폭에 정확히 맞춘다.**
    // 예전엔 두 버튼 + 간격의 합을 본문 폭으로 나눠 배율을 되계산했는데,
    // 개별 그림이 소수점에서 반올림되며 **끝 라인이 1~2px 어긋났다**(카드·주메뉴와 비교하면 보인다).
    // 버튼은 시안 크기 그대로 그리고 **사이를 Spacer가 벌리게** 하면 좌우 끝이 정확히 맞는다.
    final s = DesignCanvas.scaleOf(context);

    return Row(
      children: [
        _ArtStatusButton(
          art: PostArt.btnAlbumPass,
          size: PostArt.btnAlbumPassSize,
          statusLeft: PostArt.btnAlbumPassStatusLeft,
          statusRight: PostArt.btnAlbumPassStatusRight,
          scale: s,
          // 사용 중이면 남은 일수, 아니면 "구매".
          status: passDays == null
              ? l10n.homeBuy
              : l10n.homePassRemainingDays(passDays),
          onTap: () => Navigator.of(
            context,
          ).push(BoostScreen.route(StoreKind.albumPass)),
        ),
        const Spacer(),
        _ArtStatusButton(
          art: PostArt.btnBoost,
          size: PostArt.btnBoostSize,
          statusLeft: PostArt.btnBoostStatusLeft,
          statusRight: PostArt.btnBoostStatusRight,
          scale: s,
          // 사용 중이면 남은 분, 보유만 했으면 "가능", 없으면 "구매".
          status: boost != null
              ? l10n.homeBoostRemaining(boost.remaining.inMinutes + 1)
              : boostStock > 0
              ? l10n.homeBoostReady
              : l10n.homeBuy,
          onTap: () => Navigator.of(
            context,
          ).push(BoostScreen.route(StoreKind.postBoost)),
        ),
      ],
    );
  }
}

/// 그림 버튼 + **막대 오른쪽에 얹는 상태값**.
///
/// 그림에는 `포스트 앨범 |` 까지만 있고 그 뒤는 비어 있다.
/// 남은 일수·남은 분은 사람마다 다르므로 폰트로 그린다(이 앱 UI 언어의 첫 번째 종류).
class _ArtStatusButton extends StatelessWidget {
  const _ArtStatusButton({
    required this.art,
    required this.size,
    required this.statusLeft,
    required this.statusRight,
    required this.scale,
    required this.status,
    required this.onTap,
  });

  final String art;
  final Size size;

  /// 그림에서 상태값이 들어갈 칸의 왼쪽(막대 끝)·오른쪽(테두리 안쪽에서 그림 끝까지) — 시안 원본 픽셀.
  final double statusLeft;
  final double statusRight;
  final double scale;
  final String status;
  final VoidCallback onTap;

  /// 상태값 글자 크기(시안 원본 픽셀). 그림 속 한글 높이 ~37px에 맞춘 값.
  static const double statusFontSize = 40;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size.width * scale,
        height: size.height * scale,
        child: Stack(
          children: [
            ArtImage(art, width: size.width, height: size.height, scale: scale),
            // 🚨 상태값은 **그림 글자(`포스트 앨범 |`)와 한 줄로 읽혀야 한다**(기획 2026-10-04).
            // - 크기: 그림의 한글 높이(시안 ~37px)에 맞춘다. 그림처럼 **화면 폭 배율**을 탄다
            // - 자리: **막대(`|`) 끝 ~ 테두리 안쪽의 가운데**. 왼쪽 정렬은 막대에 쏠려 보였다
            // - 색: 그림 글자와 같은 흰색. 상태는 색이 아니라 **문구**가 말한다
            // 같은 모양의 폰트가 앱에 없어 굵기만 맞췄다.
            Positioned(
              left: statusLeft * scale,
              right: statusRight * scale,
              top: 0,
              // 그대로 가운데에 두면 폰트의 위아래 여백 차이로 **그림 글자보다 3px 처진다**(실측).
              bottom: 6 * scale,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    status,
                    maxLines: 1,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: statusFontSize * scale,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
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

/// 사진을 아직 안 올렸을 때 카드를 채우는 그림(Plan_4 `배경_등록 사진 없을때`).
///
/// **안내 문구가 그림 안에 있다** — 그래서 여기에 글자를 따로 그리지 않는다.
/// 겹쳐 그리면 같은 말이 두 번 나온다(실제로 한 번 그렇게 나왔다).
///
/// 📌 **이 앱에서 언어별 그림을 쓰는 첫 사례다.** 한국어판·일본어판을 같은 규격으로 받아
/// 기기 언어에 따라 고른다([DesignCanvas.localizedAsset]).
class _EmptyPhoto extends StatelessWidget {
  const _EmptyPhoto();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      DesignCanvas.localizedAsset(context, PostArt.emptyBackground),
      fit: BoxFit.cover,
      alignment: Alignment.center,
      filterQuality: FilterQuality.medium,
    );
  }
}

/// 사진이 있을 때 그 뒤에 붙는 빈 칸(둘째 칸부터) — 「사진을 추가해주세요」.
///
/// 수정사항 20261224의 **임시 문구**다. 정식 문구가 오면 ARB `homeEmptySlotHint`만 바꾼다.
class _EmptySlot extends StatelessWidget {
  const _EmptySlot();

  @override
  Widget build(BuildContext context) {
    // 그림과 글자를 **한 판(원본 규격)**으로 묶어 늘린다 — 카드 비율이 달라 위아래가 잘려도 글자가 카메라를 따라간다.
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox.fromSize(
        size: PostArt.emptySize,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              PostArt.emptyBlankBackground,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
            ),
            Positioned.fromRect(
              rect: PostArt.emptySlotTextRect,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  L10n.of(context).homeEmptySlotHint,
                  maxLines: 1,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: PostArt.emptySlotFontSize,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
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

/// 촬영 버튼 — 시안 `441, 1838` 자리의 무지개 링 + 흰 카메라.
///
/// **그림으로 오지 않은 몇 안 되는 요소다.** 원형 그러데이션 테두리는 코드로 정확히
/// 그려지고 크기를 바꿔도 안 뭉개져서, 그림보다 코드가 낫다(함정 #31과 같은 판단).
class _CameraButton extends StatelessWidget {
  const _CameraButton({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        // 막혀도 **누를 수는 있게** 둔다 — 흐리게만 해서 "지금은 안 된다"를 보인다.
        opacity: enabled ? 1 : 0.45,
        child: ArtImage(
          PostArt.btnCamera,
          width: PostArt.btnCameraSize.width,
          height: PostArt.btnCameraSize.height,
        ),
      ),
    );
  }
}

/// [포스트 앨범 관리] — 옛 [포스트 공유하기] 자리(기획서 261207 3-1 · 참고화면 12-01).
///
/// 공유 단계는 없어졌다 — 사진이 등록되면 곧 공개다(서버가 찍는다).
/// 🎨 **그림이 아직 안 왔다**(전달본의 `button_postmake`는 옛 「포스트 공유하기」 그대로) —
/// 같은 자리·크기(418×103)에 노란 알약 + 글자로 그려 둔다. 그림이 오면 [ArtImage]로 갈아 끼운다(09 포스트 줄).
class _AlbumManageButton extends ConsumerWidget {
  const _AlbumManageButton({required this.post});

  final MyPost post;

  /// 참고화면 실측 — 알약 노랑 · 글자 남색.
  static const _fill = Color(0xFFF8C22E);
  static const _ink = Color(0xFF2B2440);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = DesignCanvas.scaleOf(context);
    final size = PostArt.btnShareSize;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        await Navigator.of(context).push(PostAlbumScreen.route(post));
        // 등록했으면 provider가 이미 다시 읽었다. 버리고 나왔어도 낡았을 수 있어 한 번 더.
        ref.read(myPostProvider.notifier).refresh();
      },
      child: Semantics(
        button: true,
        child: Container(
          width: size.width * s,
          height: size.height * s,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: 28 * s),
          decoration: BoxDecoration(
            color: _fill,
            borderRadius: BorderRadius.circular(size.height * s / 2),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              L10n.of(context).homeAlbumManage,
              maxLines: 1,
              style: TextStyle(
                color: _ink,
                fontSize: 50 * s,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
