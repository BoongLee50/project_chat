package com.moonlighttalk.server.profile.dto;

import jakarta.validation.constraints.NotBlank;

import java.time.LocalDate;

/**
 * 프로필 생성(온보딩 완료).
 *
 * <p>나이는 <b>{@code birthDate}(연·월·일, V33)</b>로 받는다 — 온보딩 STEP 2가 날짜를 받는다(그래픽 소스 2026-11-21).
 * 옛 앱이 보내는 {@code birthYear}만 있는 요청도 받는다(둘 다 없으면 400). 날짜가 오면 해는 거기서 뽑는다.
 *
 * <p>약관 동의(V34, 2026-11-28) — 로그인 다음 [약관 동의] 화면의 세 칸. 필수 둘은 앱이 동의해야 넘겨 주므로
 * {@code true}면 그 시각을 남긴다. 옛 앱처럼 안 보내면(null) 남기지 않는다 — 막지는 않는다(개발 중 옛 빌드).
 */
public record CreateProfileRequest(
        @NotBlank String nickname,
        Integer birthYear,
        LocalDate birthDate,
        @NotBlank String gender,   // MALE | FEMALE
        @NotBlank String country,  // KR | JP
        Boolean termsAgreed,       // 이용약관(필수)
        Boolean privacyAgreed,     // 개인정보 수집·이용(필수)
        Boolean marketingAgreed    // 광고성 정보 수신(선택)
) {
}
