package com.moonlighttalk.server.push.service;

import com.moonlighttalk.server.push.dto.PushTarget;
import com.moonlighttalk.server.push.mapper.PushTokenMapper;
import jakarta.annotation.PreDestroy;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Map;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.TimeUnit;

/**
 * 푸시 알림(기획서 261215 4-3) — 지금은 <b>대화 요청</b> 하나뿐이다.
 *
 * <p>FCM은 바깥 서비스라 느릴 수 있다 — 요청 스레드가 아니라 따로 둔 스레드에서 보낸다.
 * 못 보내도 신청 자체는 멀쩡하다([받은 신청]과 N마크가 남는다) — 그래서 다시 보내지 않는다.
 */
@Slf4j
@Service
public class PushService {

    /** 앱이 만드는 알림 채널과 같아야 한다(android MainActivity.kt). */
    private static final String ANDROID_CHANNEL = "chat_request";

    private final PushTokenMapper tokens;
    private final FcmClient fcm;
    private final ExecutorService worker = new ThreadPoolExecutor(1, 2, 30, TimeUnit.SECONDS,
            new ArrayBlockingQueue<>(1_000),
            r -> {
                Thread t = new Thread(r, "push");
                t.setDaemon(true);
                return t;
            },
            (r, pool) -> log.warn("[푸시] 밀려서 버림"));

    public PushService(PushTokenMapper tokens, FcmClient fcm) {
        this.tokens = tokens;
        this.fcm = fcm;
    }

    @Transactional
    public void register(String userId, String token, String platform, String lang) {
        tokens.deleteTokenOfOthers(userId, token);
        tokens.upsert(userId, token, platform, lang);
    }

    public void unregister(String userId) {
        tokens.deleteByUser(userId);
    }

    /** 대화 요청이 왔다 — "OOO님이 이야기를 나누고 싶어해요". 누르면 앱이 {@code requestId}로 팝업을 띄운다. */
    public void chatRequest(String toUserId, String requestId, String fromNickname) {
        if (!fcm.enabled()) return;
        worker.execute(() -> {
            try {
                PushTarget target = tokens.findByUser(toUserId);
                if (target == null) return;
                FcmClient.Result result = fcm.send(chatRequestMessage(target, requestId, fromNickname));
                if (result == FcmClient.Result.GONE) tokens.deleteByToken(target.token());
                log.info("[푸시] 대화 요청 userId={} 결과={}", toUserId, result);
            } catch (RuntimeException e) {
                log.warn("[푸시] 대화 요청 실패 userId={} : {}", toUserId, e.toString());
            }
        });
    }

    static Map<String, Object> chatRequestMessage(PushTarget target, String requestId, String fromNickname) {
        boolean ko = "ko".equals(target.lang());
        return Map.of(
                "token", target.token(),
                "notification", Map.of(
                        "title", ko ? "달빛톡" : "月あかりトーク",
                        "body", ko
                                ? fromNickname + "님이 이야기를 나누고 싶어해요"
                                : fromNickname + "さんがあなたとお話ししたがっています"),
                "data", Map.of("type", "CHAT_REQUEST", "requestId", requestId),
                "android", Map.of(
                        "priority", "HIGH",
                        "notification", Map.of("channel_id", ANDROID_CHANNEL)),
                "apns", Map.of("payload", Map.of("aps", Map.of("sound", "default"))));
    }

    @PreDestroy
    void shutdown() {
        worker.shutdown();
    }
}
