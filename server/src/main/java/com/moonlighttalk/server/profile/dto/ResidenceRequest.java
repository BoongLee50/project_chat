package com.moonlighttalk.server.profile.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;

/**
 * 거주 지역 수정({@code PUT /me/residence}) — 나라와 **세부 지역 코드 한 곳**(`KR01-01` 꼴, V35 — 3단계).
 * 코드는 그 나라의 것이어야 한다(앞 두 글자 = 나라).
 */
public record ResidenceRequest(
        @NotBlank @Pattern(regexp = "KR|JP") String country,
        @NotBlank @Pattern(regexp = "[A-Z]{2}\\d{2}-\\d{2}") String code
) {
}
