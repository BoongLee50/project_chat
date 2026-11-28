-- 약관 동의 화면(그래픽 소스 `로그인 화면\0. 이용약관 및 개인정보처리 방침 동의`, 2026-11-28) — 로그인 다음, 온보딩 STEP 1 앞.
--
-- 필수 둘(이용약관 · 개인정보 수집·이용)은 동의해야 넘어가므로 **동의한 시각**만 남긴다.
-- 선택 하나(광고성 정보 수신)는 동의 여부와 그 시각을 남긴다 — 나중에 설정에서 끄고 켤 수 있게.
-- 기존 회원은 이 화면 전에 가입했으므로 NULL / 0으로 남는다.
ALTER TABLE users
    ADD COLUMN terms_agreed_at     DATETIME   NULL AFTER country,
    ADD COLUMN privacy_agreed_at   DATETIME   NULL AFTER terms_agreed_at,
    ADD COLUMN marketing_agreed    TINYINT(1) NOT NULL DEFAULT 0 AFTER privacy_agreed_at,
    ADD COLUMN marketing_agreed_at DATETIME   NULL AFTER marketing_agreed;
