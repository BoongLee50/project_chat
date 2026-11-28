import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

part 'region_catalog.dart';

/// 관심사·지역 선택지. (기획서 화면 22·24)
///
/// 서버에는 **코드**를 저장한다(`user_interests.code` / `user_regions.code`).
/// 화면 문구가 바뀌거나 일본어가 추가돼도 저장값이 흔들리지 않게 하려는 것이며,
/// 신고 사유(`ReportReason`)와 같은 방식이다.
///
/// 그래서 이 파일에는 **코드와 아이콘만** 두고, 표시 문구는 전부 ARB에 있다.
/// 관심사 37종은 UI 문구라기보다 데이터 라벨에 가깝지만,
/// 번역 자원을 ARB 한곳에 모아 두려고 여기 넣었다. 선택지가 자주 바뀔 성격이면
/// 나중에 카탈로그 API로 옮기면 되고, 그때도 저장된 코드는 그대로 쓸 수 있다.
///
/// ---
/// 🚨 **여기 있는 [IconData]는 임시다**(기획 2026-09-19).
/// **관심사 화면의 버튼·아이콘은 전부 이미지 파일이 정본**이고, 코드가 그리거나
/// 텍스트로 대체하는 것이 아니다. 지금은 37종 중 **`영화` 한 장**(`Interest_movie.png`)만
/// 와 있어서 나머지를 `Icons.*`로 버티는 중이다.
///
/// 리소스가 오면 이 표를 **코드 → 에셋 경로**로 바꾸고 `ArtImage`로 그리면 된다.
/// ⚠️ 그때 [interestLabel]도 함께 걷힐 수 있다 — 받은 `Interest_movie.png`는
/// **아이콘과 "영화" 글자가 한 장에 같이 구워져 있다**(204×89). 즉 라벨이 그림에 들어 있으면
/// **일본어판이 따로 필요하다**(14 §2). 남은 것과 규격은 [08 §0-2](docs/08-assets-checklist.md).

/// 거주(활동) 지역 2단계 — 지역(서울특별시 / 東京都). 이름은 표의 한·일 칸.
class RegionArea {
  const RegionArea(this.code, this.ko, this.ja, this.places);

  final String code;
  final String ko;
  final String ja;
  final List<RegionPlace> places;

  String name({required bool ja}) => ja ? this.ja : ko;
}

/// 거주(활동) 지역 3단계 — 세부 지역(강남 / 23区).
class RegionPlace {
  const RegionPlace(this.code, this.ko, this.ja);

  final String code;
  final String ko;
  final String ja;

  String name({required bool ja}) => ja ? this.ja : ko;
}

class InterestItem {
  const InterestItem(this.code, this.icon);

  final String code;
  final IconData icon;
}

class InterestGroup {
  const InterestGroup(this.code, this.icon, this.items);

  final String code;
  final IconData icon;
  final List<InterestItem> items;
}

abstract final class ProfileCatalog {
  /// 관심사는 **최대 3개**(기획 7 본문, 확인 2026-09-19). 서버 `InterestsRequest`도 3으로 검증한다.
  ///
  /// ⚠️ **고르는 개수가 3일 뿐 종류는 아래 37종 그대로다.** 목록을 줄이는 것이 아니다.
  ///
  /// 📌 개수 표시에는 숫자를 박지 않았다 — ARB가 `{max}`로 받아 조립하므로
  /// 이 상수만 바꾸면 `(2/3)`·`저장하기 (2/3)`가 전부 따라온다.
  /// (개수는 **값이 변하는 것**이라 그림이 아니라 폰트가 맡는 자리다 — 14 §3)
  static const maxInterests = 3;

  /// 활동 지역은 **최대 1곳**(기획서 261002 8-1 — 2곳에서 줄었다). 서버 `RegionsRequest`도 1로 검증한다.
  static const maxRegions = 1;

  /// 자기소개는 **최대 300자, 띄어쓰기 포함**(기획서 261002 8-1 — 옛 "소개 한마디" 50자).
  /// 서버 `IntroRequest`와 같은 숫자다.
  ///
  /// 서버·DB와 같은 **코드포인트**로 센다 — 공백·이모지도 한 글자다.
  static const maxIntro = 300;

  static const _artDir = 'assets/images/scene_profile/create';

  /// 관심사 칩 **그림**(아이콘과 이름이 한 장에 구워져 있다, 204×89).
  /// 지금은 `영화` 한 장뿐이다 — 없는 코드는 [ProfileTagChip]이 같은 모양의 자리 칩을 그린다(08 §0-2).
  static const interestArt = <String, String>{
    'MOVIE':
        'assets/images/scene_garden/Interest_movie.png', // 같은 그림은 한 벌만(2026-11-15) — 가든 것
  };

  /// 활동 지역 칩 **그림**(이름이 구워져 있다, 210×88). 지금은 `서울` 한 장뿐이다 — 세부 지역(강남 …) 그림은 없다.
  static const regionArt = <String, String>{
    'KR01': '$_artDir/region_seoul.png', // "서울" — 지역 코드(옛 KR_SEOUL)일 때만
  };

  static const interestGroups = <InterestGroup>[
    InterestGroup('HOBBY', Icons.palette_outlined, [
      InterestItem('TRAVEL', Icons.flight_takeoff),
      InterestItem('PHOTO', Icons.photo_camera_outlined),
      InterestItem('ART', Icons.brush_outlined),
      InterestItem('READING', Icons.menu_book_outlined),
      InterestItem('MUSIC', Icons.music_note_outlined),
      InterestItem('MOVIE', Icons.movie_outlined),
      InterestItem('DRAMA', Icons.tv_outlined),
      InterestItem('GAME', Icons.sports_esports_outlined),
      InterestItem('WORKOUT', Icons.directions_run),
      InterestItem('COOKING', Icons.restaurant_outlined),
      InterestItem('CAFE', Icons.local_cafe_outlined),
      InterestItem('PET', Icons.pets_outlined),
      InterestItem('CAMPING', Icons.terrain_outlined),
      InterestItem('EXHIBITION', Icons.confirmation_number_outlined),
      InterestItem('SINGING', Icons.mic_none_outlined),
    ]),
    InterestGroup('LIFESTYLE', Icons.spa_outlined, [
      InterestItem('SELF_DEV', Icons.school_outlined),
      InterestItem('FINANCE', Icons.trending_up),
      InterestItem('IT', Icons.computer_outlined),
      InterestItem('FASHION', Icons.checkroom_outlined),
      InterestItem('BEAUTY', Icons.face_retouching_natural),
      InterestItem('WELLBEING', Icons.favorite_outline),
      InterestItem('MINIMAL', Icons.inventory_2_outlined),
      InterestItem('SUSTAINABLE', Icons.eco_outlined),
    ]),
    InterestGroup('CULTURE', Icons.theater_comedy_outlined, [
      InterestItem('KPOP', Icons.headphones_outlined),
      InterestItem('JPOP', Icons.headphones),
      InterestItem('ANIME', Icons.animation),
      InterestItem('WEBTOON', Icons.auto_stories_outlined),
      InterestItem('MUSICAL', Icons.theaters_outlined),
      InterestItem('FESTIVAL', Icons.celebration_outlined),
    ]),
    InterestGroup('SPORTS', Icons.sports_soccer, [
      InterestItem('SOCCER', Icons.sports_soccer),
      InterestItem('BASEBALL', Icons.sports_baseball),
      InterestItem('BASKETBALL', Icons.sports_basketball),
      InterestItem('GOLF', Icons.sports_golf),
      InterestItem('TENNIS', Icons.sports_tennis),
      InterestItem('SWIMMING', Icons.pool_outlined),
      InterestItem('CLIMBING', Icons.landscape_outlined),
      InterestItem('CYCLING', Icons.pedal_bike_outlined),
    ]),
  ];

  static String groupTitle(L10n l10n, String code) => switch (code) {
    'HOBBY' => l10n.interestGroupHobby,
    'LIFESTYLE' => l10n.interestGroupLifestyle,
    'CULTURE' => l10n.interestGroupCulture,
    'SPORTS' => l10n.interestGroupSports,
    _ => code,
  };

  /// 코드 → 표시 문구. 서버가 준 코드를 화면에 그릴 때 쓴다.
  ///
  /// 카탈로그에 없는 코드(구버전 등)는 코드 그대로 보여준다 — 빈칸보다는 낫다.
  static String interestLabel(L10n l10n, String code) => switch (code) {
    'TRAVEL' => l10n.interestTravel,
    'PHOTO' => l10n.interestPhoto,
    'ART' => l10n.interestArt,
    'READING' => l10n.interestReading,
    'MUSIC' => l10n.interestMusic,
    'MOVIE' => l10n.interestMovie,
    'DRAMA' => l10n.interestDrama,
    'GAME' => l10n.interestGame,
    'WORKOUT' => l10n.interestWorkout,
    'COOKING' => l10n.interestCooking,
    'CAFE' => l10n.interestCafe,
    'PET' => l10n.interestPet,
    'CAMPING' => l10n.interestCamping,
    'EXHIBITION' => l10n.interestExhibition,
    'SINGING' => l10n.interestSinging,
    'SELF_DEV' => l10n.interestSelfDev,
    'FINANCE' => l10n.interestFinance,
    'IT' => l10n.interestIt,
    'FASHION' => l10n.interestFashion,
    'BEAUTY' => l10n.interestBeauty,
    'WELLBEING' => l10n.interestWellbeing,
    'MINIMAL' => l10n.interestMinimal,
    'SUSTAINABLE' => l10n.interestSustainable,
    'KPOP' => l10n.interestKpop,
    'JPOP' => l10n.interestJpop,
    'ANIME' => l10n.interestAnime,
    'WEBTOON' => l10n.interestWebtoon,
    'MUSICAL' => l10n.interestMusical,
    'FESTIVAL' => l10n.interestFestival,
    'SOCCER' => l10n.interestSoccer,
    'BASEBALL' => l10n.interestBaseball,
    'BASKETBALL' => l10n.interestBasketball,
    'GOLF' => l10n.interestGolf,
    'TENNIS' => l10n.interestTennis,
    'SWIMMING' => l10n.interestSwimming,
    'CLIMBING' => l10n.interestClimbing,
    'CYCLING' => l10n.interestCycling,
    _ => code,
  };

  static IconData interestIcon(String code) {
    for (final group in interestGroups) {
      for (final item in group.items) {
        if (item.code == code) return item.icon;
      }
    }
    return Icons.tag;
  }

  // ── 지역(3단계: 국가 → 지역 → 세부 지역, 2026-11-28) ──────────────
  // 목록은 생성 파일 `region_catalog.dart`(드라이브 `region_options.xlsx` → `tools/spec/gen_region_catalog.py`).
  // 코드: 지역 `KR01`·`JP13`, 세부 지역 `KR01-01`. 🚨 저장은 **세부 지역**까지(사용자 2026-11-28 — 남이 보는 프로필도
  // 나중에 세부 지역까지 보여 준다). 옛 코드나 옮겨 온 데이터는 지역(`KR01`)만 있을 수도 있다 — 둘 다 읽는다.
  // 이름은 표의 한·일 칸에서 앱 언어로 고른다(ARB가 아니다 — 469곳이라 데이터로 둔다).

  static const countries = ['KR', 'JP'];

  /// 나라의 지역들(표 순서).
  static List<RegionArea> areasOf(String country) =>
      _regionAreas[country] ?? const [];

  /// 옛 도시 코드(2026-11-28 전) → 새 코드. 서버 V35가 DB를 옮기지만, 다른 기기의 옛 데이터·캐시도 읽히게 둔다.
  static const legacyRegionCodes = <String, String>{
    'KR_SEOUL': 'KR01',
    'KR_BUSAN': 'KR04',
    'KR_DAEGU': 'KR05',
    'KR_INCHEON': 'KR03',
    'KR_GWANGJU': 'KR07',
    'KR_DAEJEON': 'KR06',
    'KR_ULSAN': 'KR08',
    'KR_SEJONG': 'KR09-01',
    'KR_SUWON': 'KR02-01',
    'KR_GOYANG': 'KR02-05',
    'KR_SEONGNAM': 'KR02-02',
    'JP_TOKYO': 'JP13',
    'JP_OSAKA': 'JP27-01',
    'JP_KYOTO': 'JP26-01',
    'JP_NAGOYA': 'JP23-01',
    'JP_YOKOHAMA': 'JP14-01',
    'JP_FUKUOKA': 'JP40-01',
    'JP_SAPPORO': 'JP01-01',
    'JP_KOBE': 'JP28-01',
    'JP_SENDAI': 'JP04-01',
  };

  static String _canon(String code) => legacyRegionCodes[code] ?? code;

  /// 코드(지역이든 세부 지역이든)가 속한 지역. 모르는 코드면 null.
  static RegionArea? areaOf(String code) {
    final c = _canon(code);
    final areaCode = c.split('-').first;
    if (areaCode.length < 3) return null;
    for (final area in areasOf(areaCode.substring(0, 2))) {
      if (area.code == areaCode) return area;
    }
    return null;
  }

  /// 세부 지역. 코드가 지역까지만이면(옛 데이터) null.
  static RegionPlace? placeOf(String code) {
    final c = _canon(code);
    if (!c.contains('-')) return null;
    for (final place in areaOf(c)?.places ?? const <RegionPlace>[]) {
      if (place.code == c) return place;
    }
    return null;
  }

  static bool _ja(L10n l10n) => l10n.localeName.startsWith('ja');

  static String countryLabel(L10n l10n, String code) => switch (code) {
    'KR' => l10n.countryKorea,
    'JP' => l10n.countryJapan,
    _ => code,
  };

  static String countryFlag(String code) => switch (code) {
    'KR' => '🇰🇷',
    'JP' => '🇯🇵',
    _ => '',
  };

  /// 지역 이름("서울특별시" / "ソウル特別市").
  static String areaLabel(L10n l10n, String code) =>
      areaOf(code)?.name(ja: _ja(l10n)) ?? code;

  /// 가장 자세한 이름 한 칸 — 세부 지역이 있으면 그것("강남"), 없으면 지역("서울특별시").
  /// 칩·친구 목록처럼 짧게 쓰는 자리.
  static String cityLabel(L10n l10n, String code) {
    final place = placeOf(code);
    if (place != null) return place.name(ja: _ja(l10n));
    return areaLabel(l10n, code);
  }

  /// "한국, 서울특별시" — 나라와 **지역**(2단계). 지금 남이 보는 곳(가든·대화방·친구·프로필 보기)이 쓴다.
  /// 🔜 남이 보는 프로필은 나중에 세부 지역까지 보여 준다(사용자 2026-11-28) — 그때 [fullLabel]로 바꾼다.
  static String regionLabel(L10n l10n, String code) {
    final country = countryOf(code);
    if (country == null) return code;
    return l10n.regionLabelFormat(
      countryLabel(l10n, country),
      areaLabel(l10n, code),
    );
  }

  /// "서울특별시 강남" — 지역과 세부 지역(세부가 없으면 지역만).
  static String fullLabel(L10n l10n, String code) {
    final area = areaLabel(l10n, code);
    final place = placeOf(code);
    return place == null ? area : '$area ${place.name(ja: _ja(l10n))}';
  }

  /// 지역 코드가 속한 국가(`KR`/`JP`). 알 수 없으면 null.
  static String? countryOf(String regionCode) =>
      areaOf(regionCode)?.code.substring(0, 2);
}
