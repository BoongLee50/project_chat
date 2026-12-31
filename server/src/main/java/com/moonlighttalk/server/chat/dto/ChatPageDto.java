package com.moonlighttalk.server.chat.dto;

import java.util.List;

/**
 * [대화 목록]·[받은 신청] 한 토막 — 서버가 20개씩 끊어 준다(기획서 261228 6-1 · 6-2).
 * 모양은 친구 목록({@code FriendPageDto})과 같다.
 *
 * @param total  끊기 전 전체 수. 받은 수가 이보다 적으면 더 있다
 * @param newIds 전체 가운데 <b>N마크가 붙은 것</b>의 id(방 · 신청). 탭 숫자는 이 개수다 —
 *               메시지 수가 아니라 <b>사람 수</b>다
 */
public record ChatPageDto<T>(List<T> items, int total, List<String> newIds) {
}
