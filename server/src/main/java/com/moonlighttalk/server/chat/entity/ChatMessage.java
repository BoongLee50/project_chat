package com.moonlighttalk.server.chat.entity;

import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

@Getter
@Setter
public class ChatMessage {
    private String id;
    private String roomId;
    private String senderId;
    /** TEXT / VOICE / IMAGE. VOICE면 audio*, IMAGE면 image* 를 쓰고 body는 빈다. */
    private String type;
    private String body;
    private String audioKey;
    private Integer audioDurationMs;
    private String imageKey;
    private Integer imageWidth;
    private Integer imageHeight;
    private LocalDateTime createdAt;
    private LocalDateTime readAt;
}
