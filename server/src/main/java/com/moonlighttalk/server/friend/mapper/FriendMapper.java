package com.moonlighttalk.server.friend.mapper;

import com.moonlighttalk.server.friend.entity.FriendPost;
import com.moonlighttalk.server.friend.entity.FriendSummary;
import com.moonlighttalk.server.friend.entity.Friendship;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Mapper
public interface FriendMapper {

    void insert(Friendship friendship);

    Friendship selectById(@Param("id") String id);

    /** 방향과 무관하게 두 사람의 관계 1건(요청 중이든 성립이든). */
    Friendship selectByPairKey(@Param("pairKey") String pairKey);

    void accept(@Param("id") String id, @Param("acceptedAt") LocalDateTime acceptedAt);

    /** 거절·친구삭제는 행 자체를 지운다(status에 REJECTED가 없다 — 02 §1.6). */
    void delete(@Param("id") String id);

    /** 내 친구 목록(ACCEPTED). 필터는 모두 선택. {@code sessionDate}는 "오늘 포스트"를 가르는 날짜다. */
    List<FriendSummary> selectFriends(@Param("userId") String userId,
                                       @Param("sessionDate") LocalDate sessionDate,
                                       @Param("gender") String gender,
                                       @Param("ageMin") Integer ageMin,
                                       @Param("ageMax") Integer ageMax,
                                       @Param("country") String country);

    /** 내가 받은 친구 요청(PENDING). */
    List<Friendship> selectReceivedRequests(@Param("userId") String userId);

    /**
     * 나와 얽힌 관계 <b>전부</b>(요청 중이든 성립이든).
     *
     * <p>대화방 목록의 행마다 [친구]/[친구 신청]/[신청 대기]를 그려야 하는데,
     * 행마다 {@code selectByPairKey}를 부르면 방 수만큼 질의가 나간다. 한 번에 읽어
     * 메모리에서 맞춘다 — 한 사람의 관계는 많아야 수백 건이다.
     */
    List<Friendship> selectAllByUser(@Param("userId") String userId);

    /** 받는 사람이 신청을 처음 열어 본 시각을 남긴다(V27). 이미 있으면 그대로 둔다. */
    int markRequestViewed(@Param("id") String id, @Param("userId") String userId);

    /**
     * 목록 상단 고정/해제(V27) — **[userId] 쪽 칼럼만** 바꾼다. {@code at}이 null이면 해제.
     *
     * @return 바뀐 행 수(0이면 내 친구가 아니거나 아직 성립 전이다)
     */
    int updatePinned(@Param("id") String id, @Param("userId") String userId,
                     @Param("at") LocalDateTime at);

    /**
     * 이 친구의 소식을 봤다고 남긴다(V40) — **[userId] 쪽 칼럼만** 바꾼다.
     *
     * @return 바뀐 행 수(0이면 내 친구가 아니거나 아직 성립 전이다)
     */
    int markFriendSeen(@Param("id") String id, @Param("userId") String userId);

    /** 성립된 친구 수(최대 친구 수 제한 검사용). */
    int countFriends(@Param("userId") String userId);

    /** 친구의 오늘 포스트(공유한 것만). 없으면 null. */
    FriendPost selectTodayPost(@Param("userId") String userId,
                                @Param("sessionDate") LocalDate sessionDate);
}
