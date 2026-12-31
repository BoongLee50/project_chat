package com.moonlighttalk.server.chat.service;

import com.moonlighttalk.server.chat.entity.ChatRequestEntity;
import com.moonlighttalk.server.chat.entity.ChatRoomSummary;
import org.junit.jupiter.api.Test;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Set;
import java.util.stream.IntStream;
import java.util.stream.Stream;

import static org.junit.jupiter.api.Assertions.assertEquals;

/** 대화 목록 · 받은 신청의 순서와 20개씩(기획서 261228 6-1 · 6-2). */
class ChatListRulesTest {

    private static final LocalDateTime NOW = LocalDateTime.of(2026, 12, 31, 20, 0);

    private static ChatRoomSummary room(String id, int unread, Integer seenHoursAgo) {
        ChatRoomSummary r = new ChatRoomSummary();
        r.setRoomId(id);
        r.setPartnerId("u-" + id);
        r.setUnreadCount(unread);
        r.setPartnerLastSeenAt(seenHoursAgo == null ? null : NOW.minusHours(seenHoursAgo));
        return r;
    }

    private static ChatRequestEntity request(String id, boolean viewed, Integer seenHoursAgo,
                                             Integer priorityHoursLeft) {
        ChatRequestEntity r = new ChatRequestEntity();
        r.setId(id);
        r.setFromUser("u-" + id);
        r.setViewedAt(viewed ? NOW : null);
        r.setPartnerLastSeenAt(seenHoursAgo == null ? null : NOW.minusHours(seenHoursAgo));
        r.setPriorityUntil(priorityHoursLeft == null ? null : NOW.plusHours(priorityHoursLeft));
        return r;
    }

    @Test
    void 대화는_안읽음_온라인_최근접속_순이다() {
        List<String> order = Stream.of(
                        room("never", 0, null),
                        room("5h", 0, 5),
                        room("on", 0, 0),
                        room("2h", 0, 2),
                        room("new-off", 1, 9),
                        room("new-on", 7, 0))
                .sorted(ChatListRules.rooms(Set.of("u-on", "u-new-on")))
                .map(ChatRoomSummary::getRoomId).toList();
        assertEquals(List.of("new-on", "new-off", "on", "2h", "5h", "never"), order);
    }

    @Test
    void 접속까지_같으면_늦게_이야기한_방이_위다() {
        ChatRoomSummary old = room("a", 0, 3);
        old.setLastMessageAt(NOW.minusDays(2));
        ChatRoomSummary late = room("b", 0, 3);
        late.setLastMessageAt(NOW.minusDays(1));
        assertEquals(List.of("b", "a", "c"), Stream.of(old, room("c", 0, 3), late)
                .sorted(ChatListRules.rooms(Set.of())).map(ChatRoomSummary::getRoomId).toList());
    }

    @Test
    void 받은신청은_안열어봄_온라인_최근접속_순이고_프라임은_하루_동안_맨위다() {
        List<String> order = Stream.of(
                        request("seen-off", true, 8, null),
                        request("seen-on", true, 0, null),
                        request("new-off", false, 9, null),
                        request("new-on", false, 0, null),
                        request("prime-over", true, 7, -1),
                        request("prime", true, 30, 5))
                .sorted(ChatListRules.requests(Set.of("u-seen-on", "u-new-on"), NOW))
                .map(ChatRequestEntity::getId).toList();
        assertEquals(List.of("prime", "new-on", "new-off", "seen-on", "prime-over", "seen-off"), order);
    }

    @Test
    void 스무개씩_끊고_끝을_넘으면_비어_있다() {
        List<Integer> all = IntStream.range(0, 45).boxed().toList();
        assertEquals(all.subList(0, 20), ChatListRules.slice(all, 0, 20));
        assertEquals(all.subList(40, 45), ChatListRules.slice(all, 40, 20));
        assertEquals(List.of(), ChatListRules.slice(all, 60, 20));
        assertEquals(45, ChatListRules.slice(all, -3, 9999).size());
    }
}
