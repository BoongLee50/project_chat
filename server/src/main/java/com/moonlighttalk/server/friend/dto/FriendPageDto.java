package com.moonlighttalk.server.friend.dto;

import java.util.List;

/**
 * [친구 목록]·[받은 신청] 한 토막 — 서버가 20개씩 끊어 준다(기획서 261228 7-1 · 7-2).
 *
 * @param total  끊기 전 전체 수. 받은 수가 이보다 적으면 더 있다
 * @param newIds 전체 가운데 <b>N마크가 붙은 것</b>의 friendshipId. 탭 숫자는 이 개수다 —
 *               앱이 받은 토막에서 세면 아직 안 읽어 온 N이 빠진다
 */
public record FriendPageDto<T>(List<T> items, int total, List<String> newIds) {
}
