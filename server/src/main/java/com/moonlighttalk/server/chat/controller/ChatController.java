package com.moonlighttalk.server.chat.controller;

import com.moonlighttalk.server.chat.dto.*;
import com.moonlighttalk.server.chat.service.ChatService;
import com.moonlighttalk.server.common.security.CurrentUserId;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/** 01 문서 §1.5(대화 신청) · §1.6(대화방) */
@RestController
public class ChatController {

    private final ChatService chatService;

    public ChatController(ChatService chatService) {
        this.chatService = chatService;
    }

    @PostMapping("/chat-requests")
    public void createRequest(@CurrentUserId String userId,
                               @Valid @RequestBody CreateChatRequestBody request) {
        chatService.createRequest(userId, request.targetUserId(), request.message());
    }

    /**
     * 신청 팝업이 열리기 전에 필요한 안내 — 남은 무료 횟수 · 글자 수(기획 4-3).
     *
     * <p>다 썼으면 화면이 팝업을 열지 않고 이유를 먼저 말한다.
     */
    @GetMapping("/chat-requests/quota")
    public ChatRequestQuotaDto requestQuota(@CurrentUserId String userId) {
        return chatService.requestQuota(userId);
    }

    /** 매칭 대화 목록. */
    @GetMapping("/chat/rooms")
    public List<ChatRoomDto> rooms(@CurrentUserId String userId) {
        return chatService.myRooms(userId);
    }

    /** 같은 목록을 20개씩 끊어서 — {@code offset}을 주면 이쪽이다(기획서 261228 6-1). 위는 옛 APK가 쓴다. */
    @GetMapping(value = "/chat/rooms", params = "offset")
    public ChatPageDto<ChatRoomDto> roomsPage(@CurrentUserId String userId,
                                               @RequestParam int offset,
                                               @RequestParam(defaultValue = "20") int limit) {
        return chatService.myRoomsPage(userId, offset, limit);
    }

    /** 내가 받은 신청(대기 중). */
    @GetMapping("/chat/rooms/received")
    public List<ChatRequestDto> received(@CurrentUserId String userId) {
        return chatService.receivedRequests(userId);
    }

    /** 받은 신청을 20개씩 끊어서(기획서 261228 6-2). */
    @GetMapping(value = "/chat/rooms/received", params = "offset")
    public ChatPageDto<ChatRequestDto> receivedPage(@CurrentUserId String userId,
                                                     @RequestParam int offset,
                                                     @RequestParam(defaultValue = "20") int limit) {
        return chatService.receivedRequestsPage(userId, offset, limit);
    }

    /**
     * 음성 파일 업로드 자리 발급. 실제 바이트는 여기가 아니라 uploadUrl로 PUT한다.
     *
     * <p>올린 뒤 소켓 {@code CHAT_SEND}에 {@code type=VOICE}와 {@code audioKey}를 실어 보내면
     * 그때 메시지가 만들어진다. 업로드만 하고 보내지 않으면 파일만 남고 메시지는 안 생긴다.
     */
    @PostMapping("/chat/rooms/{roomId}/voice:upload-url")
    public UploadUrlResponse issueVoiceUploadUrl(
            @CurrentUserId String userId,
            @PathVariable String roomId,
            @RequestParam(defaultValue = "audio/mp4") String contentType) {
        return chatService.issueVoiceUploadUrl(userId, roomId, contentType);
    }

    /** 사진 메시지 업로드 URL 발급. 보내는 순서는 음성과 같다({@code type=IMAGE} + {@code imageKey}). */
    @PostMapping("/chat/rooms/{roomId}/image:upload-url")
    public UploadUrlResponse issueImageUploadUrl(
            @CurrentUserId String userId,
            @PathVariable String roomId,
            @RequestParam(defaultValue = "image/jpeg") String contentType) {
        return chatService.issueImageUploadUrl(userId, roomId, contentType);
    }

    @GetMapping("/chat/rooms/{roomId}/messages")
    public MessagePageDto messages(@CurrentUserId String userId,
                                    @PathVariable String roomId,
                                    @RequestParam(required = false) String cursor) {
        return chatService.messages(userId, roomId, cursor);
    }

    @PostMapping("/chat/requests/{requestId}:accept")
    public AcceptResponse accept(@CurrentUserId String userId, @PathVariable String requestId) {
        return new AcceptResponse(chatService.acceptRequest(userId, requestId));
    }

    @PostMapping("/chat/requests/{requestId}:reject")
    public void reject(@CurrentUserId String userId, @PathVariable String requestId) {
        chatService.rejectRequest(userId, requestId);
    }

    @PostMapping("/chat/rooms/{roomId}:leave")
    public void leave(@CurrentUserId String userId, @PathVariable String roomId) {
        chatService.leaveRoom(userId, roomId);
    }

    /**
     * 친구와의 대화방 확보 — 살아 있으면 그대로, 없으면 만들어서 준다.
     *
     * <p>방은 30일간 대화가 없으면 닫히므로, 친구 목록의 `roomId`가 비어 있을 수 있다.
     * 그때 [대화하기]가 이걸 불러 방을 되살린다.
     */
    @PostMapping("/chat/rooms:with/{targetUserId}")
    public Map<String, String> ensureFriendRoom(@CurrentUserId String userId,
                                                @PathVariable String targetUserId) {
        return Map.of("roomId", chatService.ensureFriendRoom(userId, targetUserId));
    }
}
