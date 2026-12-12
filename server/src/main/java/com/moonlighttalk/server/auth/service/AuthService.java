package com.moonlighttalk.server.auth.service;

import com.moonlighttalk.server.auth.dto.AuthResponse;
import com.moonlighttalk.server.auth.dto.TokenPairResponse;
import com.moonlighttalk.server.auth.dto.UserSummary;
import com.moonlighttalk.server.auth.entity.User;
import com.moonlighttalk.server.auth.mapper.UserMapper;
import com.moonlighttalk.server.auth.social.SocialAuthProvider;
import com.moonlighttalk.server.auth.social.SocialAuthProviderRegistry;
import com.moonlighttalk.server.auth.social.SocialProvider;
import com.moonlighttalk.server.auth.social.SocialUserInfo;
import com.moonlighttalk.server.common.exception.ApiException;
import com.moonlighttalk.server.common.exception.UnauthorizedException;
import com.moonlighttalk.server.common.response.ErrorCode;
import com.moonlighttalk.server.common.security.JwtProvider;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Slf4j
@Service
public class AuthService {

    private final UserMapper userMapper;
    private final SocialAuthProviderRegistry socialAuthProviderRegistry;
    private final JwtProvider jwtProvider;
    private final LoginSessionService loginSessions;

    public AuthService(UserMapper userMapper,
                        SocialAuthProviderRegistry socialAuthProviderRegistry,
                        JwtProvider jwtProvider,
                        LoginSessionService loginSessions) {
        this.userMapper = userMapper;
        this.socialAuthProviderRegistry = socialAuthProviderRegistry;
        this.jwtProvider = jwtProvider;
        this.loginSessions = loginSessions;
    }

    @Transactional
    public AuthResponse socialLogin(SocialProvider provider, String providerToken) {
        SocialAuthProvider authProvider = socialAuthProviderRegistry.find(provider)
                .orElseThrow(() -> new ApiException(ErrorCode.PROVIDER_DISABLED, HttpStatus.CONFLICT,
                        provider + " 로그인은 현재 비활성화되어 있습니다."));

        SocialUserInfo socialUserInfo;
        try {
            socialUserInfo = authProvider.verify(providerToken);
        } catch (ApiException e) {
            throw e;
        } catch (RuntimeException e) {
            // 위조·만료·다른 앱의 토큰, 공급자 쪽 401 — 모두 **로그인 실패(401)**다. 예전엔 500으로 새 나갔다(2026-11-15).
            // 이유는 서버 로그에만 남기고 앱에는 알리지 않는다(어느 검사에서 걸렸는지가 공격자에게 힌트가 된다).
            log.warn("{} 소셜 토큰 검증 실패: {}", provider, e.toString());
            throw new UnauthorizedException("소셜 로그인 확인에 실패했어요.");
        }

        User user = userMapper.findByProvider(provider.name(), socialUserInfo.providerUid());
        boolean isNew = (user == null);
        if (isNew) {
            user = new User();
            user.setId(UUID.randomUUID().toString());
            user.setProvider(provider.name());
            user.setProviderUid(socialUserInfo.providerUid());
            user.setStatus("ACTIVE");
            user.setPremium(false);
            userMapper.insert(user);
        }

        if (user.isBanned()) {
            return new AuthResponse("BANNED", null, null, new UserSummary(user.getId(), user.getNickname()));
        }

        String status = isNew ? "NEW" : (user.isProfileComplete() ? "ACTIVE" : "PROFILE_REQUIRED");
        // 한 계정 한 기기 — 새 세션을 열면 같은 계정의 다른 기기는 끊긴다(LoginSessionService).
        String sid = loginSessions.startNewSession(user.getId());
        String accessToken = jwtProvider.issueAccessToken(user.getId(), sid);
        String refreshToken = jwtProvider.issueRefreshToken(user.getId(), sid);
        return new AuthResponse(status, accessToken, refreshToken, new UserSummary(user.getId(), user.getNickname()));
    }

    public TokenPairResponse refresh(String refreshToken) {
        String userId;
        String sid;
        try {
            JwtProvider.TokenClaims claims = jwtProvider.parse(refreshToken);
            if (!claims.refresh()) {
                throw new UnauthorizedException("refreshToken이 아닙니다.");
            }
            userId = claims.userId();
            sid = claims.sid();
        } catch (UnauthorizedException e) {
            throw e;
        } catch (RuntimeException e) {
            throw new UnauthorizedException("유효하지 않은 refreshToken 입니다.");
        }

        User user = userMapper.findById(userId);
        if (user == null || user.isBanned()) {
            throw new UnauthorizedException("사용할 수 없는 계정입니다.");
        }

        // 다른 기기가 로그인했으면 갱신도 막는다(SESSION_REPLACED) — 같은 세션 ID로만 다시 발급.
        loginSessions.check(userId, sid);
        return new TokenPairResponse(
                jwtProvider.issueAccessToken(userId, sid),
                jwtProvider.issueRefreshToken(userId, sid)
        );
    }
}
