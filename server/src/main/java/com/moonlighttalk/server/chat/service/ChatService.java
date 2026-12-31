package com.moonlighttalk.server.chat.service;

import com.moonlighttalk.server.auth.entity.User;
import com.moonlighttalk.server.auth.mapper.UserMapper;
import com.moonlighttalk.server.auth.service.SessionTimeService;
import com.moonlighttalk.server.chat.dto.*;
import com.moonlighttalk.server.chat.entity.*;
import com.moonlighttalk.server.chat.mapper.ChatMapper;
import com.moonlighttalk.server.chat.socket.Opcodes;
import com.moonlighttalk.server.chat.socket.Packet;
import com.moonlighttalk.server.chat.socket.SocketRegistry;
import com.moonlighttalk.server.common.exception.ApiException;
import com.moonlighttalk.server.common.response.ErrorCode;
import com.moonlighttalk.server.common.storage.FileStorageService;
import com.moonlighttalk.server.common.text.RequestMessages;
import com.moonlighttalk.server.friend.entity.Friendship;
import com.moonlighttalk.server.friend.mapper.FriendMapper;
import com.moonlighttalk.server.friend.service.FriendRelations;
import com.moonlighttalk.server.garden.mapper.GardenMapper;
import com.moonlighttalk.server.luna.service.LunaService;
import com.moonlighttalk.server.presence.OnlineStatus;
import com.moonlighttalk.server.presence.PresenceService;
import com.moonlighttalk.server.push.service.PushService;
import com.moonlighttalk.server.store.service.EntitlementService;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

/**
 * 대화 신청 / 대화방 / 메시지 (기획서 4-3·5장, 01 문서 §1.5~1.6, §2).
 *
 * <p>대화 신청은 <b>하이브리드</b>: 생성은 REST(루나 차감 트랜잭션), 상대에게 도착 알림은 소켓.
 * 하루 무료 3회(기획서 261215 4-3), 다 쓰면 거절. 무제한 대화신청 권리(UNLIMITED_CHAT_REQ)가 있으면 세지 않는다.
 */
@Service
public class ChatService {

    /** 한 번에 내려주는 메시지 수. 기획 수치가 아니라 통신 파라미터라 설정으로 빼지 않는다. */
    private static final int MESSAGE_PAGE_SIZE = 30;
    private static final String USAGE_CHAT_REQUEST = "CHAT_REQUEST";

    /** 음성 메시지 무료 횟수 카운터. **초기화되지 않는다**(V21). */
    private static final String USAGE_VOICE_MESSAGE = "VOICE_MESSAGE";

    private final ChatMapper chatMapper;
    private final UserMapper userMapper;
    private final GardenMapper gardenMapper;
    private final LunaService lunaService;
    private final SessionTimeService sessionTime;
    private final SocketRegistry socketRegistry;
    private final FileStorageService fileStorageService;
    private final EntitlementService entitlementService;
    private final FriendMapper friendMapper;
    private final PresenceService presenceService;
    private final OnlineStatus onlineStatus;
    private final PushService pushService;

    /**
     * 하루에 공짜로 보낼 수 있는 대화 신청 수 — 기획서 261215 4-3 *"하루에 3회까지 무료.
     * 하루 무료분은 사용여부와 상관없이 KST기준 18시 초기화"*. 영업일(`currentSessionDate`)로 세므로
     * 18시에 저절로 0이 된다. 다 쓰면 <b>더 보낼 수 없다</b>(루나 폐지 — 예전엔 루나 5를 뺐다).
     */
    private final int freeRequestsPerDay;

    /** 음성 메시지 최대 길이(ms). 클라도 이 값에서 자동 정지한다. */
    private final int voiceMaxDurationMs;

    /** 거절당한 뒤 다시 신청할 수 없는 시간(기획 §2-5의 "1일"). */
    private final int rejectionCooldownHours;

    /**
     * 음성 메시지 무료 횟수 — 기획서: *"계정별 5회 무료. <b>초기화 되지 않음.</b>"*
     *
     * <p>하루가 아니라 <b>평생</b>이다. `daily_usage`가 아니라 `lifetime_usage`에 쌓인다.
     */
    private final int freeVoiceMessages;

    /** 프라임의 대화 신청이 상대 목록 최상단에 머무는 시간(기획 9-1 — "1일간"). */
    private final int requestPriorityHours;

    /** 대화 신청 한마디의 최대 글자 수 — 친구 신청과 **100자로 통일**(기획사항 2026-09-19). */
    private final int requestMessageMaxLength;

    /**
     * 길이 검사 여유. 클라가 30초에서 멈춰도 인코더가 마지막 프레임을 채우며
     * 몇십 ms 넘길 수 있다. 여기서 칼같이 자르면 정상 녹음이 거부된다.
     */
    private static final int VOICE_DURATION_TOLERANCE_MS = 1_000;

    public ChatService(ChatMapper chatMapper,
                        UserMapper userMapper,
                        GardenMapper gardenMapper,
                        LunaService lunaService,
                        SessionTimeService sessionTime,
                        SocketRegistry socketRegistry,
                        FileStorageService fileStorageService,
                        EntitlementService entitlementService,
                        FriendMapper friendMapper,
                        PresenceService presenceService,
                        OnlineStatus onlineStatus,
                        PushService pushService,
                        @Value("${app.chat.free-requests-per-day:3}") int freeRequestsPerDay,
                        @Value("${app.chat.voice-max-duration-ms:30000}") int voiceMaxDurationMs,
                        @Value("${app.chat.rejection-cooldown-hours:24}")
                        int rejectionCooldownHours,
                        @Value("${app.chat.request-message-max-length:100}")
                        int requestMessageMaxLength,
                        @Value("${app.chat.free-voice-messages:5}") int freeVoiceMessages,
                        @Value("${app.chat.request-priority-hours:24}")
                        int requestPriorityHours) {
        this.chatMapper = chatMapper;
        this.friendMapper = friendMapper;
        this.presenceService = presenceService;
        this.onlineStatus = onlineStatus;
        this.pushService = pushService;
        this.userMapper = userMapper;
        this.gardenMapper = gardenMapper;
        this.lunaService = lunaService;
        this.sessionTime = sessionTime;
        this.socketRegistry = socketRegistry;
        this.fileStorageService = fileStorageService;
        this.entitlementService = entitlementService;
        this.freeRequestsPerDay = freeRequestsPerDay;
        this.voiceMaxDurationMs = voiceMaxDurationMs;
        this.rejectionCooldownHours = rejectionCooldownHours;
        this.requestMessageMaxLength = requestMessageMaxLength;
        this.freeVoiceMessages = freeVoiceMessages;
        this.requestPriorityHours = requestPriorityHours;
    }

    // ── 대화 신청 ───────────────────────────────────────────

    /** 대화 신청 생성 — 하루 무료 3회(프라임 무제한), 다 쓰면 거절. 성공 시 상대에게 소켓 알림.
     * 한마디는 <b>선택</b>이다(261215 시안 "메시지를 입력해 주세요 (선택)") — 비우면 빈 글자로 저장한다. */
    @Transactional
    public void createRequest(String userId, String targetUserId, String rawMessage) {
        // 줄바꿈 불가 · 공백/이모지/특수문자도 한 글자(기획사항 2026-09-19). 친구 신청과 같은 규칙.
        String message = rawMessage == null ? "" : RequestMessages.normalize(rawMessage);
        // 애노테이션(@Size)으로 막으면 일반 VALIDATION_FAILED가 나가서 화면이
        // "몇 자까지인지"를 말해 줄 수 없다(댓글 50자에서 겪은 일).
        if (RequestMessages.length(message) > requestMessageMaxLength) {
            throw new ApiException(ErrorCode.VALIDATION_FAILED, HttpStatus.BAD_REQUEST,
                    "대화 신청 한마디가 너무 길어요.", String.valueOf(requestMessageMaxLength));
        }
        if (userId.equals(targetUserId)) {
            throw new ApiException(ErrorCode.CHAT_SELF, HttpStatus.BAD_REQUEST,
                    "자신에게는 대화를 신청할 수 없어요.");
        }
        if (gardenMapper.existsBlockOrReport(userId, targetUserId)) {
            throw new ApiException(ErrorCode.CHAT_TARGET_BLOCKED, HttpStatus.CONFLICT,
                    "현재 이 사용자에게 대화 신청을 보낼 수 없어요.");
        }
        if (chatMapper.existsPendingRequest(userId, targetUserId)) {
            throw new ApiException(ErrorCode.CHAT_REQUEST_PENDING, HttpStatus.CONFLICT,
                    "이미 대화를 신청했어요. 상대의 응답을 기다려 주세요.");
        }
        // 거절당한 상대에게는 하루 동안 다시 보낼 수 없다(기획 §2-5).
        // 거절이 곧 근거이므로 차단 표를 따로 두지 않는다 — 만료도 시간이 알아서 한다.
        if (chatMapper.existsRecentRejection(userId, targetUserId,
                LocalDateTime.now().minusHours(rejectionCooldownHours))) {
            throw new ApiException(ErrorCode.CHAT_REQUEST_REJECTED_COOLDOWN, HttpStatus.CONFLICT,
                    "최근에 거절된 상대예요. 잠시 후 다시 시도해 주세요.",
                    String.valueOf(rejectionCooldownHours));
        }

        User me = getUserOrThrow(userId);
        // 무제한 대화신청 권리(프라임 번들 또는 개별 구매) — 02 §1.7
        boolean premium = entitlementService.hasUnlimitedChatRequests(userId);

        // 무료분을 다 썼으면 여기서 끝 — 루나로 더 사는 길은 없어졌다(기획서 261111 4-3 [MSG NUM2]).
        if (!premium && lunaService.dailyUsed(userId, sessionTime.currentSessionDate(),
                USAGE_CHAT_REQUEST) >= freeRequestsPerDay) {
            throw new ApiException(ErrorCode.CHAT_REQUEST_FREE_EXHAUSTED, HttpStatus.CONFLICT,
                    "오늘의 무료 대화 신청을 모두 사용했어요.",
                    String.valueOf(freeRequestsPerDay));
        }

        String requestId = UUID.randomUUID().toString();
        if (!premium) {
            lunaService.useDaily(userId, sessionTime.currentSessionDate(), USAGE_CHAT_REQUEST);
        }

        ChatRequestEntity request = new ChatRequestEntity();
        request.setId(requestId);
        request.setFromUser(userId);
        request.setToUser(targetUserId);
        request.setMessage(message);
        request.setStatus("PENDING");
        // 칼럼(`chat_requests.luna_cost`)은 지난 기록 때문에 남긴다 — 이제 늘 0이다.
        request.setLunaCost(0);
        // 프라임의 신청은 상대 목록에서 1일간 최상단(기획 9-1 화면 26).
        // 지금 찍어 두는 이유: 구독이 끝났다고 이미 보낸 신청이 아래로 떨어지면 안 된다.
        //
        // ⚠️ 루나 면제(`premium`)가 아니라 **구독**을 본다. 지금은 UNLIMITED_CHAT_REQ가
        // 프라임으로만 나오지만, 따로 팔게 되면 "무제한"과 "우선 노출"은 다른 혜택이다.
        if (entitlementService.isPrime(userId)) {
            request.setPriorityUntil(LocalDateTime.now().plusHours(requestPriorityHours));
        }
        chatMapper.insertRequest(request);

        // 전환율(Engage) 반영 — 대화 신청도 분자에 포함(기획서 4-1)
        gardenMapper.incrementStat(targetUserId, sessionTime.currentSessionDate(), "requests", 1);

        // 받는 앱은 이 알림을 받자마자 목록을 다시 읽어 [대화 요청 수락] 팝업을 띄운다 —
        // 저장이 끝나기 전에 보내면 목록에 아직 없어 팝업이 안 뜰 수 있다.
        Packet incoming = Packet.of(Opcodes.CHAT_REQ_INCOMING, Map.of(
                "requestId", requestId,
                "fromUserId", userId,
                "fromNickname", me.getNickname() == null ? "" : me.getNickname(),
                "message", message
        ));
        String nickname = me.getNickname() == null ? "" : me.getNickname();
        afterCommit(() -> {
            socketRegistry.sendTo(targetUserId, incoming);
            // 앱을 안 쓰는 중이면 푸시로(기획서 261215 4-3 "수신자가 비활성 상태이면 푸시 발송").
            // 프레즌스도 본다 — 전파가 끊겨 소켓만 남은 폰은 60초면 빠진다.
            if (!socketRegistry.isActive(targetUserId) || !presenceService.isOnline(targetUserId)) {
                pushService.chatRequest(targetUserId, requestId, nickname);
            }
        });
    }

    /** 트랜잭션이 저장된 뒤에 실행한다(트랜잭션 밖이면 바로). */
    private static void afterCommit(Runnable action) {
        if (!TransactionSynchronizationManager.isSynchronizationActive()) {
            action.run();
            return;
        }
        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override
            public void afterCommit() {
                action.run();
            }
        });
    }

    /**
     * 신청 전에 화면이 보여 줄 안내(남은 무료 횟수·루나·글자 수).
     *
     * <p>판정이 아니라 <b>안내</b>다 — 실제 차감과 차단은 {@link #createRequest}가 다시 본다.
     */
    public ChatRequestQuotaDto requestQuota(String userId) {
        boolean unlimited = entitlementService.hasUnlimitedChatRequests(userId);
        int used = unlimited
                ? 0
                : lunaService.dailyUsed(userId, sessionTime.currentSessionDate(),
                        USAGE_CHAT_REQUEST);
        return new ChatRequestQuotaDto(
                Math.max(0, freeRequestsPerDay - used),
                freeRequestsPerDay,
                requestMessageMaxLength,
                unlimited);
    }

    /** 신청 수락 → 대화방 생성. 양쪽에 방 상태를 알린다. */
    @Transactional
    public String acceptRequest(String userId, String requestId) {
        // 수락하면 매칭 대화방이 생기므로 운영시간 안에서만 가능하다.
        ChatRequestEntity request = requireRequest(requestId);
        if (!request.getToUser().equals(userId)) {
            throw new ApiException(ErrorCode.CHAT_ACCEPT_NOT_RECEIVER, HttpStatus.FORBIDDEN,
                    "내가 받은 신청만 수락할 수 있어요.");
        }
        if (!"PENDING".equals(request.getStatus())) {
            throw new ApiException(ErrorCode.CHAT_REQUEST_ALREADY_HANDLED, HttpStatus.CONFLICT,
                    "이미 처리된 신청이에요.");
        }

        chatMapper.updateRequestStatus(requestId, "ACCEPTED", LocalDateTime.now());

        ChatRoom room = new ChatRoom();
        room.setId(UUID.randomUUID().toString());
        room.setUserA(request.getFromUser());
        room.setUserB(request.getToUser());
        room.setStatus("ACTIVE");
        room.setType("MATCH");
        room.setRequestId(requestId);
        try {
            chatMapper.insertRoom(room);
        } catch (DataIntegrityViolationException e) {
            // active_pair_key 유니크 위반 = 같은 상대와 이미 진행 중인 방이 있음(02 §1.5)
            throw new ApiException(ErrorCode.ROOM_ALREADY_ACTIVE, HttpStatus.CONFLICT,
                    "이미 진행 중인 대화가 있어요.");
        }

        notifyRoomState(room, "accepted");
        return room.getId();
    }

    @Transactional
    public void rejectRequest(String userId, String requestId) {
        ChatRequestEntity request = requireRequest(requestId);
        if (!request.getToUser().equals(userId)) {
            throw new ApiException(ErrorCode.CHAT_REJECT_NOT_RECEIVER, HttpStatus.FORBIDDEN,
                    "내가 받은 신청만 거절할 수 있어요.");
        }
        chatMapper.updateRequestStatus(requestId, "REJECTED", LocalDateTime.now());

        socketRegistry.sendTo(request.getFromUser(), Packet.of(Opcodes.ROOM_STATE, Map.of(
                "requestId", requestId, "state", "rejected")));
    }

    public List<ChatRequestDto> receivedRequests(String userId) {
        List<ChatRequestEntity> requests = chatMapper.selectReceivedRequests(userId);
        Set<String> on = onlineStatus.among(requests.stream().map(ChatRequestEntity::getFromUser).toList());
        return requests.stream()
                .sorted(ChatListRules.requests(on, LocalDateTime.now()))
                .map(r -> toRequestDto(r, on.contains(r.getFromUser())))
                .toList();
    }

    /** 받은 신청을 끊어서(기획서 — "서버에서 20개씩"). */
    public ChatPageDto<ChatRequestDto> receivedRequestsPage(String userId, int offset, int limit) {
        List<ChatRequestDto> all = receivedRequests(userId);
        return new ChatPageDto<>(
                ChatListRules.slice(all, offset, limit),
                all.size(),
                all.stream().filter(r -> !r.viewed()).map(ChatRequestDto::id).toList());
    }

    // ── 대화방 ─────────────────────────────────────────────

    /**
     * <b>친구와의 대화방을 확보한다</b> — 살아 있으면 그대로, 없으면 새로 만든다.
     * (기획 답변 2026-09-06: "또 대화가 필요하면 새로운 대화방을 만들어줘")
     *
     * <p>🚨 <b>이게 없으면 친구인데 대화를 못 건다.</b> 방은 30일간 대화가 없으면 닫히는데,
     * 방을 만들어 주는 곳이 **친구 수락 시점 하나뿐**이었다. 한 번 닫히면 친구 목록의
     * `roomId`가 계속 비어 [대화하기]가 아무 반응도 안 하게 된다.
     *
     * <p>친구가 아니면 만들지 않는다 — 모르는 사이의 방은 <b>대화 신청 수락</b>으로만 생긴다.
     * 여기서 열어 주면 신청 절차와 루나 비용을 건너뛰는 구멍이 된다.
     */
    @Transactional
    public String ensureFriendRoom(String userId, String targetUserId) {
        String pairKey = FriendRelations.pairKey(userId, targetUserId);

        Friendship friendship = friendMapper.selectByPairKey(pairKey);
        if (friendship == null || !"ACCEPTED".equals(friendship.getStatus())) {
            throw new ApiException(ErrorCode.FRIEND_NOT_MINE, HttpStatus.FORBIDDEN,
                    "친구만 바로 대화를 열 수 있어요.");
        }

        ChatRoom existing = chatMapper.selectActiveRoomByPairKey(pairKey);
        if (existing != null) {
            return existing.getId();
        }

        ChatRoom room = new ChatRoom();
        room.setId(UUID.randomUUID().toString());
        room.setUserA(userId);
        room.setUserB(targetUserId);
        room.setStatus("ACTIVE");
        room.setType("FRIEND");
        chatMapper.insertRoom(room);
        return room.getId();
    }

    /**
     * 대화방 목록. 행마다 <b>접속 표시</b>와 <b>친구 관계 버튼</b>이 붙는다(기획 6-1).
     *
     * <p>관계는 방마다 질의하지 않고 <b>한 번에 읽어 맞춘다</b> — 방이 열 개면 질의도
     * 열 번 나가던 자리다.
     */
    public List<ChatRoomDto> myRooms(String userId) {
        Map<String, Friendship> byPair = new HashMap<>();
        for (Friendship f : friendMapper.selectAllByUser(userId)) {
            byPair.put(f.getPairKey(), f);
        }

        List<ChatRoomSummary> rooms = chatMapper.selectMyRooms(userId);
        Set<String> on = onlineStatus.among(rooms.stream().map(ChatRoomSummary::getPartnerId).toList());
        return rooms.stream()
                .sorted(ChatListRules.rooms(on))
                .map(s -> new ChatRoomDto(
                        s.getRoomId(),
                        s.getType(),
                        s.getPartnerId(),
                        s.getPartnerNickname(),
                        age(s.getPartnerBirthYear()),
                        s.getPartnerCountry(),
                        photoUrl(s.getPartnerPhotoKey()),
                        s.getPartnerGender(),
                        s.getLastMessage(),
                        s.getUnreadText(),
                        s.getLastMessageType(),
                        s.getLastMessageAt(),
                        s.getUnreadCount(),
                        on.contains(s.getPartnerId()),
                        FriendRelations.of(
                                byPair.get(FriendRelations.pairKey(userId, s.getPartnerId())),
                                userId)))
                .toList();
    }

    /** 대화 목록을 끊어서(기획서 — "서버에서 20개씩"). */
    public ChatPageDto<ChatRoomDto> myRoomsPage(String userId, int offset, int limit) {
        List<ChatRoomDto> all = myRooms(userId);
        return new ChatPageDto<>(
                ChatListRules.slice(all, offset, limit),
                all.size(),
                all.stream().filter(r -> r.unreadCount() > 0).map(ChatRoomDto::roomId).toList());
    }

    /** 대화방 나가기 — 방을 종료하고 상대에게 알린다. */
    @Transactional
    public void leaveRoom(String userId, String roomId) {
        ChatRoom room = requireMemberRoom(userId, roomId);
        chatMapper.endRoom(roomId, LocalDateTime.now());
        socketRegistry.sendTo(room.otherOf(userId), Packet.of(Opcodes.ROOM_STATE, Map.of(
                "roomId", roomId, "state", "ended")));
    }

    /** 메시지 히스토리(과거 방향 페이징). 오래된 순으로 정렬해 반환한다. */
    public MessagePageDto messages(String userId, String roomId, String cursor) {
        requireMemberRoom(userId, roomId);

        LocalDateTime before = null;
        if (cursor != null && !cursor.isBlank()) {
            ChatMessage anchor = chatMapper.selectMessage(cursor);
            if (anchor != null) before = anchor.getCreatedAt();
        }

        List<ChatMessage> rows = chatMapper.selectMessages(roomId, before, MESSAGE_PAGE_SIZE);
        List<ChatMessageDto> items = new ArrayList<>(rows.stream().map(this::toMessageDto).toList());
        java.util.Collections.reverse(items); // 오래된 → 최신

        String nextCursor = rows.size() < MESSAGE_PAGE_SIZE ? null : rows.get(rows.size() - 1).getId();
        return new MessagePageDto(items, nextCursor);
    }

    // ── 소켓에서 호출 ───────────────────────────────────────

    /** 메시지 저장 후 양쪽에 전달. 반환값은 발신자에게 줄 ACK 정보. */
    @Transactional
    public ChatMessageDto sendMessage(String userId, String roomId, String body) {
        ChatMessage message = new ChatMessage();
        message.setType("TEXT");
        message.setBody(body);
        return saveAndDeliver(userId, roomId, message);
    }

    /**
     * 사진 메시지 전송(수정사항 12-24). 음성처럼 파일은 이미 올라가 있고 key만 받는다.
     * 크기는 화면이 자리를 미리 잡는 데만 쓴다 — 모르거나 이상한 값이면 비워 둔다.
     */
    @Transactional
    public ChatMessageDto sendImageMessage(String userId, String roomId, String imageKey,
                                           int width, int height) {
        if (imageKey == null || !imageKey.startsWith(imageKeyPrefix(userId))) {
            throw new ApiException(ErrorCode.CHAT_IMAGE_KEY_INVALID, HttpStatus.FORBIDDEN,
                    "첨부한 사진이 올바르지 않아요.");
        }
        ChatMessage message = new ChatMessage();
        message.setType("IMAGE");
        message.setImageKey(imageKey);
        if (width > 0 && height > 0) {
            message.setImageWidth(width);
            message.setImageHeight(height);
        }
        return saveAndDeliver(userId, roomId, message);
    }

    /** 사진 업로드 URL 발급. key에 발신자 id가 들어가 소유자를 나중에 확인할 수 있다. */
    public UploadUrlResponse issueImageUploadUrl(String userId, String roomId, String contentType) {
        requireMemberRoom(userId, roomId);
        String extension = switch (contentType == null ? "" : contentType) {
            case "image/png" -> ".png";
            case "image/webp" -> ".webp";
            default -> ".jpg";
        };
        String storageKey = imageKeyPrefix(userId) + UUID.randomUUID() + extension;
        return new UploadUrlResponse(fileStorageService.issueUploadUrl(storageKey, contentType), storageKey);
    }

    private String imageKeyPrefix(String userId) {
        return "chat-images/" + userId + "/";
    }

    /**
     * 음성 메시지 전송. 파일은 이미 스토리지에 올라가 있고 여기서는 key만 받는다.
     *
     * <p>업로드를 소켓으로 태우지 않는 이유는 사진과 같다 — 바이트가 소켓을 지나가면
     * 그동안 그 연결의 다른 패킷(읽음·수신)이 밀린다(01 문서 통신 분리 원칙).
     */
    @Transactional
    public ChatMessageDto sendVoiceMessage(String userId, String roomId, String audioKey, int durationMs) {
        if (audioKey == null || audioKey.isBlank()) {
            throw new ApiException(ErrorCode.CHAT_VOICE_KEY_REQUIRED, HttpStatus.BAD_REQUEST,
                    "음성 파일이 업로드되지 않았어요.");
        }
        // 업로드 URL을 발급받은 본인의 경로인지 확인한다. 남의 key를 넣어 보내는 걸 막는다.
        if (!audioKey.startsWith(voiceKeyPrefix(userId))) {
            throw new ApiException(ErrorCode.CHAT_VOICE_KEY_INVALID, HttpStatus.FORBIDDEN,
                    "잘못된 음성 파일이에요.");
        }
        if (durationMs <= 0 || durationMs > voiceMaxDurationMs + VOICE_DURATION_TOLERANCE_MS) {
            throw new ApiException(ErrorCode.CHAT_VOICE_TOO_LONG, HttpStatus.BAD_REQUEST,
                    "음성 메시지는 최대 " + (voiceMaxDurationMs / 1000) + "초까지예요.",
                    String.valueOf(voiceMaxDurationMs / 1000));
        }

        // 무료 5회는 **평생**이다(기획 5장 "초기화 되지 않음"). 프라임이면 세지 않는다.
        boolean unlimited = entitlementService.isPrime(userId);
        if (!unlimited && lunaService.lifetimeUsed(userId, USAGE_VOICE_MESSAGE)
                >= freeVoiceMessages) {
            throw new ApiException(ErrorCode.CHAT_VOICE_QUOTA_EXCEEDED, HttpStatus.CONFLICT,
                    "무료 음성 메시지를 모두 사용했어요.",
                    String.valueOf(freeVoiceMessages));
        }

        ChatMessage message = new ChatMessage();
        message.setType("VOICE");
        message.setAudioKey(audioKey);
        message.setAudioDurationMs(durationMs);
        ChatMessageDto sent = saveAndDeliver(userId, roomId, message);
        // 보낸 뒤에 센다 — 저장이 실패하면 횟수가 날아가면 안 된다(되돌릴 수 없는 값이다).
        if (!unlimited) {
            lunaService.useLifetime(userId, USAGE_VOICE_MESSAGE);
        }
        return sent;
    }

    /** 음성 파일 업로드 URL 발급. key에 발신자 id가 들어가 소유자를 나중에 확인할 수 있다. */
    public UploadUrlResponse issueVoiceUploadUrl(String userId, String roomId, String contentType) {
        requireMemberRoom(userId, roomId);
        String storageKey = voiceKeyPrefix(userId) + UUID.randomUUID() + voiceExtensionOf(contentType);
        return new UploadUrlResponse(fileStorageService.issueUploadUrl(storageKey, contentType), storageKey);
    }

    private String voiceKeyPrefix(String userId) {
        return "chat-voice/" + userId + "/";
    }

    private String voiceExtensionOf(String contentType) {
        if (contentType == null) return ".m4a";
        String lower = contentType.toLowerCase();
        if (lower.contains("aac") || lower.contains("mp4") || lower.contains("m4a")) return ".m4a";
        if (lower.contains("wav")) return ".wav";
        if (lower.contains("ogg") || lower.contains("opus")) return ".ogg";
        return ".m4a";
    }

    /** 종류별 칸은 부르는 쪽이 채워 온다. 여기서는 방 확인·저장·전달만 한다. */
    private ChatMessageDto saveAndDeliver(String userId, String roomId, ChatMessage message) {
        ChatRoom room = requireMemberRoom(userId, roomId);

        message.setId(UUID.randomUUID().toString());
        message.setRoomId(roomId);
        message.setSenderId(userId);
        if (message.getBody() == null) {
            message.setBody("");
        }
        chatMapper.insertMessage(message);

        ChatMessage saved = chatMapper.selectMessage(message.getId());
        ChatMessageDto dto = toMessageDto(saved);

        String partnerId = room.otherOf(userId);
        socketRegistry.sendTo(partnerId, Packet.of(Opcodes.CHAT_RECV, toMap(dto)));
        socketRegistry.sendTo(partnerId, Packet.of(Opcodes.UNREAD_COUNT, Map.of(
                "roomId", roomId,
                "count", chatMapper.countUnread(roomId, partnerId))));
        return dto;
    }

    /** 읽음 처리 후 상대에게 영수증 전송. */
    @Transactional
    public void markRead(String userId, String roomId) {
        ChatRoom room = requireMemberRoom(userId, roomId);
        chatMapper.markRead(roomId, userId, LocalDateTime.now());
        socketRegistry.sendTo(room.otherOf(userId), Packet.of(Opcodes.CHAT_READ_RECEIPT, Map.of(
                "roomId", roomId, "readerId", userId)));
    }

    // ── 내부 ────────────────────────────────────────────────

    /**
     * 운영시간(17~06시) 밖이면 막는다. 클라가 화면을 가리는 것만으로는 규칙이 되지 않으므로
     * 서버에서 판정한다(post/garden 도메인과 같은 패턴).
     *
     * <p>거절·나가기·읽음·목록 조회는 막지 않는다 — 이미 벌어진 일을 정리하는 동작이라
     * 시간대와 무관하게 할 수 있어야 한다. 친구 관련 동작도 24시간 예외다.
     */
    private void notifyRoomState(ChatRoom room, String state) {
        Packet packet = Packet.of(Opcodes.ROOM_STATE, Map.of(
                "roomId", room.getId(), "state", state));
        socketRegistry.sendTo(room.getUserA(), packet);
        socketRegistry.sendTo(room.getUserB(), packet);
    }

    private ChatRoom requireMemberRoom(String userId, String roomId) {
        ChatRoom room = chatMapper.selectRoom(roomId);
        if (room == null) {
            throw new ApiException(ErrorCode.CHAT_ROOM_NOT_FOUND, HttpStatus.NOT_FOUND,
                    "대화방을 찾을 수 없어요.");
        }
        if (!room.hasMember(userId)) {
            throw new ApiException(ErrorCode.CHAT_NOT_MEMBER, HttpStatus.FORBIDDEN,
                    "참여 중인 대화방이 아니에요.");
        }
        if ("ENDED".equals(room.getStatus())) {
            throw new ApiException(ErrorCode.CHAT_ROOM_CLOSED, HttpStatus.CONFLICT, "종료된 대화방이에요.");
        }
        return room;
    }

    private ChatRequestEntity requireRequest(String requestId) {
        ChatRequestEntity request = chatMapper.selectRequest(requestId);
        if (request == null) {
            throw new ApiException(ErrorCode.CHAT_REQUEST_NOT_FOUND, HttpStatus.NOT_FOUND,
                    "신청을 찾을 수 없어요.");
        }
        return request;
    }

    private User getUserOrThrow(String userId) {
        User user = userMapper.findById(userId);
        if (user == null) {
            throw new ApiException(ErrorCode.USER_NOT_FOUND, HttpStatus.NOT_FOUND, "사용자를 찾을 수 없습니다.");
        }
        return user;
    }

    /**
     * 받은 신청 전용이다 — 상대는 언제나 {@code fromUser}다.
     * (보낸 신청 탭은 Plan_3에서 없어졌다, ①단계)
     */
    private ChatRequestDto toRequestDto(ChatRequestEntity r, boolean online) {
        return new ChatRequestDto(
                r.getId(), r.getFromUser(), r.getToUser(), r.getMessage(), r.getStatus(),
                r.getPartnerNickname(), age(r.getPartnerBirthYear()), r.getPartnerCountry(),
                photoUrl(r.getPartnerPhotoKey()), r.getCreatedAt(),
                online,
                r.getViewedAt() != null,
                r.getPartnerGender(), r.getPartnerRegion());
    }

    private ChatMessageDto toMessageDto(ChatMessage m) {
        String type = m.getType() == null ? "TEXT" : m.getType();
        return new ChatMessageDto(m.getId(), m.getRoomId(), m.getSenderId(), type, m.getBody(),
                m.getAudioKey() == null ? null : fileStorageService.issueDownloadUrl(m.getAudioKey()),
                m.getAudioDurationMs(),
                photoUrl(m.getImageKey()), m.getImageWidth(), m.getImageHeight(),
                m.getCreatedAt(), m.getReadAt() != null);
    }

    private Map<String, Object> toMap(ChatMessageDto dto) {
        Map<String, Object> map = new HashMap<>();
        map.put("messageId", dto.id());
        map.put("roomId", dto.roomId());
        map.put("senderId", dto.senderId());
        map.put("type", dto.type());
        map.put("body", dto.body());
        // HashMap이라 null을 넣어도 되지만, 받는 쪽이 키 유무로 분기하지 않도록 항상 넣는다.
        map.put("audioUrl", dto.audioUrl());
        map.put("audioDurationMs", dto.audioDurationMs());
        map.put("imageUrl", dto.imageUrl());
        map.put("imageWidth", dto.imageWidth());
        map.put("imageHeight", dto.imageHeight());
        map.put("createdAt", dto.createdAt().toString());
        return map;
    }

    private Integer age(Integer birthYear) {
        return birthYear == null ? null : sessionTime.nowKst().getYear() - birthYear;
    }

    private String photoUrl(String photoKey) {
        return photoKey == null ? null : fileStorageService.issueDownloadUrl(photoKey);
    }
}
