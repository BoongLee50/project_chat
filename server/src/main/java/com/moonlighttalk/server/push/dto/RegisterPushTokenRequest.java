package com.moonlighttalk.server.push.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

/** 푸시 토큰 등록. {@code lang}은 기기 언어(ko · ja) — 푸시 글을 어느 말로 보낼지. */
public record RegisterPushTokenRequest(
        @NotBlank @Size(max = 512) @Pattern(regexp = "[\\x21-\\x7E]+") String token,
        @NotBlank @Pattern(regexp = "ANDROID|IOS") String platform,
        @NotBlank @Pattern(regexp = "ko|ja") String lang) {
}
