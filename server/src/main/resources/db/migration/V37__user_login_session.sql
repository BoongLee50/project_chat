-- 한 계정 한 기기(기획서 261207 12-12 재저장 2-2, /server 2026-12-12).
-- 같은 계정으로 다른 기기에서 로그인하면 옛 기기 세션을 끝낸다 — 로그인할 때마다 새 세션 ID를 여기 적고
-- 토큰(JWT `sid`)에 같은 값을 넣는다. 요청·갱신·소켓 인증 때 둘이 다르면 "다른 기기에서 로그인함"(SESSION_REPLACED).
-- NULL = 이 기능 이후로 아직 로그인한 적 없음(옛 토큰은 sid가 없어 일반 401 → 다시 로그인).
ALTER TABLE users ADD COLUMN login_session_id CHAR(36) NULL AFTER status;
