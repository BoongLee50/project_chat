package com.moonlighttalk.server.chat.dto;

/**
 * 대화 신청을 하기 <b>전에</b> 화면이 알아야 하는 것(기획 4-3 img09).
 *
 * <p>다 썼으면 화면이 <b>한마디를 쓰기 전에</b> 이유를 말하고, 입력칸의 글자 수도 여기서 얻는다.
 * 261215 시안부터 팝업에 남은 횟수는 적지 않는다.
 * (기획서 261215 4-3부터 하루 3회 · 18시 초기화 · 루나 없음 — `lunaCost`는 뺐다)
 *
 * <p>🚨 이것은 <b>안내</b>일 뿐 판정이 아니다. 실제 차감·차단은 신청할 때 서버가 다시 본다 —
 * 화면이 "1회 남음"을 들고 있는 사이에 다른 기기에서 다 써 버릴 수 있다.
 *
 * @param freeRemaining 오늘 남은 무료 신청 횟수. {@code unlimited}면 의미 없다
 * @param freePerDay    하루 무료 횟수
 * @param maxLength     한마디 최대 글자 수 — 입력칸이 어디서 멈출지 정한다
 * @param unlimited     프라임·무제한 권리를 가지고 있는가
 */
public record ChatRequestQuotaDto(
        int freeRemaining,
        int freePerDay,
        int maxLength,
        boolean unlimited
) {
}
