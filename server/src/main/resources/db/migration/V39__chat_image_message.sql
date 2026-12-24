-- 대화방 사진 메시지 (수정사항 2026-12-24 — "댓글창처럼 이미지도 넣을 수 있게")
--
-- 음성(V9)과 같은 방식이다 — 같은 chat_messages에 담고 파일은 스토리지, 여기에는 key만.
-- 가로·세로를 함께 두는 이유: 사진을 받기 전에도 말풍선 크기를 그려야 대화가 밀리지 않는다.
-- 사진과 글을 같이 보내면 메시지 두 개(사진 → 글)다. IMAGE의 body는 늘 비어 있다.

ALTER TABLE chat_messages
    MODIFY COLUMN type ENUM('TEXT','VOICE','IMAGE') NOT NULL DEFAULT 'TEXT'
        COMMENT '메시지 종류. VOICE면 audio_*, IMAGE면 image_* 를 쓰고 body는 빈다',
    ADD COLUMN image_key VARCHAR(255) NULL
        COMMENT '사진 스토리지 key. IMAGE가 아니면 NULL' AFTER audio_duration_ms,
    ADD COLUMN image_width INT NULL
        COMMENT '사진 가로(px)' AFTER image_key,
    ADD COLUMN image_height INT NULL
        COMMENT '사진 세로(px)' AFTER image_width;
