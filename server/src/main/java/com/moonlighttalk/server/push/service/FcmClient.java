package com.moonlighttalk.server.push.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import io.jsonwebtoken.Jwts;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientResponseException;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.KeyFactory;
import java.security.PrivateKey;
import java.security.spec.PKCS8EncodedKeySpec;
import java.time.Instant;
import java.util.Base64;
import java.util.Date;
import java.util.Map;

/**
 * FCM HTTP v1 발송기 — 안드로이드·iOS 모두 여기 하나로 보낸다(iOS는 FCM이 APNs로 넘긴다). <b>무료</b>다.
 *
 * <p>firebase-admin SDK는 쓰지 않는다 — 필요한 것은 요청 두 개(토큰 받기 · 보내기)뿐인데 딸려 오는 것이 크다.
 *
 * <p>🔐 서비스 계정 키(JSON)는 <b>파일 경로로만</b> 받는다({@code app.push.fcm.credentials-file}).
 * 파일이 없으면 푸시만 꺼진다 — 서버는 그대로 뜬다(로컬·키 받기 전).
 */
@Slf4j
@Component
public class FcmClient {

    /** 보낸 결과. {@link #GONE}이면 그 토큰은 죽었다(앱 삭제·토큰 교체) — 지운다. */
    public enum Result { SENT, GONE, FAILED }

    private static final String SCOPE = "https://www.googleapis.com/auth/firebase.messaging";

    private record Credentials(String projectId, String clientEmail, PrivateKey key, String tokenUri) {
    }

    private final ObjectMapper objectMapper;
    private final String baseUrl;
    private final RestClient rest;
    private final Credentials credentials;

    private String accessToken;
    private Instant accessTokenExpiresAt = Instant.EPOCH;

    public FcmClient(ObjectMapper objectMapper,
                     @Value("${app.push.fcm.credentials-file:}") String credentialsFile,
                     @Value("${app.push.fcm.base-url:https://fcm.googleapis.com}") String baseUrl) {
        this.objectMapper = objectMapper;
        this.baseUrl = baseUrl;
        SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(5_000);
        factory.setReadTimeout(10_000);
        this.rest = RestClient.builder().requestFactory(factory).build();
        this.credentials = load(credentialsFile);
    }

    public boolean enabled() {
        return credentials != null;
    }

    /** 메시지 하나를 보낸다. {@code message}는 FCM v1의 {@code message} 객체 그대로다. */
    public Result send(Map<String, Object> message) {
        if (credentials == null) return Result.FAILED;
        try {
            rest.post()
                    .uri(baseUrl + "/v1/projects/{project}/messages:send", credentials.projectId())
                    .headers(h -> h.setBearerAuth(accessToken()))
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(objectMapper.writeValueAsBytes(Map.of("message", message)))  // 길이가 적힌 본문(조각 전송 아님)
                    .retrieve()
                    .toBodilessEntity();
            return Result.SENT;
        } catch (RestClientResponseException e) {
            String code = errorCode(e.getResponseBodyAsString());
            // UNREGISTERED = 앱이 지워졌거나 토큰이 바뀌었다. 그 밖(설정·할당량 오류)은 토큰을 지우면 안 된다.
            if ("UNREGISTERED".equals(code)) return Result.GONE;
            log.warn("[푸시] FCM 거절 {} {}", e.getStatusCode().value(), code);
            return Result.FAILED;
        } catch (RuntimeException | IOException e) {
            log.warn("[푸시] FCM 전송 실패: {}", e.toString());
            return Result.FAILED;
        }
    }

    /** 구글 OAuth 접근 토큰(1시간짜리) — 끝나기 1분 전까지 다시 쓴다. */
    private synchronized String accessToken() {
        Instant now = Instant.now();
        if (now.isBefore(accessTokenExpiresAt.minusSeconds(60))) return accessToken;

        String assertion = Jwts.builder()
                .issuer(credentials.clientEmail())
                .claim("scope", SCOPE)
                .claim("aud", credentials.tokenUri())
                .issuedAt(Date.from(now))
                .expiration(Date.from(now.plusSeconds(3600)))
                .signWith(credentials.key(), Jwts.SIG.RS256)
                .compact();
        LinkedMultiValueMap<String, String> form = new LinkedMultiValueMap<>();
        form.add("grant_type", "urn:ietf:params:oauth:grant-type:jwt-bearer");
        form.add("assertion", assertion);

        JsonNode body = rest.post()
                .uri(credentials.tokenUri())
                .contentType(MediaType.APPLICATION_FORM_URLENCODED)
                .body(form)
                .retrieve()
                .body(JsonNode.class);
        if (body == null || !body.hasNonNull("access_token")) {
            throw new IllegalStateException("구글 접근 토큰 응답이 비었다");
        }
        accessToken = body.get("access_token").asText();
        accessTokenExpiresAt = now.plusSeconds(body.path("expires_in").asLong(3600));
        return accessToken;
    }

    private String errorCode(String body) {
        try {
            JsonNode error = objectMapper.readTree(body).path("error");
            for (JsonNode detail : error.path("details")) {
                if (detail.hasNonNull("errorCode")) return detail.get("errorCode").asText();
            }
            return error.path("status").asText("UNKNOWN");
        } catch (IOException e) {
            return "UNKNOWN";
        }
    }

    private Credentials load(String file) {
        if (file == null || file.isBlank() || !Files.isRegularFile(Path.of(file))) {
            log.info("[푸시] FCM 키가 없어 푸시를 끈다");
            return null;
        }
        try {
            JsonNode json = objectMapper.readTree(Files.readString(Path.of(file)));
            String pem = json.path("private_key").asText()
                    .replace("-----BEGIN PRIVATE KEY-----", "")
                    .replace("-----END PRIVATE KEY-----", "")
                    .replaceAll("\\s", "");
            PrivateKey key = KeyFactory.getInstance("RSA")
                    .generatePrivate(new PKCS8EncodedKeySpec(Base64.getDecoder().decode(pem)));
            String project = json.path("project_id").asText();
            log.info("[푸시] FCM 켜짐 project={}", project);
            return new Credentials(project, json.path("client_email").asText(), key,
                    json.path("token_uri").asText("https://oauth2.googleapis.com/token"));
        } catch (Exception e) {
            // 키가 잘못돼도 서버는 떠야 한다 — 푸시는 곁가지다. 내용은 로그에 남기지 않는다.
            log.error("[푸시] FCM 키 파일을 읽지 못해 푸시를 끈다: {}", e.getClass().getSimpleName());
            return null;
        }
    }
}
