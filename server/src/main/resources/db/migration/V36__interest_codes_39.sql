-- 관심사를 기획 표 39종으로(2026-11-28 — 기획서 261128 2-2 STEP4 · 드라이브 `interest_category_options.xlsx`).
--
-- 코드: `INT001`~`INT039`(8묶음). 옛 4묶음 37종 코드(`TRAVEL` …)를 가장 가까운 새 코드로 옮기고,
-- 새 목록에 짝이 없는 것(재테크 · IT · 뷰티 · 웰빙 · 미니멀 · 지속가능성 · 애니 · 웹툰 · 축구 · 야구 · 농구 · 골프 · 테니스 ·
-- 수영 · 자전거)은 지운다. 한 사람이 두 옛 코드를 같은 새 코드로 갖게 되면(K-POP·J-POP → 팝 등) 하나만 남는다.
-- 서버는 코드 값을 검사하지 않는다(개수만 본다) — 앱 `ProfileCatalog.legacyInterestCodes`와 같은 짝이다.

-- 1) 옮기기 — 같은 사람에게 이미 그 새 코드가 있으면(겹침) 건너뛴다(IGNORE), 남은 옛 줄은 3)에서 지운다.
UPDATE IGNORE user_interests SET code = CASE code
    WHEN 'TRAVEL'     THEN 'INT001'
    WHEN 'PHOTO'      THEN 'INT021'
    WHEN 'ART'        THEN 'INT009'
    WHEN 'READING'    THEN 'INT011'
    WHEN 'MUSIC'      THEN 'INT016'
    WHEN 'MOVIE'      THEN 'INT006'
    WHEN 'DRAMA'      THEN 'INT007'
    WHEN 'GAME'       THEN 'INT036'
    WHEN 'WORKOUT'    THEN 'INT025'
    WHEN 'COOKING'    THEN 'INT033'
    WHEN 'CAFE'       THEN 'INT031'
    WHEN 'PET'        THEN 'INT035'
    WHEN 'CAMPING'    THEN 'INT004'
    WHEN 'EXHIBITION' THEN 'INT008'
    WHEN 'SINGING'    THEN 'INT016'
    WHEN 'SELF_DEV'   THEN 'INT013'
    WHEN 'FASHION'    THEN 'INT039'
    WHEN 'KPOP'       THEN 'INT017'
    WHEN 'JPOP'       THEN 'INT017'
    WHEN 'MUSICAL'    THEN 'INT010'
    WHEN 'FESTIVAL'   THEN 'INT020'
    WHEN 'CLIMBING'   THEN 'INT029'
    ELSE code
END
WHERE code NOT LIKE 'INT%';

-- 2) 짝이 없는 옛 코드 · 겹쳐서 못 옮긴 옛 줄을 지운다.
DELETE FROM user_interests WHERE code NOT LIKE 'INT%';
