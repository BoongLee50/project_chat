package com.moonlighttalk.server.push.dto;

/** 푸시를 받을 기기. */
public record PushTarget(String token, String lang) {
}
