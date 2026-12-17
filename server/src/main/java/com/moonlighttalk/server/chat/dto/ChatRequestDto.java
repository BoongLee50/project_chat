package com.moonlighttalk.server.chat.dto;

import java.time.LocalDateTime;

/** 대화 신청(받은/보낸 목록 공용). status: PENDING|ACCEPTED|REJECTED|BLOCKED */
public record ChatRequestDto(
        String id,
        String fromUserId,
        String toUserId,
        String message,
        String status,
        String partnerNickname,
        Integer partnerAge,
        String partnerCountry,
        String partnerPhotoUrl,
        LocalDateTime createdAt,
        boolean partnerOnline,
        /// 받는 사람이 이 신청을 열어 봤는가(V26). false면 셀에 미확인 표시(`N`)가 붙는다.
        boolean viewed,
        /// [대화 요청 수락] 팝업(기획서 261215 4-3)의 얼굴 그림·지역 줄에 쓴다. 둘 다 없을 수 있다.
        String partnerGender,
        /// 활동 지역 코드 1개 — 문구("한국, 서울")는 클라가 만든다.
        String partnerRegion
) {
}
