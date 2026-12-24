package com.moonlighttalk.server.dailyquestion.dto;

/**
 * [내 한마디 등록](기획서 261011 9-1). 최대 <b>200자</b>(띄어쓰기 포함, 코드포인트), 사진 <b>1장(선택)</b>.
 *
 * <p>길이는 {@code @Size}가 아니라 서비스가 설정값({@code app.daily-question.max-length})으로
 * 판정한다 — 애노테이션에 숫자를 굳히면 설정과 따로 놀고, 기획서가 지정한 문구도 만들 수 없다(④단계).
 *
 * <p><b>글이나 사진 중 하나만 있으면 된다</b>(수정사항 2026-12-24) — 둘 다 없을 때만 서비스가 거절한다.
 * 그래서 {@code body}에 {@code @NotBlank}가 없다(댓글과 같은 처리). 사진만이면 빈 글자로 저장한다.
 */
public record CreateDailyAnswerRequest(
        String body,
        String imageKey
) {
}
