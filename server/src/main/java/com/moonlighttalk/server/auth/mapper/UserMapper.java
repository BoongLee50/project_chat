package com.moonlighttalk.server.auth.mapper;

import com.moonlighttalk.server.auth.entity.User;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.time.LocalDate;

@Mapper
public interface UserMapper {

    User findByProvider(@Param("provider") String provider, @Param("providerUid") String providerUid);

    User findById(@Param("id") String id);

    void insert(User user);

    void updateProfile(@Param("id") String id,
                        @Param("nickname") String nickname,
                        @Param("birthYear") Integer birthYear,
                        @Param("birthDate") LocalDate birthDate,
                        @Param("gender") String gender,
                        @Param("country") String country);

    /** 닉네임만 바꾼다 — 새 프로필 UI [닉네임 수정](2026-12-07). */
    void updateNickname(@Param("id") String id, @Param("nickname") String nickname);

    /** 거주 국가만 바꾼다 — 새 프로필 UI [거주 지역 수정](2026-12-07). 지역은 {@code ProfileMapper}가 함께 바꾼다. */
    void updateCountry(@Param("id") String id, @Param("country") String country);

    int countByNickname(@Param("nickname") String nickname);

    /** 약관 동의(V34). 필수 둘은 동의 시각, 선택(광고성 정보 수신)은 여부와 시각. */
    void updateConsents(@Param("id") String id,
                        @Param("termsAgreedAt") java.time.LocalDateTime termsAgreedAt,
                        @Param("privacyAgreedAt") java.time.LocalDateTime privacyAgreedAt,
                        @Param("marketingAgreed") boolean marketingAgreed,
                        @Param("marketingAgreedAt") java.time.LocalDateTime marketingAgreedAt);

    /** 마지막 접속 시각(V16). 하트비트마다가 아니라 눌러서 쓴다 — {@code LastSeenService}. */
    void touchLastSeen(@Param("id") String id, @Param("at") java.time.LocalDateTime at);

    /** 이 사람들 가운데 {@code since} 뒤에 활동한 사람의 id — {@code OnlineStatus}. ids는 비어 있으면 안 된다. */
    java.util.List<String> findIdsSeenSince(@Param("ids") java.util.Collection<String> ids,
                                             @Param("since") java.time.LocalDateTime since);

    /** 지금 로그인 세션 ID(V37) — 한 계정 한 기기. 없으면 null. */
    String findLoginSessionId(@Param("id") String id);

    void updateLoginSessionId(@Param("id") String id, @Param("sid") String sid);
}
