-- 대화 요청 푸시(기획서 261215 4-3, /server 2026-12-18) — FCM 기기 토큰.
-- 한 계정 한 기기(V37)라 **계정당 한 줄**이다. 다른 기기가 로그인하면 줄을 지우고, 새 기기가 다시 등록한다.
-- 같은 폰에서 계정을 바꾸면 토큰은 그대로라 UNIQUE로 막는다 — 옛 계정의 푸시가 새 계정 폰에 뜨면 안 된다.
CREATE TABLE push_tokens (
    user_id     CHAR(36)     NOT NULL,
    token       VARCHAR(512) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    platform    ENUM('ANDROID','IOS') NOT NULL,
    lang        CHAR(2)      NOT NULL DEFAULT 'ja',     -- 푸시 글 언어(기기 언어: ko / 그 밖은 ja)
    updated_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id),
    UNIQUE KEY uk_push_tokens_token (token),
    CONSTRAINT fk_push_tokens_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
);
