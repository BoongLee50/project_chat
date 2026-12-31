package com.moonlighttalk.server.comment.mapper;

import com.moonlighttalk.server.comment.dto.CommentTarget;
import com.moonlighttalk.server.comment.entity.Comment;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.time.LocalDate;
import java.util.List;

@Mapper
public interface CommentMapper {

    /**
     * {@code viewerId}에게 보이는 댓글(시간순). 트리 정렬은 서비스가 한다 — 깊이가 3까지뿐이다.
     * 무엇이 숨는지는 XML의 {@code visibleToViewer} 한 곳이 정하고 아래 조회들이 함께 쓴다.
     */
    List<Comment> selectByTarget(@Param("targetType") CommentTarget targetType,
                                  @Param("targetId") String targetId,
                                  @Param("viewerId") String viewerId);

    int countByTarget(@Param("targetType") CommentTarget targetType,
                       @Param("targetId") String targetId,
                       @Param("viewerId") String viewerId);

    /** 여러 대상의 댓글 수를 한 번에(목록 화면에서 N+1을 피한다). */
    List<Comment> countByTargets(@Param("targetType") CommentTarget targetType,
                                  @Param("targetIds") List<String> targetIds,
                                  @Param("viewerId") String viewerId);

    /** 답글을 달 부모 댓글 — 없거나 {@code viewerId}에게 숨겨졌으면 null. */
    Comment selectVisibleById(@Param("commentId") String commentId,
                               @Param("viewerId") String viewerId);

    Comment selectById(@Param("commentId") String commentId);

    /** 이 댓글에 이미 답글이 달렸는가 — 댓글 하나에 답글은 하나뿐이다(V30). */
    boolean existsReplyTo(@Param("parentId") String parentId);

    void insert(Comment comment);

    /**
     * 주인이 사라진 댓글 정리(V14).
     *
     * <p>대상이 두 종류가 되며 posts로 걸려 있던 FK가 사라졌다 —
     * 포스트가 지워져도 댓글이 남으므로 배치가 치운다.
     */
    int deleteOrphans(@Param("sessionDate") LocalDate sessionDate);
}
