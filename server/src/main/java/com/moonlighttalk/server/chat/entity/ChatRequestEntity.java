package com.moonlighttalk.server.chat.entity;

import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

/** 대화 신청(기획서 4-3). 수락 전에는 방이 없고 신청만 존재한다. */
@Getter
@Setter
public class ChatRequestEntity {
    private String id;
    private String fromUser;
    private String toUser;
    private String message;
    private String status;    // PENDING | ACCEPTED | REJECTED | BLOCKED
    private int lunaCost;
    private LocalDateTime createdAt;
    /**
     * 이 시각까지 상대의 받은 신청 목록 최상단(프라임, V22). null이면 우선권 없음.
     *
     * <p>"지금 프라임인가"가 아니라 <b>신청한 그때 샀는가</b>를 남긴다 —
     * 구독이 끝났다고 옛 신청들이 한꺼번에 아래로 떨어지면 안 된다.
     */
    private LocalDateTime priorityUntil;
    /**
     * 받는 사람이 이 신청을 **처음 열어 본 시각**(V26). null이면 아직 안 열어 봤다 —
     * [받은 신청] 셀의 미확인 표시(`N`)가 이 값을 본다.
     */
    private LocalDateTime viewedAt;
    // 목록 표시용(조인)
    private String partnerNickname;
    private Integer partnerBirthYear;
    private String partnerCountry;
    private String partnerPhotoKey;
    private String partnerGender;
    private String partnerRegion;
    /** 보낸 사람의 마지막 접속 — 목록 순서(기획서 261228 6-2). */
    private LocalDateTime partnerLastSeenAt;
}
