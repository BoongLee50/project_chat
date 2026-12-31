package com.moonlighttalk.server.friend.service;

import com.moonlighttalk.server.post.service.PostPhotoVisibility;
import com.moonlighttalk.server.auth.entity.User;
import com.moonlighttalk.server.auth.mapper.UserMapper;
import com.moonlighttalk.server.auth.service.SessionTimeService;
import com.moonlighttalk.server.chat.entity.ChatRoom;
import com.moonlighttalk.server.chat.mapper.ChatMapper;
import com.moonlighttalk.server.chat.socket.Opcodes;
import com.moonlighttalk.server.chat.socket.Packet;
import com.moonlighttalk.server.chat.socket.SocketRegistry;
import com.moonlighttalk.server.common.exception.ApiException;
import com.moonlighttalk.server.common.response.ErrorCode;
import com.moonlighttalk.server.common.storage.FileStorageService;
import com.moonlighttalk.server.common.text.RequestMessages;
import com.moonlighttalk.server.friend.dto.AcceptFriendResponse;
import com.moonlighttalk.server.friend.dto.FriendDto;
import com.moonlighttalk.server.friend.dto.FriendPageDto;
import com.moonlighttalk.server.friend.dto.FriendPostDto;
import com.moonlighttalk.server.friend.dto.FriendRequestDto;
import com.moonlighttalk.server.friend.entity.FriendPost;
import com.moonlighttalk.server.friend.entity.FriendSummary;
import com.moonlighttalk.server.friend.entity.Friendship;
import com.moonlighttalk.server.friend.mapper.FriendMapper;
import com.moonlighttalk.server.comment.dto.CommentTarget;
import com.moonlighttalk.server.comment.service.CommentService;
import com.moonlighttalk.server.garden.mapper.GardenMapper;
import com.moonlighttalk.server.presence.OnlineStatus;
import com.moonlighttalk.server.store.service.EntitlementService;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

/**
 * 친구 — <b>양방향(상호 동의)</b>. 요청 → 상대가 수락해야 성립한다. (기획서 6장, 02 §1.6)
 *
 * <p>수락하면 두 사람 사이에 <b>상시 대화방</b>({@code chat_rooms.type=FRIEND})이 생긴다.
 * FRIEND 방은 야간 게이트(17~06시)와 무관하게 24시간 유지되고, 종료 배치 대상에서도 빠진다.
 *
 * <p>이미 매칭 대화(MATCH)가 살아있는 상대와 친구가 되면 <b>그 방을 FRIEND로 승격</b>한다.
 * {@code chat_rooms.active_pair_key}가 유니크라 같은 페어의 방을 새로 만들 수 없기도 하고,
 * 나누던 대화를 그대로 이어가는 편이 자연스럽다.
 */
@Service
public class FriendService {

    private final FriendMapper friendMapper;
    private final ChatMapper chatMapper;
    private final UserMapper userMapper;
    private final GardenMapper gardenMapper;
    private final CommentService commentService;
    private final SessionTimeService sessionTime;
    private final OnlineStatus onlineStatus;
    private final EntitlementService entitlementService;
    private final SocketRegistry socketRegistry;
    private final FileStorageService fileStorageService;
    private final PostPhotoVisibility postPhotoVisibility;

    /**
     * 최대 친구 수 — 기획서 7-1 "친구 등록 가능 최대수는 100명"(과금과 무관). 예전 판의 20·30이
     * 다시 갈릴 수 있어 키는 둘 다 남겨 두었다(application.yml). 넘으면 {@code FRIEND_LIMIT_EXCEEDED} —
     * 앱 문구는 기획서 그대로 "친구 목록이 가득 차서 더 이상 추가할 수 없습니다."
     */
    private final int maxFriends;
    private final int maxFriendsPremium;

    /** 친구 신청 한마디의 최대 글자 수 — 대화 신청과 **100자로 통일**(기획사항 2026-09-19). */
    private final int maxRequestMessage;

    public FriendService(FriendMapper friendMapper,
                          ChatMapper chatMapper,
                          UserMapper userMapper,
                          GardenMapper gardenMapper,
                          CommentService commentService,
                          SessionTimeService sessionTime,
                          OnlineStatus onlineStatus,
                          EntitlementService entitlementService,
                          SocketRegistry socketRegistry,
                          FileStorageService fileStorageService,
                          PostPhotoVisibility postPhotoVisibility,
                          @Value("${app.friend.max-count:100}") int maxFriends,
                          @Value("${app.friend.max-count-premium:100}") int maxFriendsPremium,
                          @Value("${app.friend.request-message-max-length:100}")
                          int maxRequestMessage) {
        this.friendMapper = friendMapper;
        this.commentService = commentService;
        this.chatMapper = chatMapper;
        this.userMapper = userMapper;
        this.gardenMapper = gardenMapper;
        this.sessionTime = sessionTime;
        this.onlineStatus = onlineStatus;
        this.entitlementService = entitlementService;
        this.socketRegistry = socketRegistry;
        this.fileStorageService = fileStorageService;
        this.postPhotoVisibility = postPhotoVisibility;
        this.maxFriends = maxFriends;
        this.maxFriendsPremium = maxFriendsPremium;
        this.maxRequestMessage = maxRequestMessage;
    }

    // ── 친구 요청 ───────────────────────────────────────────

    /** 친구 요청. 성공하면 상대에게 소켓으로 도착을 알린다. */
    @Transactional
    public String request(String userId, String targetUserId, String message) {
        // 대화 신청과 **같은 규칙**이다(기획사항 2026-09-19 — 100자 통일 · 줄바꿈 불가).
        String trimmed = RequestMessages.normalize(message);
        if (RequestMessages.length(trimmed) > maxRequestMessage) {
            // 대화 신청처럼 **한도 숫자**를 싣는다 — 예전엔 "message"를 실어 화면이 숫자를 몰랐다.
            throw new ApiException(ErrorCode.VALIDATION_FAILED, HttpStatus.BAD_REQUEST,
                    "친구 신청 한마디가 너무 길어요.", String.valueOf(maxRequestMessage));
        }
        if (userId.equals(targetUserId)) {
            throw new ApiException(ErrorCode.FRIEND_SELF, HttpStatus.BAD_REQUEST,
                    "자신에게는 친구 요청을 보낼 수 없어요.");
        }
        if (userMapper.findById(targetUserId) == null) {
            throw new ApiException(ErrorCode.USER_NOT_FOUND, HttpStatus.NOT_FOUND, "사용자를 찾을 수 없습니다.");
        }
        if (gardenMapper.existsBlockOrReport(userId, targetUserId)) {
            throw new ApiException(ErrorCode.FRIEND_TARGET_BLOCKED, HttpStatus.CONFLICT,
                    "현재 이 사용자에게 친구 요청을 보낼 수 없어요.");
        }

        String pairKey = pairKey(userId, targetUserId);
        Friendship existing = friendMapper.selectByPairKey(pairKey);
        if (existing != null) {
            // 이미 친구인 경우와 응답 대기 중인 경우는 사용자에게 다른 이야기다 — 코드도 나눈다.
            throw "ACCEPTED".equals(existing.getStatus())
                    ? new ApiException(ErrorCode.FRIEND_ALREADY, HttpStatus.CONFLICT,
                            "이미 친구예요.")
                    : new ApiException(ErrorCode.FRIEND_REQUEST_PENDING, HttpStatus.CONFLICT,
                            "이미 친구 요청이 오갔어요. 응답을 기다려 주세요.");
        }
        requireFriendSlot(userId);
        requirePartnerSlot(targetUserId);

        User me = getUserOrThrow(userId);
        Friendship friendship = new Friendship();
        friendship.setId(UUID.randomUUID().toString());
        friendship.setRequesterId(userId);
        friendship.setAddresseeId(targetUserId);
        friendship.setStatus("PENDING");
        friendship.setPairKey(pairKey);
        friendship.setMessage(trimmed == null || trimmed.isEmpty() ? null : trimmed);
        try {
            friendMapper.insert(friendship);
        } catch (DataIntegrityViolationException e) {
            // 같은 순간 상대도 요청을 보낸 경우(pair_key 유니크 위반)
            throw new ApiException(ErrorCode.FRIEND_REQUEST_PENDING, HttpStatus.CONFLICT,
                    "이미 친구 요청이 오갔어요. 응답을 기다려 주세요.");
        }

        push(targetUserId, Packet.of(Opcodes.FRIEND_REQ_INCOMING, Map.of(
                "friendshipId", friendship.getId(),
                "fromUserId", userId,
                "fromNickname", me.getNickname() == null ? "" : me.getNickname()
        )));
        return friendship.getId();
    }

    /** 요청 수락 → 상시 대화방 생성(또는 기존 방 승격). 양쪽에 알린다. */
    @Transactional
    public AcceptFriendResponse accept(String userId, String friendshipId) {
        Friendship friendship = requireFriendship(friendshipId);
        if (!friendship.getAddresseeId().equals(userId)) {
            throw new ApiException(ErrorCode.FRIEND_ACCEPT_NOT_RECEIVER, HttpStatus.FORBIDDEN,
                    "내가 받은 요청만 수락할 수 있어요.");
        }
        if ("ACCEPTED".equals(friendship.getStatus())) {
            throw new ApiException(ErrorCode.FRIEND_ALREADY, HttpStatus.CONFLICT, "이미 친구예요.");
        }
        // 슬롯은 양쪽 모두 확인한다. 요청 시점엔 여유가 있었어도 그 사이에 찼을 수 있다.
        requireFriendSlot(userId);
        requirePartnerSlot(friendship.getRequesterId());

        friendMapper.accept(friendshipId, LocalDateTime.now());
        String roomId = ensureFriendRoom(friendship);

        Packet packet = Packet.of(Opcodes.FRIEND_STATE, Map.of(
                "friendshipId", friendshipId, "state", "accepted", "roomId", roomId));
        push(friendship.getRequesterId(), packet);
        push(friendship.getAddresseeId(), packet);
        return new AcceptFriendResponse(friendshipId, roomId);
    }

    /** 요청 거절 — status에 REJECTED가 없으므로 행을 지운다(다시 요청 가능). */
    @Transactional
    public void reject(String userId, String friendshipId) {
        Friendship friendship = requireFriendship(friendshipId);
        if (!friendship.getAddresseeId().equals(userId)) {
            throw new ApiException(ErrorCode.FRIEND_REJECT_NOT_RECEIVER, HttpStatus.FORBIDDEN,
                    "내가 받은 요청만 거절할 수 있어요.");
        }
        if ("ACCEPTED".equals(friendship.getStatus())) {
            throw new ApiException(ErrorCode.FRIEND_REQUEST_ALREADY_ACCEPTED, HttpStatus.CONFLICT,
                    "이미 친구가 된 요청이에요.");
        }
        friendMapper.delete(friendshipId);

        push(friendship.getRequesterId(), Packet.of(Opcodes.FRIEND_STATE, Map.of(
                "friendshipId", friendshipId, "state", "rejected")));
    }

    /** 보낸 요청 취소. */
    @Transactional
    public void cancel(String userId, String friendshipId) {
        Friendship friendship = requireFriendship(friendshipId);
        if (!friendship.getRequesterId().equals(userId)) {
            throw new ApiException(ErrorCode.FRIEND_CANCEL_NOT_SENDER, HttpStatus.FORBIDDEN,
                    "내가 보낸 요청만 취소할 수 있어요.");
        }
        if ("ACCEPTED".equals(friendship.getStatus())) {
            throw new ApiException(ErrorCode.FRIEND_REQUEST_ALREADY_ACCEPTED, HttpStatus.CONFLICT,
                    "이미 친구가 된 요청이에요.");
        }
        friendMapper.delete(friendshipId);

        push(friendship.getAddresseeId(), Packet.of(Opcodes.FRIEND_STATE, Map.of(
                "friendshipId", friendshipId, "state", "cancelled")));
    }

    // ── 친구 ───────────────────────────────────────────────

    /**
     * 친구 목록 — 상단 고정 &gt; N &gt; 온라인 &gt; 최근 접속(기획서 261228 7-1). 순서·N은 서버가 정한다
     * ({@link FriendListRules}).
     */
    public List<FriendDto> myFriends(String userId, String gender, Integer ageMin,
                                      Integer ageMax, String country) {
        return friendMapper.selectFriends(userId, sessionTime.currentSessionDate(),
                        gender, ageMin, ageMax, country).stream()
                .map(this::toFriendDto)
                .sorted(FriendListRules.FRIENDS)
                .toList();
    }

    /** 친구 목록을 끊어서(기획서 — "서버에서 20개씩"). */
    public FriendPageDto<FriendDto> myFriendsPage(String userId, String gender, Integer ageMin,
                                                   Integer ageMax, String country,
                                                   int offset, int limit) {
        List<FriendDto> all = myFriends(userId, gender, ageMin, ageMax, country);
        return new FriendPageDto<>(
                FriendListRules.slice(all, offset, limit),
                all.size(),
                all.stream().filter(FriendDto::unseen).map(FriendDto::friendshipId).toList());
    }

    /** [친구 포스트 정보]를 열었다 — 내 목록에서 이 친구의 N을 끈다(V40). 상대 쪽은 그대로다. */
    @Transactional
    public void markSeen(String userId, String friendshipId) {
        requireAcceptedMine(userId, friendshipId);
        friendMapper.markFriendSeen(friendshipId, userId);
    }

    /**
     * 목록 상단 고정/해제(기획 7-1 [친구 관리] → [목록 상단 고정]).
     *
     * <p>고정은 <b>내 쪽만</b> 바뀐다 — 상대의 목록에는 영향이 없다. 성립된 친구에게만 걸 수 있다.
     */
    @Transactional
    public void pin(String userId, String friendshipId, boolean pinned) {
        requireAcceptedMine(userId, friendshipId);
        friendMapper.updatePinned(friendshipId, userId, pinned ? LocalDateTime.now() : null);
    }

    /** 받은 신청 — N &gt; 온라인 &gt; 최근 접속(기획서 261228 7-2). */
    public List<FriendRequestDto> receivedRequests(String userId) {
        List<Friendship> requests = friendMapper.selectReceivedRequests(userId);
        Set<String> on = onlineStatus.among(requests.stream().map(Friendship::getRequesterId).toList());
        return requests.stream()
                .sorted(FriendListRules.requests(on))
                .map(f -> toRequestDto(f, on.contains(f.getRequesterId())))
                .toList();
    }

    /** 받은 신청을 끊어서(기획서 — "서버에서 20개씩"). */
    public FriendPageDto<FriendRequestDto> receivedRequestsPage(String userId, int offset, int limit) {
        List<FriendRequestDto> all = receivedRequests(userId);
        return new FriendPageDto<>(
                FriendListRules.slice(all, offset, limit),
                all.size(),
                all.stream().filter(r -> !r.viewed()).map(FriendRequestDto::id).toList());
    }

    /**
     * 친구의 오늘 포스트. (기획서 화면 19)
     *
     * <p><b>친구만</b> 볼 수 있다 — friendshipId로 조회해 내가 그 관계의 당사자인지 확인하므로
     * 남의 포스트를 임의로 들여다볼 수 없다.
     */
    public FriendPostDto todayPost(String userId, String friendshipId) {
        Friendship friendship = requireAcceptedMine(userId, friendshipId);

        String friendId = friendship.otherOf(userId);
        FriendPost post = friendMapper.selectTodayPost(friendId, sessionTime.currentSessionDate());
        if (post == null) {
            throw new ApiException(ErrorCode.FRIEND_NO_TODAY_POST, HttpStatus.NOT_FOUND,
                    "친구가 아직 오늘의 포스트를 공유하지 않았어요.");
        }

        // 주인이 무료로 돌아와 잠근 사진은 친구에게도 안 보인다(기획서 261011 3-1).
        List<String> photoUrls = postPhotoVisibility.publicKeys(post.getPostId()).stream()
                .map(fileStorageService::issueDownloadUrl)
                .toList();

        return new FriendPostDto(
                post.getUserId(),
                post.getNickname(),
                age(post.getBirthYear()),
                post.getCountry(),
                entitlementService.boostedUserIds().contains(friendId),
                onlineStatus.isOn(friendId),
                photoUrls,
                post.getIntro(),
                post.getLikes(),
                commentService.count(CommentTarget.POST, post.getPostId(), userId),
                post.getPublishedAt());
    }

    /** 친구 삭제 — 관계를 지우고 상시 대화방도 닫는다. */
    @Transactional
    public void remove(String userId, String friendshipId) {
        Friendship friendship = requireFriendship(friendshipId);
        if (!friendship.hasMember(userId)) {
            throw new ApiException(ErrorCode.FRIEND_NOT_MINE, HttpStatus.FORBIDDEN,
                    "내 친구 관계가 아니에요.");
        }
        friendMapper.delete(friendshipId);

        ChatRoom room = chatMapper.selectActiveRoomByPairKeyAndType(friendship.getPairKey(), "FRIEND");
        if (room != null) {
            chatMapper.endRoom(room.getId(), LocalDateTime.now());
            push(friendship.otherOf(userId), Packet.of(Opcodes.ROOM_STATE, Map.of(
                    "roomId", room.getId(), "state", "ended")));
        }
        push(friendship.otherOf(userId), Packet.of(Opcodes.FRIEND_STATE, Map.of(
                "friendshipId", friendshipId, "state", "removed")));
    }

    // ── 내부 ────────────────────────────────────────────────

    /**
     * 소켓 알림은 <b>저장이 끝난 뒤에</b> 보낸다(트랜잭션 밖이면 바로).
     *
     * <p>받는 앱은 알림을 받자마자 한마디·목록을 다시 읽는다 — 저장 전에 보내면 아직 없어
     * [친구 수락] 팝업의 한마디 칸이 빈 채로 뜬다(대화 신청 {@code ChatService}와 같은 규칙).
     */
    private void push(String userId, Packet packet) {
        if (!TransactionSynchronizationManager.isSynchronizationActive()) {
            socketRegistry.sendTo(userId, packet);
            return;
        }
        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override
            public void afterCommit() {
                socketRegistry.sendTo(userId, packet);
            }
        });
    }

    /** 상시 대화방 확보 — 살아있는 방이 있으면 FRIEND로 승격, 없으면 새로 만든다. */
    private String ensureFriendRoom(Friendship friendship) {
        ChatRoom existing = chatMapper.selectActiveRoomByPairKey(friendship.getPairKey());
        if (existing != null) {
            if (!"FRIEND".equals(existing.getType())) {
                chatMapper.updateRoomType(existing.getId(), "FRIEND");
            }
            return existing.getId();
        }

        ChatRoom room = new ChatRoom();
        room.setId(UUID.randomUUID().toString());
        room.setUserA(friendship.getRequesterId());
        room.setUserB(friendship.getAddresseeId());
        room.setStatus("ACTIVE");
        room.setType("FRIEND");
        chatMapper.insertRoom(room);
        return room.getId();
    }

    /** 상대의 자리 — 막히는 것은 나지만 이유는 상대에게 있다. 말이 다르므로 코드도 나눈다(기획서 261228 7-1). */
    private void requirePartnerSlot(String partnerId) {
        if (friendMapper.countFriends(partnerId) >= friendLimit(partnerId)) {
            throw new ApiException(ErrorCode.FRIEND_TARGET_LIMIT_EXCEEDED, HttpStatus.CONFLICT,
                    "상대방의 친구 목록이 가득 찼습니다. 나중에 다시 시도해 주세요");
        }
    }

    private int friendLimit(String userId) {
        return Boolean.TRUE.equals(getUserOrThrow(userId).getPremium()) ? maxFriendsPremium : maxFriends;
    }

    private void requireFriendSlot(String userId) {
        int limit = friendLimit(userId);
        if (friendMapper.countFriends(userId) >= limit) {
            // 숫자는 field에 실어 보낸다 — 클라가 ARB placeholder로 조립해야
            // 일본어("友だちは最大N人までです。")처럼 어순이 달라도 문장이 성립한다.
            throw new ApiException(ErrorCode.FRIEND_LIMIT_EXCEEDED, HttpStatus.CONFLICT,
                    "친구는 최대 " + limit + "명까지예요.", String.valueOf(limit));
        }
    }

    /** 내가 당사자인 <b>성립된</b> 친구 관계. */
    private Friendship requireAcceptedMine(String userId, String friendshipId) {
        Friendship friendship = requireFriendship(friendshipId);
        if (!friendship.hasMember(userId)) {
            throw new ApiException(ErrorCode.FRIEND_NOT_MINE, HttpStatus.FORBIDDEN,
                    "내 친구 관계가 아니에요.");
        }
        if (!"ACCEPTED".equals(friendship.getStatus())) {
            throw new ApiException(ErrorCode.FRIEND_NOT_YET, HttpStatus.CONFLICT,
                    "아직 친구가 아니에요.");
        }
        return friendship;
    }

    private Friendship requireFriendship(String id) {
        Friendship friendship = friendMapper.selectById(id);
        if (friendship == null) {
            throw new ApiException(ErrorCode.FRIEND_REQUEST_NOT_FOUND, HttpStatus.NOT_FOUND,
                    "친구 요청을 찾을 수 없어요.");
        }
        return friendship;
    }

    private User getUserOrThrow(String userId) {
        User user = userMapper.findById(userId);
        if (user == null) {
            throw new ApiException(ErrorCode.USER_NOT_FOUND, HttpStatus.NOT_FOUND, "사용자를 찾을 수 없습니다.");
        }
        return user;
    }

    /** 방향과 무관하게 같은 값이 나오도록 정렬해 잇는다. */
    private String pairKey(String a, String b) {
        return FriendRelations.pairKey(a, b);
    }

    private FriendDto toFriendDto(FriendSummary s) {
        return new FriendDto(
                s.getFriendshipId(),
                s.getUserId(),
                s.getNickname(),
                age(s.getBirthYear()),
                s.getGender(),
                s.getCountry(),
                s.getIntro(),
                photoUrl(s.getPhotoKey()),
                s.getRoomId(),
                onlineStatus.isOn(s.getUserId(), s.getLastSeenAt()),
                s.getRegion(),
                s.getLastSeenAt(),
                s.getAcceptedAt(),
                s.getPinnedAt() != null,
                FriendListRules.unseen(s.getSeenAt(), s.getPostUpdatedAt()),
                s.getPinnedAt());
    }

    private FriendRequestDto toRequestDto(Friendship f, boolean online) {
        return new FriendRequestDto(
                f.getId(), f.getRequesterId(), f.getAddresseeId(), f.getStatus(),
                f.getPartnerNickname(), age(f.getPartnerBirthYear()), f.getPartnerGender(),
                f.getPartnerCountry(),
                photoUrl(f.getPartnerPhotoKey()), f.getMessage(),
                online, f.getCreatedAt(),
                f.getViewedAt() != null);
    }

    private Integer age(Integer birthYear) {
        return birthYear == null ? null : sessionTime.nowKst().getYear() - birthYear;
    }

    private String photoUrl(String photoKey) {
        return photoKey == null ? null : fileStorageService.issueDownloadUrl(photoKey);
    }
}
