package com.moonlighttalk.server.profile.dto;

/**
 * 닉네임 중복 체크 응답. {@code reason}은 못 쓸 때의 이유(ErrorCode 이름 — NICKNAME_FORMAT · NICKNAME_DUPLICATE ·
 * NICKNAME_INVALID, 쓸 수 있으면 null). 2026-11-28 추가 — 옛 앱은 {@code available}만 본다.
 */
public record NicknameCheckResponse(boolean available, String reason) {
}
