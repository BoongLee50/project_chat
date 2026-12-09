package com.moonlighttalk.server.post.mapper;

import com.moonlighttalk.server.post.entity.Post;
import com.moonlighttalk.server.post.entity.PostPhoto;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Mapper
public interface PostMapper {

    Post selectByUserAndDate(@Param("userId") String userId, @Param("sessionDate") LocalDate sessionDate);

    /** 남에게 사진을 내줄 때 주인·메인을 알아야 한다({@code PostPhotoVisibility}). */
    Post selectPostById(@Param("postId") String postId);

    void insertPost(Post post);
    void updatePublishedAt(@Param("postId") String postId, @Param("publishedAt") LocalDateTime publishedAt);

    void incrementReplaceCount(@Param("postId") String postId);

    /** [포스트 앨범 관리] 등록 때 빠진·바뀐 장수만큼 교체(삭제) 횟수를 한 번에 올린다. */
    void addReplaceCount(@Param("postId") String postId, @Param("count") int count);

    /** 슬롯 순서 저장(0 = 1번 칸 = TOP). */
    void updateOrderIdx(@Param("photoId") String photoId, @Param("orderIdx") int orderIdx);

    /**
     * 처음 사진이 들어올 때 공개 시각을 찍는다(이미 공개됐으면 그대로).
     * [포스트 공유하기]가 기획서 261207에서 없어져 사진 등록이 곧 공개다.
     */
    void publishIfUnpublished(@Param("postId") String postId, @Param("publishedAt") LocalDateTime publishedAt);

    /**
     * 오늘 달빛가든에서 받은 좋아요 수(기획 3-1 — "사진 종류와 상관없음").
     * 집계는 {@code post_stats}에 있고 영업일 단위로 초기화된다.
     */
    int selectLikes(@Param("userId") String userId, @Param("sessionDate") LocalDate sessionDate);

    List<PostPhoto> selectPhotos(@Param("postId") String postId);

    PostPhoto selectPhotoById(@Param("photoId") String photoId);

    /**
     * 사진·한마디가 바뀐 시각을 찍는다(V8).
     *
     * <p>내가 스킵한 상대라도 <b>갱신하면 피드에 다시 보여야</b> 하는데(기획 4-1),
     * 그 판정 기준이 이 값이다. post_photos.created_at으로는 삭제·교체를 잡을 수 없다.
     */
    void touchContentUpdatedAt(@Param("postId") String postId);

    /**
     * 대표 사진 지정. {@code photoId}에 null을 주면 해제된다(사진이 하나도 안 남은 경우).
     *
     * <p>FK가 없다 — 순환 캐스케이드를 피하려고 일부러 뺐다(V11). 값의 유효성은 서비스가 지킨다.
     */
    void updateMainPhotoId(@Param("postId") String postId, @Param("photoId") String photoId);

    void insertPhoto(PostPhoto photo);

    void deletePhoto(@Param("photoId") String photoId);

    int countPhotos(@Param("postId") String postId);

    Integer selectMaxOrderIdx(@Param("postId") String postId);
}
