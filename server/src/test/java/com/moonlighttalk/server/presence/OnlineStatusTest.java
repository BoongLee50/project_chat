package com.moonlighttalk.server.presence;

import com.moonlighttalk.server.auth.mapper.UserMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Set;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/** [ON] = 지금 접속 중 또는 최근 1시간 안에 활동(기획서 261228). */
class OnlineStatusTest {

    private final PresenceService presence = mock(PresenceService.class);
    private final UserMapper users = mock(UserMapper.class);
    private OnlineStatus status;

    @BeforeEach
    void setUp() {
        status = new OnlineStatus(presence, users, 1);
    }

    @Test
    void 한_시간_안에_활동했으면_켠다() {
        assertTrue(status.isOn("a", LocalDateTime.now().minusMinutes(59)));
        assertFalse(status.isOn("a", LocalDateTime.now().minusMinutes(61)));
        assertFalse(status.isOn("a", null));
    }

    @Test
    void 지금_접속_중이면_기록이_없어도_켠다() {
        when(presence.isOnline("a")).thenReturn(true);
        assertTrue(status.isOn("a", null));
    }

    @Test
    void 목록은_한_번만_묻고_두_조건을_합친다() {
        when(presence.isOnline("now")).thenReturn(true);
        when(users.findIdsSeenSince(anyCollection(), any())).thenReturn(List.of("recent"));

        assertEquals(Set.of("now", "recent"),
                status.among(List.of("now", "recent", "gone", "gone")));

        ArgumentCaptor<LocalDateTime> since = ArgumentCaptor.forClass(LocalDateTime.class);
        verify(users, times(1)).findIdsSeenSince(anyCollection(), since.capture());
        assertTrue(since.getValue().isBefore(LocalDateTime.now().minusMinutes(59)));
        assertTrue(since.getValue().isAfter(LocalDateTime.now().minusMinutes(61)));
    }

    @Test
    void 빈_목록이면_묻지_않는다() {
        assertTrue(status.among(List.of()).isEmpty());
        verifyNoInteractions(users);
    }
}
