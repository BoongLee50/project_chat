-- 거주(활동) 지역을 3단계 코드로(2026-11-28 — 국가 → 지역 → 세부 지역).
--
-- 목록: 달빛톡 드라이브 `그래픽 소스/로그인 화면/3. 거주 지역 선택 화면/region_options.xlsx`(region_code · subregion_code 칸).
-- 코드: 지역 `KR01`(서울특별시) · `JP13`(東京都), 세부 지역 `KR01-01`(강남). 앱은 세부 지역을 저장한다.
--
-- 옛 도시 코드 20개(`KR_SEOUL` …)를 새 코드로 옮긴다. 표에 그 도시가 세부 지역으로 있으면 세부 지역으로,
-- 광역 도시(서울·부산 …)처럼 없으면 지역 코드로 — 앱은 둘 다 읽는다(`ProfileCatalog.areaOf`·`placeOf`).
-- 서버는 코드 값을 검사하지 않는다(문자열 그대로 저장) — 이 표가 바뀌어도 서버 코드는 안 바뀐다.
UPDATE user_regions SET code = CASE code
    WHEN 'KR_SEOUL'    THEN 'KR01'
    WHEN 'KR_BUSAN'    THEN 'KR04'
    WHEN 'KR_DAEGU'    THEN 'KR05'
    WHEN 'KR_INCHEON'  THEN 'KR03'
    WHEN 'KR_GWANGJU'  THEN 'KR07'
    WHEN 'KR_DAEJEON'  THEN 'KR06'
    WHEN 'KR_ULSAN'    THEN 'KR08'
    WHEN 'KR_SEJONG'   THEN 'KR09-01'
    WHEN 'KR_SUWON'    THEN 'KR02-01'
    WHEN 'KR_GOYANG'   THEN 'KR02-05'
    WHEN 'KR_SEONGNAM' THEN 'KR02-02'
    WHEN 'JP_TOKYO'    THEN 'JP13'
    WHEN 'JP_OSAKA'    THEN 'JP27-01'
    WHEN 'JP_KYOTO'    THEN 'JP26-01'
    WHEN 'JP_NAGOYA'   THEN 'JP23-01'
    WHEN 'JP_YOKOHAMA' THEN 'JP14-01'
    WHEN 'JP_FUKUOKA'  THEN 'JP40-01'
    WHEN 'JP_SAPPORO'  THEN 'JP01-01'
    WHEN 'JP_KOBE'     THEN 'JP28-01'
    WHEN 'JP_SENDAI'   THEN 'JP04-01'
    ELSE code
END
WHERE code IN ('KR_SEOUL', 'KR_BUSAN', 'KR_DAEGU', 'KR_INCHEON', 'KR_GWANGJU', 'KR_DAEJEON', 'KR_ULSAN',
               'KR_SEJONG', 'KR_SUWON', 'KR_GOYANG', 'KR_SEONGNAM',
               'JP_TOKYO', 'JP_OSAKA', 'JP_KYOTO', 'JP_NAGOYA', 'JP_YOKOHAMA', 'JP_FUKUOKA', 'JP_SAPPORO',
               'JP_KOBE', 'JP_SENDAI');
