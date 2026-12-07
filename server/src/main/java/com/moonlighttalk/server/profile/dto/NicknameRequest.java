package com.moonlighttalk.server.profile.dto;

import jakarta.validation.constraints.NotBlank;

/** 닉네임 변경({@code PUT /me/nickname}) — 검사는 {@code NicknameValidator}(가입과 같은 규칙). */
public record NicknameRequest(@NotBlank String nickname) {
}
