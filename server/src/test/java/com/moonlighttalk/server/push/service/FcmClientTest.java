package com.moonlighttalk.server.push.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.moonlighttalk.server.push.dto.PushTarget;
import com.sun.net.httpserver.HttpServer;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.KeyPairGenerator;
import java.util.ArrayList;
import java.util.Base64;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;

/** 진짜 구글 대신 가짜 HTTP 서버로 — 토큰 받기 · 보내기 · 죽은 토큰 판정. */
class FcmClientTest {

    @TempDir
    Path dir;

    private final ObjectMapper mapper = new ObjectMapper();
    private final List<String> auths = new ArrayList<>();
    private final List<JsonNode> sent = new ArrayList<>();
    private HttpServer server;
    private String base;
    private int tokenCalls;
    private int status = 200;
    private String reply = "{\"name\":\"projects/p/messages/1\"}";

    @BeforeEach
    void start() throws Exception {
        server = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
        base = "http://127.0.0.1:" + server.getAddress().getPort();
        server.createContext("/token", ex -> {
            tokenCalls++;
            String body = new String(ex.getRequestBody().readAllBytes(), StandardCharsets.UTF_8);
            assertTrue(body.contains("assertion="));
            answer(ex, 200, "{\"access_token\":\"AT\",\"expires_in\":3600}");
        });
        server.createContext("/v1/projects/p/messages:send", ex -> {
            auths.add(ex.getRequestHeaders().getFirst("Authorization"));
            sent.add(mapper.readTree(ex.getRequestBody()));
            answer(ex, status, reply);
        });
        server.start();
    }

    private static void answer(com.sun.net.httpserver.HttpExchange ex, int code, String body)
            throws java.io.IOException {
        byte[] bytes = body.getBytes(StandardCharsets.UTF_8);
        ex.getResponseHeaders().add("Content-Type", "application/json");
        ex.sendResponseHeaders(code, bytes.length);
        ex.getResponseBody().write(bytes);
        ex.close();
    }

    @AfterEach
    void stop() {
        server.stop(0);
    }

    private FcmClient client() throws Exception {
        KeyPairGenerator gen = KeyPairGenerator.getInstance("RSA");
        gen.initialize(2048);
        String pem = "-----BEGIN PRIVATE KEY-----\n"
                + Base64.getMimeEncoder().encodeToString(gen.generateKeyPair().getPrivate().getEncoded())
                + "\n-----END PRIVATE KEY-----\n";
        Path file = dir.resolve("fcm.json");
        Files.writeString(file, mapper.writeValueAsString(Map.of(
                "project_id", "p", "client_email", "x@p.iam", "private_key", pem, "token_uri", base + "/token")));
        return new FcmClient(mapper, file.toString(), base);
    }

    private static Map<String, Object> message(String lang) {
        return PushService.chatRequestMessage(new PushTarget("TOK", lang), "R1", "나리");
    }

    @Test
    void sendsPlannedTextAndReusesAccessToken() throws Exception {
        FcmClient fcm = client();
        assertEquals(FcmClient.Result.SENT, fcm.send(message("ko")));
        assertEquals(FcmClient.Result.SENT, fcm.send(message("ja")));
        assertEquals(1, tokenCalls);
        assertEquals("Bearer AT", auths.get(0));
        JsonNode m = sent.get(0).path("message");
        assertEquals("TOK", m.path("token").asText());
        assertEquals("나리님이 이야기를 나누고 싶어해요", m.path("notification").path("body").asText());
        assertEquals("R1", m.path("data").path("requestId").asText());
        assertTrue(sent.get(1).path("message").path("notification").path("body").asText().startsWith("나리さん"));
    }

    @Test
    void onlyUnregisteredMeansDeadToken() throws Exception {
        FcmClient fcm = client();
        status = 404;
        reply = "{\"error\":{\"status\":\"NOT_FOUND\",\"details\":[{\"errorCode\":\"UNREGISTERED\"}]}}";
        assertEquals(FcmClient.Result.GONE, fcm.send(message("ko")));
        status = 403;
        reply = "{\"error\":{\"status\":\"PERMISSION_DENIED\",\"details\":[{\"errorCode\":\"SENDER_ID_MISMATCH\"}]}}";
        assertEquals(FcmClient.Result.FAILED, fcm.send(message("ko")));
    }

    @Test
    void withoutKeyFilePushIsOff() {
        assertFalse(new FcmClient(mapper, "", base).enabled());
        assertFalse(new FcmClient(mapper, dir.resolve("none.json").toString(), base).enabled());
    }
}
