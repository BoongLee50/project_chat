package com.moonlighttalk.server.post.controller;

import com.moonlighttalk.server.common.security.CurrentUserId;
import com.moonlighttalk.server.post.dto.MyPostResponse;
import com.moonlighttalk.server.post.dto.RegisterPhotoRequest;
import com.moonlighttalk.server.post.dto.SaveAlbumRequest;
import com.moonlighttalk.server.post.dto.UploadUrlResponse;
import com.moonlighttalk.server.post.service.PostService;
import jakarta.validation.Valid;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.*;

/** 01 문서 §1.3 오늘의 포스트 */
@RestController
public class PostController {

    private final PostService postService;

    public PostController(PostService postService) {
        this.postService = postService;
    }

    @GetMapping("/posts/me")
    public MyPostResponse myPost(@CurrentUserId String userId) {
        return postService.getMyPost(userId);
    }

    @PostMapping("/posts/photos:upload-url")
    public UploadUrlResponse issueUploadUrl(
            @CurrentUserId String userId,
            @RequestParam(defaultValue = MediaType.IMAGE_JPEG_VALUE) String contentType) {
        return postService.issuePhotoUploadUrl(userId, contentType);
    }

    @PostMapping("/posts/photos")
    public void registerPhoto(@CurrentUserId String userId, @Valid @RequestBody RegisterPhotoRequest request) {
        postService.registerPhoto(userId, request.storageKey());
    }

    @DeleteMapping("/posts/photos/{photoId}")
    public void deletePhoto(@CurrentUserId String userId, @PathVariable String photoId) {
        postService.deletePhoto(userId, photoId);
    }

    /** [포스트 앨범 관리] [등록하기] — 앨범 전체(순서·추가·교체·삭제)를 한 번에(기획서 261207 3-1). */
    @PutMapping("/posts/album")
    public void saveAlbum(@CurrentUserId String userId, @Valid @RequestBody SaveAlbumRequest request) {
        postService.saveAlbum(userId, request);
    }

    /** 대표 사진 지정([TOP] 버튼). 그 사진이 1번 칸으로 옮겨 간다. 달빛가든에 이 사진이 노출된다. */
    @PostMapping("/posts/photos/{photoId}:main")
    public void setMainPhoto(@CurrentUserId String userId, @PathVariable String photoId) {
        postService.setMainPhoto(userId, photoId);
    }


    /** 🗑 앱은 더 안 부른다 — 기획서 261207에서 [포스트 공유하기]가 없어져 사진 등록이 곧 공개다. 옛 앱 호환으로 남긴다. */
    @PostMapping("/posts:publish")
    public void publish(@CurrentUserId String userId) {
        postService.publish(userId);
    }
}
