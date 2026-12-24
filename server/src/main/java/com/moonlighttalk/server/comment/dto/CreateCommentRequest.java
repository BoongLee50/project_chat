package com.moonlighttalk.server.comment.dto;

/**
 * 댓글 작성. 최대 <b>50자</b>, <b>3단계</b>까지, 이미지 <b>1장</b>(기획 4-2 / 8-2 / 8-3).
 *
 * <p>⚠️ 길이 검사를 {@code @Size}로 하지 않는다. 애노테이션에는 상수만 쓸 수 있어
 * <b>50이 코드에 굳어</b> 설정({@code app.comment.max-length})과 따로 놀고,
 * 걸리면 일반 {@code VALIDATION_FAILED}가 나가 기획서가 지정한
 * <i>"댓글은 50자까지 입력할 수 있어요"</i> 를 만들 수 없다.
 *
 * <p><b>글이나 사진 중 하나만 있으면 된다</b>(수정사항 2026-12-24) — 둘 다 없을 때만
 * {@code CommentService}가 거절한다. 그래서 {@code body}에 {@code @NotBlank}가 없다.
 *
 * @param body     글(사진만 올리면 비거나 null — 빈 글자로 저장)
 * @param parentId 답글을 달 부모 댓글. 1단계 댓글이면 null
 * @param imageKey 업로드를 마친 첨부 이미지의 스토리지 키(선택)
 */
public record CreateCommentRequest(
        String body,
        String parentId,
        String imageKey
) {
}
