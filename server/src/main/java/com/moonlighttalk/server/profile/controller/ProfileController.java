package com.moonlighttalk.server.profile.controller;

import com.moonlighttalk.server.common.security.CurrentUserId;
import com.moonlighttalk.server.profile.dto.*;
import com.moonlighttalk.server.profile.service.ProfileService;
import jakarta.validation.Valid;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.*;

/** 01 문서 §1.2 온보딩 / 프로필 */
@RestController
public class ProfileController {

    private final ProfileService profileService;

    public ProfileController(ProfileService profileService) {
        this.profileService = profileService;
    }

    @GetMapping("/profile/nickname:check")
    public NicknameCheckResponse checkNickname(@RequestParam String value) {
        return profileService.checkNickname(value);
    }

    @PostMapping("/profile")
    public void createProfile(@CurrentUserId String userId, @Valid @RequestBody CreateProfileRequest request) {
        profileService.createProfile(userId, request);
    }

    @GetMapping("/me")
    public MeResponse me(@CurrentUserId String userId) {
        return profileService.getMe(userId);
    }

    @PostMapping("/me/profile-photo:upload-url")
    public UploadUrlResponse issueProfilePhotoUploadUrl(
            @CurrentUserId String userId,
            @RequestParam(defaultValue = MediaType.IMAGE_JPEG_VALUE) String contentType) {
        return profileService.issueProfilePhotoUploadUrl(userId, contentType);
    }

    @PutMapping("/me/profile-photo")
    public void registerProfilePhoto(@CurrentUserId String userId, @RequestBody RegisterProfilePhotoRequest request) {
        profileService.registerProfilePhoto(userId, request.storageKey());
    }

    /**
     * 자유 사진(메인) 등록·제거 — 얼굴 사진과 같은 모양(V28). 업로드 URL은
     * {@code /me/profile-photo:upload-url}을 함께 쓴다(둘 다 같은 {@code profile/} 경로다).
     */
    @PutMapping("/me/profile-main-photo")
    public void registerProfileMainPhoto(@CurrentUserId String userId, @RequestBody RegisterProfilePhotoRequest request) {
        profileService.registerProfileMainPhoto(userId, request.storageKey());
    }

    @PutMapping("/me/interests")
    public void updateInterests(@CurrentUserId String userId, @Valid @RequestBody InterestsRequest request) {
        profileService.updateInterests(userId, request.codes());
    }

    @PutMapping("/me/intro")
    public void updateIntro(@CurrentUserId String userId, @Valid @RequestBody IntroRequest request) {
        profileService.updateIntro(userId, request.intro());
    }

    @PutMapping("/me/regions")
    public void updateRegions(@CurrentUserId String userId, @Valid @RequestBody RegionsRequest request) {
        profileService.updateRegions(userId, request.codes());
    }

    /** 닉네임 변경 — 가입 때(STEP 5)와 같은 규칙(2~10자 · 형식 · 중복 · 금지어). 기획서 261128 "앱내 [프로필]에서 변경 가능". */
    @PutMapping("/me/nickname")
    public void updateNickname(@CurrentUserId String userId, @Valid @RequestBody NicknameRequest request) {
        profileService.updateNickname(userId, request.nickname());
    }

    /** 거주 국가 + 세부 지역 한 곳을 함께 바꾼다(새 프로필 UI [거주 지역 수정], 2026-12-07). */
    @PutMapping("/me/residence")
    public void updateResidence(@CurrentUserId String userId, @Valid @RequestBody ResidenceRequest request) {
        profileService.updateResidence(userId, request.country(), request.code());
    }

    @GetMapping("/users/{id}/profile")
    public PublicProfileResponse userProfile(@PathVariable String id) {
        return profileService.getPublicProfile(id);
    }
}
