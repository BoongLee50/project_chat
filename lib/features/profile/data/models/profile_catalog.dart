import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

part 'interest_catalog.dart';
part 'region_catalog.dart';

/// 관심사·지역 선택지.
///
/// 서버에는 **코드**를 저장한다(`user_interests.code` / `user_regions.code`) — 문구가 바뀌어도 저장값이 흔들리지 않게.
/// 서버는 코드 값을 검사하지 않는다(개수만 본다).
///
/// - **관심사**(기획서 261128 2-2 STEP4 · 드라이브 `4. 관심사 등록 화면/interest_category_options.xlsx`, 2026-11-28):
///   8묶음 39종, 코드 `INT001`~`INT039`. 한·일 이름 모두 표(생성 파일 `interest_catalog.dart`).
///   묶음 아이콘은 그림(`scene_login/step4/icon_interest_*`, 표의 `1단계_이미지 파일`).
/// - **지역**: 3단계 — 아래 `// ── 지역` 절과 생성 파일 `region_catalog.dart`.
///
/// 🚨 관심사·지역 **칩 그림**(이름이 구워진 칩)은 아직 `영화`·`서울` 한 장씩뿐이다 — 없는 코드는 [ProfileTagChip]이
/// 같은 모양의 자리 칩을 글자로 그린다(08 §0-2). 아이콘의 `Icons.*`는 자리 표시다.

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

/// 관심사 한 종(코드 · 한·일 이름).
class InterestItem {
  const InterestItem(this.code, this.ko, this.ja);

  final String code;
  final String ko;
  final String ja;

  String name({required bool ja}) => ja ? this.ja : ko;
}

/// 관심사 묶음(1단계 대분류) — 아이콘은 그림([art]), [icon]은 그림을 못 쓰는 자리(옛 프로필 시트)의 자리 표시.
class InterestGroup {
  const InterestGroup(
    this.code,
    this.ko,
    this.ja,
    this.art,
    this.icon,
    this.items,
  );

  final String code;
  final String ko;
  final String ja;
  final String art;
  final IconData icon;
  final List<InterestItem> items;

  String name({required bool ja}) => ja ? this.ja : ko;
}

abstract final class ProfileCatalog {
  /// 관심사는 **최소 1개 · 최대 3개**(기획서 261128 2-2 STEP4). 서버 `InterestsRequest`도 3으로 검증한다.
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
    'INT006':
        'assets/images/scene_garden/Interest_movie.png', // 같은 그림은 한 벌만(2026-11-15) — 가든 것
  };

  /// 활동 지역 칩 **그림**(이름이 구워져 있다, 210×88). 지금은 `서울` 한 장뿐이다 — 세부 지역(강남 …) 그림은 없다.
  static const regionArt = <String, String>{
    'KR01': '$_artDir/region_seoul.png', // "서울" — 지역 코드(옛 KR_SEOUL)일 때만
  };

  /// 관심사 8묶음 39종 — 생성 파일 `interest_catalog.dart`(드라이브 `interest_category_options.xlsx`
  /// → `tools/spec/gen_interest_catalog.py`). 한·일 이름 모두 표에서 온다(2026-11-28 13:14판).
  /// 🚨 코드(`INT001`~)는 저장값이다 — 표 순서를 바꾸거나 다시 매기지 말 것.
  static const interestGroups = _interestGroups;

  /// 옛 관심사 코드(2026-11-28 전, 4묶음 37종) → 새 코드. 서버 V36이 DB를 옮기지만 다른 기기의 옛 데이터도 읽히게 둔다.
  /// 새 목록에 마땅한 짝이 없는 것(재테크·IT·축구 …)은 없다 — V36이 지운다.
  static const legacyInterestCodes = <String, String>{
    'TRAVEL': 'INT001',
    'PHOTO': 'INT021',
    'ART': 'INT009',
    'READING': 'INT011',
    'MUSIC': 'INT016',
    'MOVIE': 'INT006',
    'DRAMA': 'INT007',
    'GAME': 'INT036',
    'WORKOUT': 'INT025',
    'COOKING': 'INT033',
    'CAFE': 'INT031',
    'PET': 'INT035',
    'CAMPING': 'INT004',
    'EXHIBITION': 'INT008',
    'SINGING': 'INT016',
    'SELF_DEV': 'INT013',
    'FASHION': 'INT039',
    'KPOP': 'INT017',
    'JPOP': 'INT017',
    'MUSICAL': 'INT010',
    'FESTIVAL': 'INT020',
    'CLIMBING': 'INT029',
  };

  static String _canonInterest(String code) =>
      legacyInterestCodes[code] ?? code;

  /// 옛 관심사 코드를 지금 코드(`INT…`)로 — 편집 화면이 고른 칸을 켤 때 쓴다.
  static String canonInterest(String code) => _canonInterest(code);

  static InterestGroup? _groupOfItem(String code) {
    final c = _canonInterest(code);
    for (final group in interestGroups) {
      for (final item in group.items) {
        if (item.code == c) return group;
      }
    }
    return null;
  }

  static InterestItem? _item(String code) {
    final c = _canonInterest(code);
    for (final item in _groupOfItem(c)?.items ?? const <InterestItem>[]) {
      if (item.code == c) return item;
    }
    return null;
  }

  /// 묶음 이름("여행·외출" / "旅行・おでかけ").
  static String groupTitle(L10n l10n, String code) {
    for (final group in interestGroups) {
      if (group.code == code) return group.name(ja: _ja(l10n));
    }
    return code;
  }

  /// 코드 → 표시 문구. 서버가 준 코드를 화면에 그릴 때 쓴다(옛 코드도 읽는다).
  ///
  /// 카탈로그에 없는 코드는 코드 그대로 보여준다 — 빈칸보다는 낫다.
  static String interestLabel(L10n l10n, String code) =>
      _item(code)?.name(ja: _ja(l10n)) ?? code;

  /// 자리 표시 아이콘(옛 프로필 시트) — 묶음의 아이콘을 쓴다.
  static IconData interestIcon(String code) =>
      _groupOfItem(code)?.icon ?? Icons.tag;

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

  /// "경기도, 성남" — 지역과 세부 지역을 쉼표로(새 프로필 메인 [거주 지역], 2026-12-07). 세부가 없으면 지역만.
  static String areaPlaceLabel(L10n l10n, String code) {
    final area = areaLabel(l10n, code);
    final place = placeOf(code);
    return place == null
        ? area
        : l10n.regionLabelFormat(area, place.name(ja: _ja(l10n)));
  }

  /// 옛 지역 코드를 지금 코드로(모르는 것은 그대로).
  static String canonRegion(String code) => _canon(code);

  /// 지역 코드가 속한 국가(`KR`/`JP`). 알 수 없으면 null.
  static String? countryOf(String regionCode) =>
      areaOf(regionCode)?.code.substring(0, 2);
}
