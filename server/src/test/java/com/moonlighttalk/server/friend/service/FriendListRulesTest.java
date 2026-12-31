package com.moonlighttalk.server.friend.service;

import com.moonlighttalk.server.friend.dto.FriendDto;
import com.moonlighttalk.server.friend.entity.Friendship;
import org.junit.jupiter.api.Test;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Set;
import java.util.stream.IntStream;
import java.util.stream.Stream;

import static org.junit.jupiter.api.Assertions.*;

/** 두 친구 목록의 N · 순서 · 20개씩(기획서 261228 7-1 · 7-2). */
class FriendListRulesTest {

    private static final LocalDateTime NOW = LocalDateTime.of(2026, 12, 31, 20, 0);

    private static FriendDto friend(String id, Integer pinnedMinutesAgo, boolean unseen,
                                     boolean online, Integer seenHoursAgo) {
        LocalDateTime pinned = pinnedMinutesAgo == null ? null : NOW.minusMinutes(pinnedMinutesAgo);
        return new FriendDto(id, id, id, null, null, null, null, null, null, online, null,
                seenHoursAgo == null ? null : NOW.minusHours(seenHoursAgo),
                NOW, pinned != null, unseen, pinned);
    }

    private static Friendship request(String id, boolean viewed, Integer seenHoursAgo) {
        Friendship f = new Friendship();
        f.setId(id);
        f.setRequesterId("u-" + id);
        f.setViewedAt(viewed ? NOW : null);
        f.setPartnerLastSeenAt(seenHoursAgo == null ? null : NOW.minusHours(seenHoursAgo));
        return f;
    }

    @Test
    void N은_새_친구이거나_본_뒤에_포스트가_바뀐_친구다() {
        assertTrue(FriendListRules.unseen(null, null));
        assertTrue(FriendListRules.unseen(NOW, NOW.plusSeconds(1)));
        assertFalse(FriendListRules.unseen(NOW, NOW.minusSeconds(1)));
        assertFalse(FriendListRules.unseen(NOW, null));
    }

    @Test
    void 친구는_고정_N_온라인_최근접속_순이다() {
        List<String> order = Stream.of(
                        friend("never", null, false, false, null),
                        friend("5h", null, false, false, 5),
                        friend("2h", null, false, false, 2),
                        friend("on", null, false, true, 0),
                        friend("new-off", null, true, false, 9),
                        friend("new-on", null, true, true, 0),
                        friend("pin-old", 60, true, true, 0),
                        friend("pin-late", 5, false, false, 90))
                .sorted(FriendListRules.FRIENDS).map(FriendDto::friendshipId).toList();
        // 고정한 친구에게 N이 켜져도 고정끼리의 자리는 바뀌지 않는다.
        assertEquals(List.of("pin-late", "pin-old", "new-on", "new-off", "on", "2h", "5h", "never"), order);
    }

    @Test
    void 신청은_N_온라인_최근접속_순이다() {
        List<String> order = Stream.of(
                        request("seen-off", true, 1),
                        request("seen-on", true, 3),
                        request("new-never", false, null),
                        request("new-off", false, 30),
                        request("new-on", false, 3))
                .sorted(FriendListRules.requests(Set.of("u-seen-on", "u-new-on")))
                .map(Friendship::getId).toList();
        assertEquals(List.of("new-on", "new-off", "new-never", "seen-on", "seen-off"), order);
    }

    @Test
    void 끊어_주고_범위를_벗어나도_터지지_않는다() {
        List<Integer> all = IntStream.range(0, 45).boxed().toList();
        assertEquals(20, FriendListRules.slice(all, 0, 20).size());
        assertEquals(List.of(40, 41, 42, 43, 44), FriendListRules.slice(all, 40, 20));
        assertTrue(FriendListRules.slice(all, 45, 20).isEmpty());
        assertTrue(FriendListRules.slice(all, 999, 20).isEmpty());
        assertEquals(1, FriendListRules.slice(all, -3, 0).size());
        assertEquals(45, FriendListRules.slice(all, 0, 100_000).size());
    }
}
