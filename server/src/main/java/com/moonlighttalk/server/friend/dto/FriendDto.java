package com.moonlighttalk.server.friend.dto;

import java.time.LocalDateTime;

/**
 * 친구 목록 한 명. {@code roomId}는 수락 시 만들어진 상시 대화방(운영시간 밖에도 유지).
 *
 * @param region      활동 지역 <b>코드</b> 1개. 도시 이름 문구는 클라가 만든다
 * @param lastSeenAt  마지막 접속. {@code online}이 false일 때 `1시간 전 접속`을 그리는 재료다
 * @param pinned      <b>내가</b> 목록 상단에 고정했는가(V27 — 핀마크)
 * @param unseen      N마크 — 새 친구이거나 오늘 포스트가 바뀌었는데 <b>내가</b> 아직 안 봤는가(V40).
 *                    고정한 친구에게도 켜진다(앱이 핀 자리에 N을 그린다)
 * @param pinnedAt    고정한 시각. 고정끼리는 "최신순"(늦게 고정한 것이 위) — 서버 정렬의 기준이다
 */
public record FriendDto(
        String friendshipId,
        String userId,
        String nickname,
        Integer age,
        String gender,
        String country,
        String intro,
        String photoUrl,
        String roomId,
        boolean online,
        String region,
        LocalDateTime lastSeenAt,
        LocalDateTime acceptedAt,
        boolean pinned,
        boolean unseen,
        LocalDateTime pinnedAt
) {
}
