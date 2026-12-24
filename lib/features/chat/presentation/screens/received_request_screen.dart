import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/error/error_messages.dart';
import '../../../../core/providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/authed_image.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../../auth/presentation/providers/session_provider.dart';
import '../../../garden/presentation/widgets/photo_lock.dart';
import '../../../postinfo/data/models/post_info.dart';
import '../../../postinfo/presentation/providers/post_info_provider.dart';
import '../../../postinfo/presentation/screens/profile_view_screen.dart';
import '../../../profile/data/models/profile_catalog.dart';
import '../../data/models/chat_models.dart';
import '../providers/chat_provider.dart';
import '../widgets/request_popup.dart';
import '../widgets/talk_art.dart';
import 'chat_screen.dart';

/// 받은 신청 상세 — 기획서 261215 6-2의 **[포스트 정보]**(시안 `대화방_받은신청 상세정보`, 2026-12-17).
///
/// 흰 전체 화면: `<` · 로고 · `[프로필]` / **포스트 사진**(좌우로 넘긴다, `1/9` · 이름·나이 · 나라·지역) /
/// `[원문]` · **신청 한마디** / `[✕ 거절하기]` · `[💬 대화하기]`.
///
/// - 🚨 **번역은 무조건 공짜**(기획사항 2026-09-19). 서버 scope `REQUEST`로 부른다 — 쿼터를 세지 않는다.
/// - 기본은 **번역문**(기획서 — "번역은 자동 번역 지원"). `[원문]`을 누르면 **원문으로 바뀐다.**
///   `[원문]`은 **상대와 내 나라가 다를 때만** 눌린다 — 같으면 흐리게 자리만 지킨다.
/// - 한마디는 **비어 있을 수 있다**(기획서 261215 4-3 "(선택)") — 그때는 `[원문]`도 없다(바꿔 볼 글이 없다).
/// - 사진은 상대의 **오늘 포스트 사진**이다 — 탭(오른쪽 반 다음 · 왼쪽 반 이전)·밀기로 넘기고,
///   오늘 내 포스트가 없으면 2번째 장부터 [사진 등록 안내]가 뜬다(달빛가든 카드와 같은 규칙).
/// - `[프로필]` → 상대의 [프로필 보기].
/// - 글이 길거나 화면이 낮으면 **사진이 그만큼 줄어든다.** 🚨 **스크롤은 없다**(기획 결정).
/// - 🚨 화살표는 **뒤로가기 하나뿐**이다(기획사항 — "뒤로가기말고는 대화방에는 화살표가 없음").
///
/// 여는 것만으로 서버가 이 신청을 '확인함'으로 바꾼다(V26) — 목록의 `N`이 꺼진다.
class ReceivedRequestScreen extends ConsumerStatefulWidget {
  const ReceivedRequestScreen({super.key, required this.request});

  final ChatRequest request;

  static Route<void> route(ChatRequest request) => MaterialPageRoute(
    builder: (_) => ReceivedRequestScreen(request: request),
    fullscreenDialog: true,
  );

  @override
  ConsumerState<ReceivedRequestScreen> createState() =>
      _ReceivedRequestScreenState();
}

class _ReceivedRequestScreenState extends ConsumerState<ReceivedRequestScreen> {
  final _pages = PageController();
  int _page = 0;

  String? _translated;
  bool _showOriginal = false;
  bool _busy = false;

  /// 수락해서 채팅창으로 넘어가는 중 — 채팅창도 흰 바탕이라 상태바 글자를 되돌리지 않는다.
  bool _toChat = false;

  @override
  void initState() {
    super.initState();
    // 내 언어(Localizations)는 initState에서 못 읽는다 — 첫 프레임 뒤에 부른다.
    WidgetsBinding.instance.addPostFrameCallback((_) => _translate());
  }

  @override
  void dispose() {
    _pages.dispose();
    // 목록(어두운 바탕)으로 돌아가면 상태바 글자를 밝게 — 셸에는 그 자리를 정하는 위젯이 없다
    // (`ProfilePreviewView.dispose`와 같은 이유).
    if (!_toChat) {
      SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
    }
    super.dispose();
  }

  /// 신청 한마디를 내 언어로 옮긴다. 실패해도 원문으로 보여 주면 되므로 조용히 넘긴다.
  Future<void> _translate() async {
    final text = widget.request.message;
    if (text.isEmpty || !mounted) return;
    final target = Localizations.localeOf(context).languageCode;
    try {
      final result = await ref
          .read(gardenApiProvider)
          .translateRequestMessage(text, target);
      if (mounted) setState(() => _translated = result);
    } catch (_) {
      // 번역이 안 되면 원문만 보인다 — 신청을 못 읽게 막을 이유는 없다.
    }
  }

  Future<void> _decide({required bool accept}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = L10n.of(context);
    final actions = ref.read(chatActionsProvider);
    final requestId = widget.request.id;

    if (!accept) {
      final error = await actions.reject(requestId);
      if (!mounted) return;
      setState(() => _busy = false);
      if (error != null) return _toast(errorMessage(l10n, error));
      Navigator.of(context).pop();
      return;
    }

    final (roomId, error) = await actions.acceptOpening(requestId);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null || roomId == null) {
      if (error != null) _toast(errorMessage(l10n, error));
      return;
    }
    // 기획서 260919 6-2: "[대화하기] 버튼 클릭 시 상대방과의 **신규 채팅창** 호출."
    final r = widget.request;
    _toChat = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          room: ChatRoomSummary(
            roomId: roomId,
            type: 'MATCH',
            partnerId: r.fromUserId,
            partnerNickname: r.partnerNickname,
            partnerAge: r.partnerAge,
            partnerCountry: r.partnerCountry,
            partnerPhotoUrl: r.partnerPhotoUrl,
            partnerOnline: r.partnerOnline,
            unreadCount: 0,
          ),
        ),
      ),
    );
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// [프로필 보기]를 연다.
  ///
  /// ⚠️ 그 창은 닫히며 상태바 글자를 **밝게** 되돌린다(어두운 화면에서 여는 일이 많아서) —
  /// 여기는 흰 바탕이라 시계가 안 보이게 된다. 창이 다 사라진 뒤에 다시 어둡게 한다.
  Future<void> _openProfile() async {
    final route = MaterialPageRoute<void>(
      builder: (_) =>
          ProfileViewScreen(targetUserId: widget.request.fromUserId),
      fullscreenDialog: true,
    );
    Navigator.of(context).push(route);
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
    final s = DesignCanvas.scaleOf(context);
    final info = ref.watch(postInfoProvider(widget.request.fromUserId));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: info.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.moonlight),
          ),
          // [포스트 정보]를 못 읽어도(차단 409 등) 신청 자체는 보여 줄 수 있다 —
          // 목록에서 받은 값으로 그린다. 사진만 비고 결정은 그대로 할 수 있다.
          error: (error, stack) => _body(context, s, null),
          data: (data) => _body(context, s, data),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, double s, PostInfo? info) {
    final r = widget.request;
    // `[원문]`은 **상대와 내 나라가 다를 때만 눌린다.** 같은 나라면 흐리게 보이고 반응이 없다
    // (2026-10-04 사용자 결정 — 기획서 6-2는 "미노출"). 번역문이 원문과 같아도 눌린다 —
    // 번역 공급자가 붙기 전(개발 중)엔 눌러도 글이 그대로지만, 붙으면 그대로 원문 ↔ 번역문이 된다.
    // 어느 한쪽 나라를 모르면 옛 규칙(번역문이 원문과 다를 때만 보이고 눌림)으로 돌아간다.
    final myCountry = ref.watch(sessionProvider).profile?.country;
    final partnerCountry = info?.country ?? r.partnerCountry;
    final translated = _translated;
    final hasMessage = r.message.trim().isNotEmpty;
    final knowsBoth = myCountry != null && partnerCountry != null;
    final canViewOriginal = knowsBoth
        ? myCountry != partnerCountry
        : translated != null && translated.trim() != r.message.trim();
    final showViewOriginal = hasMessage && (knowsBoth || canViewOriginal);

    // 🚨 **이 화면은 스크롤하지 않는다**(기획 결정 2026-09-19 — 끌면 "울렁울렁" 움직였다).
    //
    // 시안은 2640 높이다. 낮은 폰은 모자란 만큼을 ① 맨 아래 여백 ② 한마디 아래 빈 자리 순으로 줄이고,
    // 그래도 모자라거나 글이 길면 **사진이 줄어든다**(`Expanded`). 높은 폰은 사진이 늘어난다.
    final media = MediaQuery.of(context);
    // 시안은 상태바를 ≈90 안에 둔다 — 그보다 높은 기기만 그만큼 내린다(프로필 미리보기와 같은 규칙).
    final drop = math.max(0.0, media.padding.top - 90 * s);
    var lack = math.max(0.0, 2640 * s + drop - media.size.height);
    final fullBelow = RequestDetailArt.below * s;
    final below = math.max(media.padding.bottom + 24 * s, fullBelow - lack);
    lack = math.max(0.0, lack - math.max(0.0, fullBelow - below));
    final textArea = math.max(0.0, RequestDetailArt.textArea * s - lack);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(drop: drop, onProfile: _openProfile),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: RequestDetailArt.photoMargin * s,
            ),
            child: _PhotoCard(
              info: info,
              request: r,
              controller: _pages,
              page: _page,
              onPageChanged: (i) => setState(() => _page = i),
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
                      onTap: canViewOriginal
                          ? () => setState(() => _showOriginal = !_showOriginal)
                          : null,
                      child: ArtImage(
                        RequestDetailArt.viewOriginal,
                        width: RequestDetailArt.viewOriginalSize.width,
                        height: RequestDetailArt.viewOriginalSize.height,
                        // 회색 그림이 오면 흐리게 한 것을 그 그림으로 바꾼다.
                        opacity: canViewOriginal
                            ? 1
                            : TalkArt.viewOriginalDisabledOpacity,
                      ),
                    ),
                  ),
                ),
        ),
        SizedBox(height: RequestDetailArt.originalToText * s),
        _Message(
          text: _showOriginal || translated == null ? r.message : translated,
          minHeight: textArea,
        ),
        _DecideRow(
          onRefuse: _busy ? null : () => _decide(accept: false),
          onAccept: _busy ? null : () => _decide(accept: true),
        ),
        SizedBox(height: below),
      ],
    );
  }
}

/// 머리 줄 — `<` · 로고 · `[프로필]`. 아래 끝이 사진 윗변(305)이다.
class _Header extends StatelessWidget {
  const _Header({required this.drop, required this.onProfile});

  /// 상태바가 시안보다 높은 기기에서 내리는 거리.
  final double drop;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    // `<`가 가늘어 손가락이 빗나가기 쉽다 — 누르는 자리만 넓히고 그림은 시안 자리에 둔다.
    const pad = 30.0;
    final logoAt = RequestDetailArt.logoAt(
      Localizations.localeOf(context).languageCode == 'ja',
    );

    return SizedBox(
      height: RequestDetailArt.photoTop * s + drop,
      child: Stack(
        children: [
          Positioned(
            left: logoAt.dx * s,
            top: logoAt.dy * s + drop,
            child: ArtImage(
              RequestDetailArt.logo,
              width: RequestDetailArt.logoSize.width,
              height: RequestDetailArt.logoSize.height,
            ),
          ),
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

/// 사진 칸 — 넘기는 사진 위에 이름·나이 · 나라·지역(왼쪽 위) · `1/9`(오른쪽 위).
class _PhotoCard extends StatelessWidget {
  const _PhotoCard({
    required this.info,
    required this.request,
    required this.controller,
    required this.page,
    required this.onPageChanged,
  });

  final PostInfo? info;
  final ChatRequest request;
  final PageController controller;
  final int page;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final s = DesignCanvas.scaleOf(context);

    // 오늘 포스트가 없으면 서버가 **프로필 사진 한 장**을 준다(PostInfo.photoUrls).
    // [포스트 정보]를 못 읽었으면 목록이 가진 프로필 사진으로 버틴다.
    final fallback = request.partnerPhotoUrl;
    final photos =
        info?.photoUrls ?? (fallback == null ? const <String>[] : [fallback]);
    final total = info?.totalPhotos ?? photos.length;
    final showPage = (info?.hasTodayPost ?? false) && total > 0;
    // 넘길 수 있는 장수 — **잠긴 장도 센다**(달빛가든 카드와 같은 규칙, 기획 4-1).
    // 서버는 열람 제한이 걸리면 메인 1장만 주고 `totalPhotos`로 원래 장수를 알린다.
    final pageCount = math.max(total, photos.length);

    final age = info?.age ?? request.partnerAge;
    final name = info?.nickname ?? request.partnerNickname;
    final region = info != null && info!.regions.isNotEmpty
        ? info!.regions.first
        : request.partnerRegion;
    final country = info?.country ?? request.partnerCountry;
    final place = region != null
        ? ProfileCatalog.regionLabel(l10n, region)
        : (country == null ? null : ProfileCatalog.countryLabel(l10n, country));

    // 사진 위 흰 글자 — 밝은 사진에서도 읽히게 그림자를 깐다.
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
            const ColoredBox(color: Color(0xFFE6E6EB))
          else
            // 포스트 사진 넘기기(기획 4-1 "우측 영역 탭은 다음 사진, 좌측 탭은 이전 사진") + 밀기.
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
                      ? AuthedImage(url: photos[i])
                      : PhotoLockBackdrop(mainPhotoUrl: photos.first),
                ),
              ),
            ),
          // 잠긴 장(2번째부터, 오늘 내 포스트가 없을 때)이면 안내 + [새 사진 등록하기].
          if (page >= photos.length && photos.isNotEmpty)
            const PopupLockGuide(),
          // 글자는 손가락을 받지 않는다 — 사진 넘기는 탭이 그대로 지나간다.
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
                                name,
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
        ],
      ),
    );
  }
}

/// 신청 한마디 — 최대 100자. 보통은 시안 자리(306)에 다 들어가고, 넘치면 사진이 줄어든다.
/// 줄바꿈을 잔뜩 넣은 글처럼 **아주 길면 글자만 줄여** 칸에 다 담는다(스크롤 없음).
class _Message extends StatelessWidget {
  const _Message({required this.text, required this.minHeight});

  final String text;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    final width =
        MediaQuery.sizeOf(context).width - RequestDetailArt.textLeft * 2 * s;

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: minHeight,
        maxHeight: math.max(minHeight, 560 * s),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          RequestDetailArt.textLeft * s,
          0,
          RequestDetailArt.textLeft * s,
          44 * s,
        ),
        child: Align(
          alignment: Alignment.topLeft,
          heightFactor: 1,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: Text(
                text,
                // 시안 실측 — 글자 48 · 줄 간격 57.5 · 회색(130,130,140).
                style: TextStyle(
                  color: const Color(0xFF82828C),
                  fontSize: 48 * s,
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

/// `[✕ 거절하기]` · `[💬 대화하기]`.
class _DecideRow extends StatelessWidget {
  const _DecideRow({required this.onRefuse, required this.onAccept});

  final VoidCallback? onRefuse;
  final VoidCallback? onAccept;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    Widget button(String asset, Size size, double left, VoidCallback? onTap) =>
        Positioned(
          left: left * s,
          top: 0,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: ArtImage(
              asset,
              width: size.width,
              height: size.height,
              opacity: onTap == null ? 0.5 : 1,
            ),
          ),
        );

    return SizedBox(
      height: RequestDetailArt.acceptSize.height * s,
      child: Stack(
        children: [
          button(
            RequestDetailArt.refuse,
            RequestDetailArt.refuseSize,
            RequestDetailArt.refuseLeft,
            onRefuse,
          ),
          button(
            RequestDetailArt.accept,
            RequestDetailArt.acceptSize,
            RequestDetailArt.acceptLeft,
            onAccept,
          ),
        ],
      ),
    );
  }
}
