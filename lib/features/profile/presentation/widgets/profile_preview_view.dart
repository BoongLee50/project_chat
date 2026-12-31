import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/authed_image.dart';
import '../../../../shared/widgets/design_canvas.dart';
import '../../../../shared/widgets/person_face.dart';
import '../../../chat/presentation/widgets/chat_art.dart';
import '../../../chat/presentation/widgets/talk_art.dart';
import '../../../garden/presentation/widgets/garden_art.dart';
import '../../../onboarding/presentation/screens/interest_step_screen.dart';
import '../../data/models/profile_catalog.dart';

/// [미리 보기]에 그릴 것 — 내 것(`MeProfile`)이든 남의 것(`PostInfo`)이든 이 모양으로 옮겨 담는다.
class ProfilePreviewData {
  const ProfilePreviewData({
    required this.nickname,
    this.gender,
    this.age,
    this.country,
    this.online = false,
    this.mainPhotoUrl,
    this.intro,
    this.interests = const [],
    this.regions = const [],
  });

  final String nickname;

  /// MALE | FEMALE — 큰 사진이 없을 때 얼굴 그림을 고른다.
  final String? gender;
  final int? age;

  /// KR | JP
  final String? country;

  /// 사진 오른쪽 위 `● ON` — 가든 카드와 같은 규칙(지금 접속 중이거나 최근 1시간, 기획서 261207 4-1).
  /// 내 미리보기는 지금 앱을 쓰고 있으니 늘 켠다.
  final bool online;

  /// 프로필(자유) 사진 — 화면 가운데 큰 2:3 칸.
  final String? mainPhotoUrl;

  final String? intro;
  final List<String> interests;
  final List<String> regions;
}

/// 프로필 **[미리보기] 창**(기획서 261207 8-6 · 그래픽 `프로필 화면/8. 프로필_미리보기 화면`, 2026-12-08~09).
///
/// 🚨 **이 창은 남도 본다.** 내가 [미리보기]를 눌러 볼 때도, 다른 사람이 내 프로필을
/// 눌렀을 때도 같은 창이 뜬다(기획 2026-10-04 · 8-6 "다른 사용자에게 어떻게 출력되는지"). 그래서
/// 내 화면(`ProfilePreviewScreen`)과 남의 화면(`ProfileViewScreen`)이 **이 위젯 하나**를 쓴다.
///
/// 두 모습이 있다.
/// - **기본**: 큰 사진(위에 이름 나이 · 나라, 지역 · `● ON`) + 자기소개. 사진 오른쪽 아래 `^`.
/// - **상세**: 같은 내용 아래에 관심사 · 거주 지역이 펼쳐지고 화면이 위로 올라간다(시안 둘의 차이가
///   정확히 268 — 사진 윗부분과 이름이 머리 줄 밑으로 들어간다). 화면 오른쪽 아래 `v`로 기본에 돌아간다.
///   상세가 화면보다 길면 세로로 스크롤한다.
///
/// 등록하지 않은 항목(자기소개 · 관심사 · 거주 지역)은 **칸째 그리지 않는다**(8-6).
/// [bottom]은 남의 프로필일 때만 들어가는 하단 버튼 자리다(`button_longframe` + 글자).
class ProfilePreviewView extends StatefulWidget {
  const ProfilePreviewView({
    super.key,
    required this.data,
    this.onBack,
    this.onMore,
    this.bottom,
    this.showViewOriginal = false,
  });

  final ProfilePreviewData data;
  final VoidCallback? onBack;

  /// 머리 오른쪽 `⋯` — **남의 프로필일 때만** 넘긴다(신고하기 · 차단하기, 기획서 261228 5장).
  /// 없으면 그리지 않는다.
  final VoidCallback? onMore;
  final Widget? bottom;

  /// `[원문]`을 보이는가 — **남의 프로필이고 나라가 다를 때만**(내 미리 보기와 같은 나라 사람은 안 보인다,
  /// 기획 답 2026-12-24 — 10-05의 "같은 나라면 흐리게"를 뒤집음).
  final bool showViewOriginal;

  static const _dir = 'assets/images/scene_profile/preview';

  /// 머리 줄 — `<`(65,137) · 로고(한 371×95 / 일 521×94 — `localizedAssets`, 2026-12-24).
  static const back = '$_dir/button_previewback.png'; // 60×101
  static const logo = '$_dir/title_appmains.png';

  /// 로고 자리(시안 2026-12-24) — 한 394,140 / 일 293,140. 화면 가운데가 아니다.
  static double logoLeft(bool ja) => ja ? 293 : 394;
  static const double logoTop = 140;

  /// `⋯` 자리 — 그림 파일이 따로 오지 않아 기획서 5장 그림에서 쟀다(가운데 970, 187 — `<`와 같은 높이).
  /// 그림은 채팅창 `⋯`과 같은 한 벌([ChatArt.viewMore]).
  static const Offset moreAt = Offset(935, 181);

  /// `^` 상세로 · `v` 기본으로(168×168).
  static const toDetail = '$_dir/button_details_preview.png';
  static const toBasic = '$_dir/button_basic_preview.png';

  /// 줄 사이 보라 선(891×4) — 약관 동의 화면 그림과 같다(SHARED).
  static const divider =
      'assets/images/scene_login/terms/icon_porfile_agreefillbar.png';

  /// 이름 글자색(머리 · 줄 이름) — 거의 검정.
  static const Color ink = Color(0xFF222222);

  /// 자기소개 · 거주 지역 값 — 시안 실측 회색(130,130,140).
  static const Color gray = Color(0xFF82828C);

  /// 자기소개 글의 왼쪽(오른쪽도 같은 여백) — [원문] 버튼도 이 선에 선다.
  static const double introLeft = 65;

  /// 자기소개 글의 크기·줄 간격 — 시안 48 · 1.19에서 글자 20% · 줄 간격 10% 키움(수정사항 20261212).
  /// **포스트 정보 창(받은 신청 상세 · 친구 상세)의 소개·신청 글도 이 크기에 맞춘다**(수정사항 20261231).
  static const double introFontSize = 48 * 1.2;
  static const double introLineHeight = 1.19 * 1.1;

  static TextStyle introStyle(double s) => TextStyle(
    color: gray,
    fontSize: introFontSize * s,
    height: introLineHeight,
  );

  /// 스크롤 칸 윗변(시안 341) — 사진 카드가 여기서 시작하고, 위로 올라가면 여기서 잘린다.
  static const double bodyTop = 341;

  /// 기본 → 상세로 올리는 거리(시안 두 장의 차이).
  static const double detailLift = 268;

  @override
  State<ProfilePreviewView> createState() => _ProfilePreviewViewState();
}

class _ProfilePreviewViewState extends State<ProfilePreviewView> {
  final _scroll = ScrollController();
  bool _detail = false;

  ProfilePreviewData get data => widget.data;

  /// 닫을 때 상태바 글자를 **밝게 되돌린다.**
  ///
  /// ⚠️ 메인 셸은 상태바 자리를 `SafeArea`로 비워 두어 그 자리에 스타일을 정하는 위젯이 없다 —
  /// 그래서 이 창이 남긴 "어두운 글자"가 그대로 남아 **검은 바탕에 시계가 묻혔다**(실기 확인).
  @override
  void dispose() {
    _scroll.dispose();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
    super.dispose();
  }

  void _showDetail(double s) {
    setState(() => _detail = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final to = math.min(
        ProfilePreviewView.detailLift * s,
        _scroll.position.maxScrollExtent,
      );
      _scroll.animateTo(
        to,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _showBasic() async {
    if (_scroll.hasClients && _scroll.offset > 0) {
      await _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    }
    if (mounted) setState(() => _detail = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    final statusBar = MediaQuery.paddingOf(context).top;
    // 시안은 상태바를 ≈90 안에 둔다 — 그보다 높은 기기만 그만큼 내린다.
    final drop = math.max(0.0, statusBar - 90 * s);
    final ja = Localizations.localeOf(context).languageCode == 'ja';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // 흰 바탕이라 상태바 글자를 어둡게.
      value: SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: Colors.white,
        child: Column(
          children: [
            // 머리 줄은 고정 — 긴 본문을 내려도 돌아갈 길이 보인다.
            SizedBox(
              height: ProfilePreviewView.bodyTop * s + drop,
              child: Stack(
                children: [
                  Positioned(
                    left: ProfilePreviewView.logoLeft(ja) * s,
                    top: ProfilePreviewView.logoTop * s + drop,
                    child: const ArtImage(
                      ProfilePreviewView.logo,
                      width: 371,
                      height: 95,
                    ),
                  ),
                  // 손가락 자리를 넓히는 여백(30)만큼 바깥으로 — 그림 자체는 65,137에 선다.
                  Positioned(
                    left: 35 * s,
                    top: 107 * s + drop,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap:
                          widget.onBack ??
                          () => Navigator.of(context).maybePop(),
                      child: Padding(
                        padding: EdgeInsets.all(30 * s),
                        child: const ArtImage(
                          ProfilePreviewView.back,
                          width: 60,
                          height: 101,
                        ),
                      ),
                    ),
                  ),
                  // 그림이 70×12로 얇다 — 누르는 자리만 넓힌다.
                  if (widget.onMore != null)
                    Positioned(
                      left: (ProfilePreviewView.moreAt.dx - 40) * s,
                      top: (ProfilePreviewView.moreAt.dy - 60) * s + drop,
                      child: Semantics(
                        button: true,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: widget.onMore,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 40 * s,
                              vertical: 60 * s,
                            ),
                            child: ArtImage(
                              ChatArt.viewMore,
                              width: ChatArt.viewMoreSize.width,
                              height: ChatArt.viewMoreSize.height,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: SingleChildScrollView(
                      controller: _scroll,
                      padding: EdgeInsets.only(
                        bottom: (_detail ? 330 : 120) * s,
                      ),
                      child: _Body(
                        data: data,
                        detail: _detail,
                        showViewOriginal: widget.showViewOriginal,
                        onDetail: () => _showDetail(s),
                      ),
                    ),
                  ),
                  if (_detail)
                    // 시안 840,2324(화면 아래에서 148) — 스크롤과 상관없이 화면에 붙어 있다.
                    Positioned(
                      right: (1080 - 840 - 168) * s,
                      bottom: (widget.bottom == null ? 148 : 30) * s,
                      child: _RoundButton(
                        art: ProfilePreviewView.toBasic,
                        onTap: _showBasic,
                      ),
                    ),
                ],
              ),
            ),
            ?widget.bottom,
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.data,
    required this.detail,
    required this.onDetail,
    required this.showViewOriginal,
  });

  final ProfilePreviewData data;
  final bool detail;
  final VoidCallback onDetail;
  final bool showViewOriginal;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    final l10n = L10n.of(context);
    final intro = data.intro?.trim();
    final hasIntro = intro != null && intro.isNotEmpty;
    final region = data.regions.isEmpty ? null : data.regions.first;
    final hasDetail = data.interests.isNotEmpty || region != null;

    final label = TextStyle(
      color: ProfilePreviewView.ink,
      fontSize: 54 * s,
      fontWeight: FontWeight.w800,
      height: 1.15,
    );

    Widget divider() => Padding(
      padding: EdgeInsets.only(left: 93 * s),
      child: const Align(
        alignment: Alignment.centerLeft,
        child: ArtImage(ProfilePreviewView.divider, width: 891, height: 4),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 사진 카드(29,341 · 1022×1533 = 2:3).
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 29 * s),
          child: _PhotoCard(
            data: data,
            // 상세에서는 `^` 대신 화면 아래 `v`가 돈다.
            onDetail: detail || !hasDetail ? null : onDetail,
          ),
        ),
        if (showViewOriginal) ...[
          // 소개 바로 위 **왼쪽**, 소개 글과 같은 선(수정사항 20261231) — 받은 신청 상세의 [원문]과 같은 꼴.
          SizedBox(height: 30 * s),
          Padding(
            padding: EdgeInsets.only(left: ProfilePreviewView.introLeft * s),
            child: const Align(
              alignment: Alignment.centerLeft,
              child: _ViewOriginalButton(),
            ),
          ),
        ],
        if (hasIntro) ...[
          // 카드 아랫변(1874) → 소개(1953).
          SizedBox(height: (showViewOriginal ? 24 : 79) * s),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ProfilePreviewView.introLeft * s,
            ),
            child: Text(intro, style: ProfilePreviewView.introStyle(s)),
          ),
        ],
        if (detail) ...[
          if (data.interests.isNotEmpty) ...[
            // 소개 끝 → 선(1999) → 관심사(2060) → 칩(2161, 265×114 · 사이 25).
            SizedBox(height: (hasIntro ? 88 : 79) * s),
            divider(),
            SizedBox(height: 57 * s),
            Padding(
              padding: EdgeInsets.only(left: 93 * s),
              child: Text(l10n.profileInterests, style: label),
            ),
            SizedBox(height: 39 * s),
            Padding(
              padding: EdgeInsets.fromLTRB(93 * s, 0, 60 * s, 0),
              child: Wrap(
                spacing: 25 * s,
                runSpacing: 24 * s,
                children: [
                  for (final code in data.interests)
                    InterestChip(
                      label: ProfileCatalog.interestLabel(l10n, code),
                      on: true,
                    ),
                ],
              ),
            ),
          ],
          if (region != null) ...[
            // 칩 아랫변(2275) → 선(2363) → 거주 지역(2423) · 값(445).
            SizedBox(
              height:
                  (data.interests.isNotEmpty ? 88 : (hasIntro ? 88 : 79)) * s,
            ),
            divider(),
            SizedBox(height: 56 * s),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 93 * s),
                SizedBox(
                  width: (445 - 93 - 16) * s,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l10n.onboardingResidenceRegion,
                      maxLines: 1,
                      style: label,
                    ),
                  ),
                ),
                SizedBox(width: 16 * s),
                Expanded(
                  child: Text(
                    ProfileCatalog.areaPlaceLabel(l10n, region),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: label.copyWith(
                      color: ProfilePreviewView.gray,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(width: 60 * s),
              ],
            ),
          ],
        ],
      ],
    );
  }
}

/// 큰 사진 카드 — 사진 위 왼쪽에 이름 나이 · 나라, 지역, 오른쪽 위 `● ON`, 오른쪽 아래 `^`.
class _PhotoCard extends StatelessWidget {
  const _PhotoCard({required this.data, this.onDetail});

  final ProfilePreviewData data;

  /// `^` — 없으면 버튼을 그리지 않는다(상세 화면 · 펼칠 것이 없을 때).
  final VoidCallback? onDetail;

  @override
  Widget build(BuildContext context) {
    final s = DesignCanvas.scaleOf(context);
    final l10n = L10n.of(context);
    final url = data.mainPhotoUrl;
    final empty = NoPhotoPanel(gender: data.gender);
    final country = data.country;
    final region = data.regions.isEmpty ? null : data.regions.first;
    // "한국, 서울특별시" — 지역을 안 골랐으면 나라만.
    final place = region != null
        ? ProfileCatalog.regionLabel(l10n, region)
        : (country == null ? null : ProfileCatalog.countryLabel(l10n, country));
    // 밝은 사진 위에서도 흰 글자가 읽히게 옅은 그림자.
    const shadow = [Shadow(color: Color(0x66000000), blurRadius: 8)];

    return AspectRatio(
      aspectRatio: 1022 / 1533,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(44 * s),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 🚨 자유 사진이 없으면 **성별 얼굴 그림**이다(기획 답 2026-12-24 — 모든 화면 같은 그림).
            // 얼굴(동그란) 사진으로 채우지는 않는다(기획 2026-10-04).
            if (url == null) empty else AuthedImage(url: url, fallback: empty),
            // 이름(86,430) — 카드 안에서는 57,89.
            Positioned(
              left: 57 * s,
              top: 89 * s,
              right: (data.online ? 1022 - 812 + 20 : 57) * s,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: data.nickname),
                        if (data.age != null) TextSpan(text: ' ${data.age}'),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 80 * s,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                      shadows: shadow,
                    ),
                  ),
                  if (place != null)
                    Text(
                      place,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 60 * s,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        shadows: shadow,
                      ),
                    ),
                ],
              ),
            ),
            if (data.online)
              // 841,430 → 카드 안 812,89. 그림은 가든 카드 것(SHARED).
              Positioned(
                left: 812 * s,
                top: 89 * s,
                child: ArtImage(
                  GardenArt.badgeOnline,
                  width: GardenArt.badgeOnlineSize.width,
                  height: GardenArt.badgeOnlineSize.height,
                ),
              ),
            if (onDetail != null)
              // 839,1660 → 카드 안 810,1319.
              Positioned(
                left: 810 * s,
                top: 1319 * s,
                child: _RoundButton(
                  art: ProfilePreviewView.toDetail,
                  onTap: onDetail!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// `^`·`v` 동그란 버튼(168×168).
class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.art, required this.onTap});

  final String art;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ArtImage(art, width: 168, height: 168),
    );
  }
}

/// `[원문]` — 그림은 받은 신청 상세 것을 같이 쓴다(203×72, 한·일. 2026-12-31까지는 옛 [원문보기] 248×72).
///
/// 🚧 **지금은 자리만 있다** — 번역 기능이 아직 없어 눌러도 하는 일이 없다(2026-10-05 사용자 결정).
/// 번역이 붙으면 자기소개를 원문 ↔ 번역문으로 바꾸는 일을 여기서 한다.
class _ViewOriginalButton extends StatelessWidget {
  const _ViewOriginalButton();

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () {}, // 🚧 번역 기능이 붙으면 여기서 원문 ↔ 번역문.
    child: ArtImage(
      RequestDetailArt.viewOriginal,
      width: RequestDetailArt.viewOriginalSize.width,
      height: RequestDetailArt.viewOriginalSize.height,
    ),
  );
}
