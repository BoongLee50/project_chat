package com.moonlighttalk.server.common.response;

/// 클라이언트가 문구를 고르는 기준값. (docs/09 ②단계)
///
/// 서버도 `message`를 계속 내려보내지만, 그건 운영 로그용이자
/// 클라가 아직 매핑하지 않은 코드의 폴백이다. 화면에 보이는 문장은
/// 클라 ARB가 정한다 — 그래야 번역 자원이 한곳에 모인다.
///
/// 이름은 `도메인_상황` 형태. `VALIDATION_FAILED`·`NOT_FOUND`는 지우지 않고
/// **최후 폴백**으로 남긴다(코드를 정하지 않은 새 예외가 떨어질 자리).
public enum ErrorCode {
    // ── 공통 ────────────────────────────────────────────
    UNAUTHORIZED,
    USER_NOT_FOUND,

    // ── auth ───────────────────────────────────────────
    PROVIDER_DISABLED,
    /**
     * 같은 계정이 <b>다른 기기에서 로그인</b>해 이 기기의 세션이 끝났다(기획서 261207 2-2, 2026-12-12 재저장).
     * HTTP 401 · 소켓 {@code AUTH_FAIL.code} · 소켓 {@code SESSION_REPLACED} 패킷으로 온다 —
     * 앱은 토큰을 지우고 *"다른 기기에서 로그인하여 접속이 종료되었습니다"* 팝업 뒤 타이틀로.
     * (일반 {@link #UNAUTHORIZED}와 달리 <b>갱신을 시도해도 소용없다</b>.)
     */
    SESSION_REPLACED,

    // ── profile ────────────────────────────────────────
    NICKNAME_INVALID,
    NICKNAME_DUPLICATE,
    NICKNAME_FORMAT,
    AGE_RESTRICTED,

    // ── post ───────────────────────────────────────────
    POST_PHOTO_REQUIRED,
    POST_PHOTO_NOT_FOUND,
    POST_PHOTO_NOT_MINE,
    POST_PHOTO_LIMIT,
    POST_PHOTO_LOCKED,
    POST_REPLACE_LIMIT,
    POST_REPLACE_FREE_LIMIT,
    POST_NOT_PUBLISHED_TODAY,

    // ── garden ─────────────────────────────────────────
    GARDEN_TARGET_BLOCKED,
    /** 댓글이 50자를 넘었다(기획 4-2). */
    COMMENT_TOO_LONG,
    /** 3단계보다 깊은 답글을 달려 했다. */
    COMMENT_DEPTH_EXCEEDED,
    /** 답글을 달 부모 댓글이 없다(또는 다른 포스트의 댓글이다). */
    COMMENT_PARENT_NOT_FOUND,
    /** 첨부 이미지 키가 내 것이 아니다. */
    COMMENT_IMAGE_KEY_INVALID,
    /**
     * 답글을 달 자격이 없다 — 한 스레드는 <b>글쓴이와 스레드를 시작한 사람</b>의 1:1 대화이고
     * 답글은 <b>번갈아</b> 달린다. 자기 댓글에 자기가 달거나, 제3자가 끼어들 때 나온다.
     */
    COMMENT_REPLY_NOT_ALLOWED,
    /**
     * 이 댓글에는 이미 답글이 있다 — <b>댓글 하나에 답글은 하나</b>(사용자 확정 2026-10-11, V30).
     * 2차는 1차 하나당 1번, 3차는 2차 하나당 1번이라 한 줄로만 이어진다.
     */
    COMMENT_ALREADY_REPLIED,
    /**
     * 내 포스트에 <b>새 댓글(1단계)</b>을 달려 했다 — 내 포스트에 좋아요를 못 누르는 것과 같다
     * (기획 2026-10-11). 받은 댓글에 <b>답글</b>은 단다(3단계 대화의 2단계가 글쓴이 몫이다).
     */
    COMMENT_OWN_POST,

    // ── 달빛 한마디(기획 8장) ──
    /** 오늘의 질문 후보가 비어 있다(운영이 채워야 한다). */
    DAILY_QUESTION_NOT_READY,
    /** 한마디를 찾을 수 없다. */
    DAILY_ANSWER_NOT_FOUND,
    /** 아직 오늘의 한마디를 쓰지 않았다([내 한마디] 안내용). */
    DAILY_ANSWER_NOT_YET,
    /** 오늘 이미 썼다(하루 한 번). */
    DAILY_ANSWER_ALREADY,
    /** 한마디가 100자를 넘었다. */
    DAILY_ANSWER_TOO_LONG,
    /** 메인 이미지 키가 내 것이 아니다. */
    DAILY_ANSWER_IMAGE_KEY_INVALID,
    /** 내 한마디에 내가 좋아요(2026-10-11 사용자 결정 — 내 글엔 좋아요·댓글을 못 한다). */
    DAILY_ANSWER_SELF_LIKE,
    /** 내 한마디에 내가 1단계 댓글. 남의 댓글에 답글(A → B → A의 B)은 된다. */
    DAILY_ANSWER_SELF_COMMENT,

    // ── translate ──────────────────────────────────────
    TRANSLATE_QUOTA_EXCEEDED,
    TRANSLATE_TARGET_REQUIRED,

    // ── chat ───────────────────────────────────────────
    CHAT_SELF,
    CHAT_TARGET_BLOCKED,
    CHAT_REQUEST_PENDING,
    /** 거절당한 지 얼마 안 된 상대 — field에 남은 시간(시) 단위를 싣는다. */
    CHAT_REQUEST_REJECTED_COOLDOWN,
    /** 오늘의 무료 대화 신청(하루 3회)을 다 썼다 — 기획서 261111 4-3 [MSG NUM2]. 프라임은 걸리지 않는다. */
    CHAT_REQUEST_FREE_EXHAUSTED,
    CHAT_REQUEST_NOT_FOUND,
    CHAT_REQUEST_ALREADY_HANDLED,
    CHAT_ACCEPT_NOT_RECEIVER,
    CHAT_REJECT_NOT_RECEIVER,
    ROOM_ALREADY_ACTIVE,
    CHAT_ROOM_NOT_FOUND,
    CHAT_ROOM_CLOSED,
    CHAT_NOT_MEMBER,

    // ── friend ─────────────────────────────────────────
    FRIEND_SELF,
    FRIEND_TARGET_BLOCKED,
    FRIEND_ALREADY,
    FRIEND_NOT_YET,
    FRIEND_NOT_MINE,
    FRIEND_REQUEST_PENDING,
    FRIEND_REQUEST_ALREADY_ACCEPTED,
    FRIEND_REQUEST_NOT_FOUND,
    FRIEND_ACCEPT_NOT_RECEIVER,
    FRIEND_REJECT_NOT_RECEIVER,
    FRIEND_CANCEL_NOT_SENDER,
    FRIEND_LIMIT_EXCEEDED,
    FRIEND_TARGET_LIMIT_EXCEEDED,
    FRIEND_NO_TODAY_POST,

    // ── store ──────────────────────────────────────────
    STORE_PRODUCT_NOT_FOUND,
    STORE_PRODUCT_INVALID,
    STORE_BOOST_NONE,
    STORE_BOOST_ALREADY_ACTIVE,
    STORE_ALREADY_SUBSCRIBED,
    STORE_NOT_SUBSCRIBED,
    STORE_ALREADY_CANCELED,
    STORE_NOT_CANCELED,
    STORE_ALREADY_OWNED,
    STORE_RECEIPT_INVALID,
    STORE_PURCHASE_FAILED,

    // ── moderation ─────────────────────────────────────
    MODERATION_SELF,
    TARGET_BLOCKED_OR_REPORTED,

    // ── 최후 폴백 ───────────────────────────────────────
    CHAT_VOICE_KEY_REQUIRED,
    CHAT_VOICE_KEY_INVALID,
    CHAT_VOICE_TOO_LONG,
    /** 무료 음성 메시지 소진 — field에 무료 횟수를 싣는다. 이 값은 초기화되지 않는다. */
    CHAT_VOICE_QUOTA_EXCEEDED,
    /** 사진 key가 없거나 보낸 사람의 경로가 아니다. */
    CHAT_IMAGE_KEY_INVALID,
    VALIDATION_FAILED,
    NOT_FOUND,
    INTERNAL_ERROR
}
