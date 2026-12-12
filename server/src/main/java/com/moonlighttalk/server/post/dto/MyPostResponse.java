package com.moonlighttalk.server.post.dto;

import java.time.LocalDate;
import java.util.List;

/**
 * 오늘의 포스트 화면 상태(기획서 3-1).
 *
 * <p>Plan_3에서 **운영시간 게이트와 등록 창(1시간)이 폐지**되며 `gateOpen`·`remainingUploadSeconds`·
 * `uploadUnlimited`가 사라졌다. 이제 언제든 등록할 수 있고, 유·무료 차이는 **장수와 교체 횟수**뿐이다.
 *
 * @param photos           슬롯 순서(<b>1번 칸 = 메인(TOP)</b>, 나머지는 사용자가 정한 순서 — 기획서 261207)
 * @param mainPhotoId      달빛가든에 노출할 대표 사진. 사진이 없으면 null
 * @param likes            오늘 달빛가든에서 받은 좋아요 수(기획 3-1)
 * @param comments         오늘 내 포스트에 달린 댓글 수
 * @param maxPhotos        등록 가능한 최대 사진 수 — <b>무료·유료 같다</b>(`app.post.max-photos-pass`, 기획서 261207 12-12 3-1)
 * @param replaceRemaining 남은 사진 교체 횟수(`app.post.replace-limit-*`)
 * @param replaceLimit     하루 교체(삭제) 횟수 한도 — 앱이 "다 썼다" 문구에 넣는다([포스트 앨범 관리], 2026-12-09)
 * @param publicPhotos     남에게 보이는 장수(무료 `max-photos-free` 2 · 유료 9) — 앞에서 이만큼 공개, 그 뒤 칸은 자물쇠
 */
public record MyPostResponse(
        LocalDate sessionDate,
        List<PostPhotoDto> photos,
        String mainPhotoId,
        boolean published,
        int likes,
        int comments,
        int maxPhotos,
        int replaceRemaining,
        int replaceLimit,
        int publicPhotos
) {
}
