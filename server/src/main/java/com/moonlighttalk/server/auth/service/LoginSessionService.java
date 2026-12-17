package com.moonlighttalk.server.auth.service;

import com.moonlighttalk.server.auth.mapper.UserMapper;
import com.moonlighttalk.server.chat.socket.Opcodes;
import com.moonlighttalk.server.chat.socket.Packet;
import com.moonlighttalk.server.chat.socket.SocketRegistry;
import com.moonlighttalk.server.common.exception.ApiException;
import com.moonlighttalk.server.common.response.ErrorCode;
import com.moonlighttalk.server.push.mapper.PushTokenMapper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.socket.CloseStatus;

import java.util.Map;
import java.util.Objects;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

/**
 * <b>한 계정 한 기기</b>(기획서 261207 2-2, 2026-12-12 재저장):
 * "동일 계정으로 다른 기기 또는 환경에서 로그인 하는 경우 기존 로그인 세션을 종료하고 신규 로그인 세션을 유지."
 *
 * <p>로그인할 때마다 새 세션 ID를 {@code users.login_session_id}(V37)에 적고 토큰(JWT {@code sid})에 넣는다.
 * REST 요청({@code JwtAuthInterceptor}) · 토큰 갱신 · 소켓 인증 때 토큰의 sid가 지금 것과 다르면
 * {@link ErrorCode#SESSION_REPLACED}(401). 새 로그인 순간 옛 기기의 소켓은 {@code SESSION_REPLACED} 패킷을 받고
 * close 4001로 닫힌다 — 옛 기기는 바로 알 수 있다.
 *
 * <p>요청마다 DB를 읽지 않으려고 지금 세션을 메모리에 들고 있다(서버 한 대 전제 — {@code SocketRegistry}와 같다).
 * 서버가 여러 대가 되면 Redis로 옮겨야 한다(로그인한 서버만 캐시가 바뀐다).
 *
 * <p>sid가 없는 <b>옛 토큰</b>(이 기능 전에 받은 것)은 일반 401 — 앱이 갱신에 실패하고 다시 로그인한다.
 * 목 로그인도 똑같이 적용된다(테스트 서버 APK는 기기마다 다른 목 계정이라 서로 안 부딪힌다).
 */
@Slf4j
@Service
public class LoginSessionService {

    /** WebSocket close 코드(4000~4999는 앱이 정해 쓰는 범위). 4001 = 다른 기기에서 로그인. */
    public static final CloseStatus CLOSE_REPLACED = new CloseStatus(4001, "SESSION_REPLACED");

    private final UserMapper userMapper;
    private final SocketRegistry socketRegistry;
    private final PushTokenMapper pushTokens;
    private final boolean enabled;
    private final Map<String, String> current = new ConcurrentHashMap<>();

    public LoginSessionService(UserMapper userMapper, SocketRegistry socketRegistry,
                               PushTokenMapper pushTokens,
                               @Value("${app.auth.single-session.enabled:true}") boolean enabled) {
        this.userMapper = userMapper;
        this.socketRegistry = socketRegistry;
        this.pushTokens = pushTokens;
        this.enabled = enabled;
    }

    /** 새 로그인 — 새 세션을 열고 이 계정의 다른 연결을 모두 끊는다. 반환값을 토큰 sid에 넣는다. */
    public String startNewSession(String userId) {
        String sid = UUID.randomUUID().toString();
        userMapper.updateLoginSessionId(userId, sid);
        current.put(userId, sid);
        if (enabled) {
            // 옛 기기에 푸시가 가지 않게 — 새 기기는 들어오면서 자기 토큰을 등록한다.
            pushTokens.deleteByUser(userId);
            socketRegistry.closeAll(userId,
                    Packet.of(Opcodes.SESSION_REPLACED, Map.of("code", ErrorCode.SESSION_REPLACED.name())),
                    CLOSE_REPLACED);
        }
        return sid;
    }

    /**
     * 토큰의 sid가 지금 세션인지 본다. 아니면 던진다.
     * 다른 기기가 로그인한 것이면 {@link ErrorCode#SESSION_REPLACED}, sid가 없는 옛 토큰이면 일반 401.
     */
    public void check(String userId, String sid) {
        if (!enabled) return;
        String now = current.computeIfAbsent(userId, id -> {
            String fromDb = userMapper.findLoginSessionId(id);
            return fromDb == null ? "" : fromDb;   // computeIfAbsent는 null을 못 담는다 — 빈 문자열 = 없음
        });
        if (sid == null) {
            throw new ApiException(ErrorCode.UNAUTHORIZED, HttpStatus.UNAUTHORIZED, "다시 로그인해 주세요.");
        }
        if (!Objects.equals(sid, now)) {
            throw new ApiException(ErrorCode.SESSION_REPLACED, HttpStatus.UNAUTHORIZED,
                    "다른 기기에서 로그인하여 접속이 종료되었습니다.");
        }
    }
}
