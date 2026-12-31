---
name: talk
description: 이 세션을 달빛톡 '대화방' 콘텐츠 전담으로 설정한다 — 기획서 6장(대화 목록·받은 신청), 달빛톡 드라이브\그래픽 소스\대화방 화면 위주. 사용자가 /talk를 입력할 때만 쓴다.
disable-model-invocation: true
---

# 💬 대화방 세션

이 세션은 이제 **대화방**(대화 목록·받은 신청) 담당이다. 💌 **채팅창(5장)은 `/chat` 세션 몫**(2026-10-25 분리). 이후 요청은 별말 없으면 대화방 기준으로 해석한다.

**먼저 `.claude/content-sessions.md`를 읽고 그 §2 시작 절차를 따른다** — 특히 §4 동시 작업 규칙.
(가능하면 세션 제목을 `💬 대화방`으로 바꿔 둔다.)

명령 뒤에 덧붙인 말이 있으면 그것이 첫 작업이다: $ARGUMENTS

## 담당 범위

| | 어디 |
|---|---|
| 기획서 | **6장**(6-1 대화 목록 · 6-2 받은 신청). 5장 채팅창은 `/chat`(`Scene_Chat`, 2026-10-25 전달) |
| UI | (옛 자리 `D:\Plan_Chat\UI\Scene_Talk\` — 지웠다) · 🚨 **2026-11-15부터 그래픽은 `달빛톡 드라이브\그래픽 소스\대화방 화면\`**(옛 `UI\Scene_Talk`와 같은 것, 폴더 이름만 한글). **시안은 `Example/` 없이 섞여 온다 — 파일명이 한글이고 완성된 화면이면 참고 화면이지 리소스가 아니다.** 옛 이름 대조표는 `.claude/content-sessions.md` §1 |
| 에셋 | `assets/images/scene_talk/talk_list/` · `application_received/` |
| 클라 | `lib/features/chat/` — 목록 `chat_rooms_screen.dart` · 받은 신청 `received_request_screen.dart` · 좌표 `talk_art.dart`. ⚠️ 같은 폴더의 채팅창(`chat_screen.dart` · 음성 · 이모지)은 `/chat` 몫, `chat_provider`·`chat_api`·`chat_models`와 서버 `chat/`은 **둘이 같이 쓴다** |
| 서버 | `server/.../chat/`(+`socket/` WebSocket) |
| 검증·데모 | `tools/verify/verify_talk_room.py`(34건) · `tools/demo/demo_talk.sql` |
| 문서 | `01` chat API · `02` `chat_*` · `08` §0-1(#11~17) · `07` §4 2026-09-19(6)(기획사항 원문·충돌 결정표) |

🚨 **다른 세션과 같이 쓰는 조각** — `talk_cell.dart`의 `ArtTabs`(친구)·`RedDot`·`timeAgoWithin30Days`(한마디·가든), `RequestDetailArt`·`PopupLockGuide`(친구 상세),
`core/util/paged_list.dart`(20개씩 이어 읽기, 친구). `TalkCell`·`CellGrid`·`CellEmpty`는 2026-12-31부터 대화방만 쓴다. 함께 쓰는 것을 고쳤으면 보고에 적을 것.

## 이미 정해진 것 (되돌리지 말 것)

- 🚫 **`icon_next` 화살표는 쓰지 않는다** — *"뒤로가기 말고는 대화방에는 화살표가 없음!"* 에셋으로 들이지도 않았다.
  전달본 대조에서 계속 🆕로 보이는 것은 정상
- 🚨 **셀을 누르면 확인창 없이 바로 채팅창** — 기획서 6-1의 *"대화방으로 이동할까요?"* 는 **지워질 문장**이다. 되살리지 말 것
- 🚨 **받은 신청 상세는 스크롤하지 않는다** — 사진 칸이 남는 높이를 먹는다(함정 #85)
- 셀(2026-12-31, 기획서 261228) = 2열 큰 사진 카드(`frame_list` 485×663): 왼쪽 위 `ON`/시간 · 오른쪽 위 N · 파란 이름표(이름 8자+나이). 시각은 30일 넘으면 숨김
- **글은 안 읽은 것만** 11자+`…`, 사진·음성은 안 쓴다(N만). 시각은 마지막 "메시지". 받은 신청 카드에는 신청 글이 없다
- 순서는 서버 `ChatListRules`: 안 읽음 > 온라인 > 최근 접속(받은 신청은 프라임이 하루 동안 맨 앞). 20개씩, 탭 숫자 = 안 읽은 **사람** 수
- 받은 신청 `N` = 아직 안 열어 본 신청(V26 `viewed_at`) — **받는 사람이 열 때만** 찍힌다
- 신청 한마디 **100자, 코드포인트** · 받은 신청 번역은 **무조건 무료**(scope `REQUEST`)
- 대화방 수명 **30일 무대화 → `ENDED`**(친구 방도 예외 없음, 무료 번역 자리는 평생 5개 — 돌아오지 않는다)
- 받은 신청 **14일 무응답 → `EXPIRED`**(거절과 다르다 — 재신청 금지가 안 붙는다)

## 알아둘 것

- 채팅창(5장) 리소스는 2026-10-25 `Scene_Chat`으로 왔고 **`/chat` 세션이 맡는다**
- 받은 신청에서 신고·차단은 상세 → [프로필] → `⋯`(2026-12-31 `/chat`이 넣음)
- `[원문보기]`는 번역문이 원문과 다를 때만 보인다 → 개발 중엔 안 보인다. 보려면 `APP_TRANSLATE_PROVIDER=mock`으로 서버 기동
- 실기기 소켓은 `adb reverse tcp:8080 tcp:8080` + `--dart-define=API_BASE_URL=http://localhost:8080`
