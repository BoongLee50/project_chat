package com.moonlighttalk.server.friend.service;

import com.moonlighttalk.server.friend.dto.FriendDto;
import com.moonlighttalk.server.friend.entity.Friendship;

import java.time.LocalDateTime;
import java.util.Comparator;
import java.util.List;
import java.util.Set;

/**
 * 두 친구 목록의 N마크 · 순서 · 끊기(기획서 261228 7-1 · 7-2).
 *
 * <p>DB가 정렬하지 못한다 — [ON]은 프레즌스가 알아서({@code OnlineStatus}). 앱이 정렬하게 두면
 * 20개씩 끊어 받는 동안 순서를 알 수 없다. 그래서 서버가 다 읽어 줄 세운 뒤 끊는다(친구는 100명까지다).
 */
final class FriendListRules {

    static final int MAX_LIMIT = 100;

    private static final Comparator<LocalDateTime> LATEST_FIRST =
            Comparator.nullsLast(Comparator.reverseOrder());

    private FriendListRules() {
    }

    /**
     * 이 친구에게 안 본 소식이 있는가.
     *
     * @param seenAt        내가 [친구 포스트 정보]를 마지막으로 연 시각. null이면 새 친구다
     * @param postUpdatedAt 친구의 <b>오늘</b> 포스트가 마지막으로 바뀐 시각(없으면 null)
     */
    static boolean unseen(LocalDateTime seenAt, LocalDateTime postUpdatedAt) {
        return seenAt == null || (postUpdatedAt != null && postUpdatedAt.isAfter(seenAt));
    }

    /**
     * 상단 고정 &gt; N &gt; 온라인 &gt; 최근 접속. 고정끼리는 늦게 고정한 것이 위다.
     *
     * <p>고정한 친구에게 N이 켜져도 <b>자리는 그대로</b>다(사용자 2026-12-31) — 고정 시각이 먼저 갈린다.
     * 끝의 friendshipId는 끊어 받는 사이 동점끼리 자리가 바뀌지 않게 한다.
     */
    static final Comparator<FriendDto> FRIENDS = Comparator
            .comparing(FriendDto::pinnedAt, LATEST_FIRST)
            .thenComparing(f -> !f.unseen())
            .thenComparing(f -> !f.online())
            .thenComparing(FriendDto::lastSeenAt, LATEST_FIRST)
            .thenComparing(FriendDto::friendshipId);

    /** N(안 열어 본 신청) &gt; 온라인 &gt; 최근 접속. */
    static Comparator<Friendship> requests(Set<String> online) {
        return Comparator
                .comparing((Friendship f) -> f.getViewedAt() != null)
                .thenComparing(f -> !online.contains(f.getRequesterId()))
                .thenComparing(Friendship::getPartnerLastSeenAt, LATEST_FIRST)
                .thenComparing(Friendship::getId);
    }

    static <T> List<T> slice(List<T> all, int offset, int limit) {
        int from = Math.min(Math.max(offset, 0), all.size());
        int to = Math.min(from + Math.min(Math.max(limit, 1), MAX_LIMIT), all.size());
        return all.subList(from, to);
    }
}
