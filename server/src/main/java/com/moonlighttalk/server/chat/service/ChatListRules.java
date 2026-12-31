package com.moonlighttalk.server.chat.service;

import com.moonlighttalk.server.chat.entity.ChatRequestEntity;
import com.moonlighttalk.server.chat.entity.ChatRoomSummary;

import java.time.LocalDateTime;
import java.util.Comparator;
import java.util.List;
import java.util.Set;

/**
 * [대화 목록]·[받은 신청]의 순서와 끊기(기획서 261228 6-1 · 6-2).
 *
 * <p>친구 두 목록({@code FriendListRules})과 같은 까닭으로 서버가 다 읽어 줄 세운 뒤 끊는다 —
 * [ON]은 DB가 모르고, 앱이 정렬하면 20개씩 받는 동안 순서를 알 수 없다.
 */
final class ChatListRules {

    static final int MAX_LIMIT = 100;

    private static final Comparator<LocalDateTime> LATEST_FIRST =
            Comparator.nullsLast(Comparator.reverseOrder());

    private ChatListRules() {
    }

    /** 안 읽은 메시지가 있는 방 &gt; 온라인 &gt; 최근 접속. 끝의 둘은 동점끼리 자리가 흔들리지 않게 한다. */
    static Comparator<ChatRoomSummary> rooms(Set<String> online) {
        return Comparator
                .comparing((ChatRoomSummary r) -> r.getUnreadCount() == 0)
                .thenComparing(r -> !online.contains(r.getPartnerId()))
                .thenComparing(ChatRoomSummary::getPartnerLastSeenAt, LATEST_FIRST)
                .thenComparing(ChatRoomSummary::getLastMessageAt, LATEST_FIRST)
                .thenComparing(ChatRoomSummary::getRoomId);
    }

    /**
     * 안 열어 본 신청 &gt; 온라인 &gt; 최근 접속.
     *
     * <p>그 앞에 <b>프라임 우선권</b>이 선다 — 프라임이 산 것은 "1일간 최상단"(기획서 9장)이다.
     * 하루가 지나면 무료 사용자와 같은 줄에 선다.
     */
    static Comparator<ChatRequestEntity> requests(Set<String> online, LocalDateTime now) {
        return Comparator
                .comparing((ChatRequestEntity r) ->
                        r.getPriorityUntil() == null || !r.getPriorityUntil().isAfter(now))
                .thenComparing(r -> r.getViewedAt() != null)
                .thenComparing(r -> !online.contains(r.getFromUser()))
                .thenComparing(ChatRequestEntity::getPartnerLastSeenAt, LATEST_FIRST)
                .thenComparing(ChatRequestEntity::getCreatedAt, LATEST_FIRST)
                .thenComparing(ChatRequestEntity::getId);
    }

    static <T> List<T> slice(List<T> all, int offset, int limit) {
        int from = Math.min(Math.max(offset, 0), all.size());
        int to = Math.min(from + Math.min(Math.max(limit, 1), MAX_LIMIT), all.size());
        return all.subList(from, to);
    }
}
