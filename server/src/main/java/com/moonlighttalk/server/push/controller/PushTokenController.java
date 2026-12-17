package com.moonlighttalk.server.push.controller;

import com.moonlighttalk.server.common.security.CurrentUserId;
import com.moonlighttalk.server.push.dto.RegisterPushTokenRequest;
import com.moonlighttalk.server.push.service.PushService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

/** 01 문서 §1.1 — 푸시 토큰 등록·해제(기획서 261215 4-3). */
@RestController
public class PushTokenController {

    private final PushService pushService;

    public PushTokenController(PushService pushService) {
        this.pushService = pushService;
    }

    @PutMapping("/me/push-token")
    public void register(@CurrentUserId String userId, @Valid @RequestBody RegisterPushTokenRequest request) {
        pushService.register(userId, request.token(), request.platform(), request.lang());
    }

    @DeleteMapping("/me/push-token")
    public void unregister(@CurrentUserId String userId) {
        pushService.unregister(userId);
    }
}
