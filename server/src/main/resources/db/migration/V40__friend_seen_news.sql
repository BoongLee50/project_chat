-- 친구의 새 소식을 "봤다"(기획서 261228 7-1).
--
-- N마크 = 새로 등록된 친구 + 포스트가 갱신된 친구 중 **내가 아직 안 본 것**.
-- 예전 규칙(수락 후 7일이면 N)은 계산만으로 됐지만, "봤는가"는 적어 두어야 안다.
--
-- 🚨 고정(V27)과 똑같이 **보는 사람마다 따로**다 — 두 사람이 한 행을 같이 쓰므로 칼럼이 둘이다(함정 #86).
-- 친구 해제·차단은 이 행을 지우므로 다시 친구가 되면 저절로 "안 봄"부터 시작한다.
--
-- NULL = 친구가 된 뒤 한 번도 [친구 포스트 정보]를 열지 않았다(= 새 친구).

ALTER TABLE friendships
    ADD COLUMN requester_seen_at DATETIME NULL COMMENT '신청한 쪽이 상대의 [친구 포스트 정보]를 마지막으로 연 시각(V40)',
    ADD COLUMN addressee_seen_at DATETIME NULL COMMENT '받은 쪽이 상대의 [친구 포스트 정보]를 마지막으로 연 시각(V40)';

-- 이미 친구인 사람들: 지금까지 N이 없던 사이(수락한 지 7일 넘음)는 "봤다"로 시작한다 —
-- 비워 두면 오래된 친구 전원에게 한꺼번에 N이 켜진다. 7일 안 된 사이는 지금처럼 N인 채로 둔다.
UPDATE friendships
SET requester_seen_at = NOW(),
    addressee_seen_at = NOW()
WHERE status = 'ACCEPTED'
  AND accepted_at < NOW() - INTERVAL 7 DAY;
