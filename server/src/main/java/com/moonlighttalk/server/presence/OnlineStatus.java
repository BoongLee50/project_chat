package com.moonlighttalk.server.presence;

import com.moonlighttalk.server.auth.mapper.UserMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.Collection;
import java.util.HashSet;
import java.util.Set;

/**
 * 화면의 <b>[ON] 표시</b> — 앱 전체가 이 판정 하나를 쓴다(기획서 261228 4-1 · 6-1 · 7-1 · 7-2).
 *
 * <p><b>지금 접속 중</b>(프레즌스 60초)이거나 <b>마지막 활동이 최근 N시간 안</b>
 * (users.last_seen_at, 기본 1시간)이면 켠다. 화면마다 따로 재면 같은 사람이 가든에서는 [ON]인데
 * 대화 목록에서는 "10분 전"이 된다.
 *
 * <p>🚨 "지금 소켓이 살아 있는가"를 묻는 곳(푸시를 보낼지 등)은 이것이 아니라
 * {@link PresenceService#isOnline}을 쓴다 — 여기는 앱을 닫은 지 50분 된 사람도 켜져 있다.
 */
@Service
public class OnlineStatus {

    private final PresenceService presenceService;
    private final UserMapper userMapper;
    private final long recentHours;

    public OnlineStatus(PresenceService presenceService,
                         UserMapper userMapper,
                         @Value("${app.presence.online-recent-hours:1}") long recentHours) {
        this.presenceService = presenceService;
        this.userMapper = userMapper;
        this.recentHours = recentHours;
    }

    /** 마지막 활동 시각을 이미 읽어 온 곳에서. */
    public boolean isOn(String userId, LocalDateTime lastSeenAt) {
        return presenceService.isOnline(userId)
                || (lastSeenAt != null && lastSeenAt.isAfter(since()));
    }

    /** 한 사람만 볼 때. 목록이면 {@link #among}(사람마다 묻지 않는다). */
    public boolean isOn(String userId) {
        return among(Set.of(userId)).contains(userId);
    }

    /** 이 사람들 가운데 [ON]인 사람들. 몇 명이든 질의는 한 번이다. */
    public Set<String> among(Collection<String> userIds) {
        Set<String> ids = new HashSet<>(userIds);
        if (ids.isEmpty()) return Set.of();
        Set<String> on = new HashSet<>(userMapper.findIdsSeenSince(ids, since()));
        for (String id : ids) {
            if (presenceService.isOnline(id)) on.add(id);
        }
        return on;
    }

    /** last_seen_at은 {@link LastSeenService}가 서버 시계로 쓰므로 같은 시계로 잰다. */
    private LocalDateTime since() {
        return LocalDateTime.now().minusHours(recentHours);
    }
}
