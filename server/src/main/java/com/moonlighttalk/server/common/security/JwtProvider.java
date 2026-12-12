package com.moonlighttalk.server.common.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.time.Instant;
import java.util.Date;

/** REST 인터셉터와 WebSocket AUTH 패킷 처리에서 공용으로 사용(05 문서 §11). */
@Component
public class JwtProvider {

    private static final String CLAIM_TYPE = "type";
    private static final String TYPE_ACCESS = "access";
    private static final String TYPE_REFRESH = "refresh";
    /** 로그인 세션 ID(V37 users.login_session_id) — 한 계정 한 기기. 옛 토큰에는 없다. */
    private static final String CLAIM_SID = "sid";

    private final SecretKey key;
    private final Duration accessTokenTtl;
    private final Duration refreshTokenTtl;

    public JwtProvider(
            @Value("${app.jwt.secret}") String secret,
            @Value("${app.jwt.access-token-ttl-minutes:60}") long accessTokenTtlMinutes,
            @Value("${app.jwt.refresh-token-ttl-days:30}") long refreshTokenTtlDays
    ) {
        if (secret == null || secret.isBlank()) {
            throw new IllegalStateException("app.jwt.secret 설정이 비어 있습니다.");
        }
        this.key = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
        this.accessTokenTtl = Duration.ofMinutes(accessTokenTtlMinutes);
        this.refreshTokenTtl = Duration.ofDays(refreshTokenTtlDays);
    }

    public String issueAccessToken(String userId) {
        return issueAccessToken(userId, null);
    }

    public String issueRefreshToken(String userId) {
        return issueRefreshToken(userId, null);
    }

    /** {@code sid} = 로그인 세션 ID. 요청마다 {@code LoginSessionService}가 지금 세션과 맞는지 본다. */
    public String issueAccessToken(String userId, String sid) {
        return issueToken(userId, TYPE_ACCESS, accessTokenTtl, sid);
    }

    public String issueRefreshToken(String userId, String sid) {
        return issueToken(userId, TYPE_REFRESH, refreshTokenTtl, sid);
    }

    private String issueToken(String userId, String type, Duration ttl, String sid) {
        Instant now = Instant.now();
        var builder = Jwts.builder()
                .subject(userId)
                .claim(CLAIM_TYPE, type);
        if (sid != null) {
            builder.claim(CLAIM_SID, sid);
        }
        return builder
                .issuedAt(Date.from(now))
                .expiration(Date.from(now.plus(ttl)))
                .signWith(key)
                .compact();
    }

    /** 서명·만료 검증 후 subject(userId) 반환. 실패 시 JwtException 계열 RuntimeException 발생. */
    public String parseUserId(String token) {
        return parseClaims(token).getSubject();
    }

    /** 서명·만료를 검증하고 (userId, sid)를 꺼낸다. sid는 옛 토큰이면 null. */
    public TokenClaims parse(String token) {
        Claims c = parseClaims(token);
        return new TokenClaims(c.getSubject(), c.get(CLAIM_SID, String.class),
                TYPE_REFRESH.equals(c.get(CLAIM_TYPE, String.class)));
    }

    public record TokenClaims(String userId, String sid, boolean refresh) {
    }

    public boolean isRefreshToken(String token) {
        return TYPE_REFRESH.equals(parseClaims(token).get(CLAIM_TYPE, String.class));
    }

    private Claims parseClaims(String token) {
        return Jwts.parser()
                .verifyWith(key)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }
}
