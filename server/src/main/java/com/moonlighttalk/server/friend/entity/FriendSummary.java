package com.moonlighttalk.server.friend.entity;

import java.time.LocalDateTime;

/** 친구 목록 한 줄 — 친구 관계 + 상대 프로필 + 상시 대화방 id. */
public class FriendSummary {

    private String friendshipId;
    private String userId;
    private String nickname;
    private Integer birthYear;
    private String gender;
    private String country;
    private String intro;
    private String photoKey;
    private String roomId;
    private LocalDateTime acceptedAt;

    /** 활동 지역 코드 1개(시안은 도시 하나만 보여 준다). 없으면 null. */
    private String region;

    /** 마지막 접속(V16). null이면 한 번도 접속한 적이 없다. */
    private LocalDateTime lastSeenAt;

    /** **내가** 이 친구를 상단에 고정한 시각(V27). null이면 고정 안 함. */
    private LocalDateTime pinnedAt;

    /** **내가** 이 친구의 [친구 포스트 정보]를 마지막으로 연 시각(V40). null이면 새 친구다. */
    private LocalDateTime seenAt;

    /** 오늘 공개한 포스트가 마지막으로 바뀐 시각. 오늘 포스트가 없으면 null. */
    private LocalDateTime postUpdatedAt;

    public LocalDateTime getSeenAt() {
        return seenAt;
    }

    public void setSeenAt(LocalDateTime seenAt) {
        this.seenAt = seenAt;
    }

    public LocalDateTime getPostUpdatedAt() {
        return postUpdatedAt;
    }

    public void setPostUpdatedAt(LocalDateTime postUpdatedAt) {
        this.postUpdatedAt = postUpdatedAt;
    }

    public LocalDateTime getPinnedAt() {
        return pinnedAt;
    }

    public void setPinnedAt(LocalDateTime pinnedAt) {
        this.pinnedAt = pinnedAt;
    }

    public String getFriendshipId() {
        return friendshipId;
    }

    public void setFriendshipId(String friendshipId) {
        this.friendshipId = friendshipId;
    }

    public String getUserId() {
        return userId;
    }

    public void setUserId(String userId) {
        this.userId = userId;
    }

    public String getNickname() {
        return nickname;
    }

    public void setNickname(String nickname) {
        this.nickname = nickname;
    }

    public Integer getBirthYear() {
        return birthYear;
    }

    public void setBirthYear(Integer birthYear) {
        this.birthYear = birthYear;
    }

    public String getGender() {
        return gender;
    }

    public void setGender(String gender) {
        this.gender = gender;
    }

    public String getCountry() {
        return country;
    }

    public void setCountry(String country) {
        this.country = country;
    }

    public String getIntro() {
        return intro;
    }

    public void setIntro(String intro) {
        this.intro = intro;
    }

    public String getPhotoKey() {
        return photoKey;
    }

    public void setPhotoKey(String photoKey) {
        this.photoKey = photoKey;
    }

    public String getRoomId() {
        return roomId;
    }

    public void setRoomId(String roomId) {
        this.roomId = roomId;
    }

    public LocalDateTime getAcceptedAt() {
        return acceptedAt;
    }

    public void setAcceptedAt(LocalDateTime acceptedAt) {
        this.acceptedAt = acceptedAt;
    }

    public String getRegion() {
        return region;
    }

    public void setRegion(String region) {
        this.region = region;
    }

    public LocalDateTime getLastSeenAt() {
        return lastSeenAt;
    }

    public void setLastSeenAt(LocalDateTime lastSeenAt) {
        this.lastSeenAt = lastSeenAt;
    }
}
