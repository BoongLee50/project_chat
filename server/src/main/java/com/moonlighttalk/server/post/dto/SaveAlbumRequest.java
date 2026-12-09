package com.moonlighttalk.server.post.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;

import java.util.List;

/**
 * [포스트 앨범 관리] [등록하기](기획서 261207 3-1) — 등록 뒤의 앨범 <b>전체</b>를 슬롯 순서대로 보낸다.
 *
 * <p>칸마다 둘 중 하나: 남겨 둘 기존 사진({@code photoId}) 또는 새로 올린 사진({@code storageKey},
 * {@code /posts/photos:upload-url}로 먼저 올린 것). 목록에 없는 기존 사진은 지워진다. 첫 칸이 TOP이다.
 */
public record SaveAlbumRequest(@NotNull List<@Valid Item> items) {

    public record Item(String photoId, String storageKey) {
    }
}
