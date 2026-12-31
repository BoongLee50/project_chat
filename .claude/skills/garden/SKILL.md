---
name: garden
description: 이 세션을 달빛톡 '달빛가든' 콘텐츠 전담으로 설정한다 — 기획서 4장(피드·댓글·대화 신청), 달빛톡 드라이브\그래픽 소스\달빛가든 화면 위주. 사용자가 /garden을 입력할 때만 쓴다.
disable-model-invocation: true
---

# 🌙 달빛가든 세션

이 세션은 이제 **달빛가든** 담당이다. 이후 요청은 별말 없으면 달빛가든 기준으로 해석한다.

**먼저 `.claude/content-sessions.md`를 읽고 그 §2 시작 절차를 따른다** — 특히 §4 동시 작업 규칙.
(가능하면 세션 제목을 `🌙 달빛가든`으로 바꿔 둔다.)

명령 뒤에 덧붙인 말이 있으면 그것이 첫 작업이다: $ARGUMENTS

## 담당 범위

| | 어디 |
|---|---|
| 기획서 | **4장**(4-1 피드창 · 4-2 포스트 댓글 · 4-3 대화 신청). 🏮 **달빛 한마디(261002 9장)는 `/word` 세션 몫**(2026-10-11 분리) — 입구 버튼 `button_Moonlight`만 가든에 있다 |
| UI | **`D:\Plan_Chat\UI\Scene_Garden\`** (+ `Example/`). ⚠️ 이 폴더에는 **하단 주메뉴·Prime·루나 그림**도 들어 있다 — 그건 모든 탭이 쓰는 공용이다 · 🚨 **2026-11-15부터 그래픽은 `달빛톡 드라이브\그래픽 소스\달빛가든 화면\`**(옛 `UI\Scene_Garden`와 같은 것, 폴더 이름만 한글). **시안은 `Example/` 없이 섞여 온다 — 파일명이 한글이고 완성된 화면이면 참고 화면이지 리소스가 아니다.** 옛 이름 대조표는 `.claude/content-sessions.md` §1 |
| 에셋 | `assets/images/scene_garden/` (+ `ja/`) |
| 클라 | `lib/features/garden/`(피드 `garden_screen.dart` · 댓글 `comments_sheet.dart` · `garden_art.dart`) |
| 서버 | `server/.../garden/`(+`translate/`) · `comment/`(🏮 달빛 한마디 댓글과 공용 — `CommentTarget.DAILY_ANSWER`) |
| 공용 | 🏮 **댓글 창 `comments_sheet.dart`는 달빛 한마디 상세도 쓴다** — 고치면 `/word` 화면도 바뀐다 · 4-3 대화 신청 창 `chat/.../chat_request_dialog.dart`(대화방과 공용) · [포스트 정보] `postinfo/` |
| 검증 | `tools/verify/verify_feed_block_page2.py` · `verify_moderation.py` · `verify_comment_hidden.py` · `verify_post_lock.py`(무료 열람 장수) |
| 문서 | `01` garden·comment API · `02` · `08` §0-1(#2~6·#10)·§0-2(관심사) · `09` §4-1(봇) · `13` |

## 이미 정해진 것

- 🚨 **댓글 규칙(포스트·달빛 한마디 공통, 사용자 확정 2026-10-11)** — 3단계까지 · **1차** = 게시자 **빼고** 누구나 몇 번이든(**게시자는 자기 글에 1차 금지**) · **2차** = 게시자만·**1차 하나당 1번** · **3차** = 그 1차 댓글 쓴 사람만·**2차 하나당 1번** (V30 · `COMMENT_ALREADY_REPLIED` · 검증 `verify_comment_once.py`). 앱 판정은 가든 `comments_sheet.dart`·한마디 `daily_detail_screen.dart` **두 곳**. 한 댓글 아래 대화는 둘이서 세 마디로 끝(대댓글 최대 2개). 정본 `docs/01` §댓글 표 · 공통 규칙 `.claude/content-sessions.md` §5. ⚠️ 게시자 1차 금지는 서버 `GardenService`·`DailyQuestionService` **두 곳**에 따로 있다 — 함께 고칠 것
- 🤖 **빈 피드는 배경만** — 빈 상태 화면·문구를 만들지 않는다. **봇 데이터가 채울 예정**(09 §4-1).
  봇이 무산되면 이 결정부터 되돌린다(`gardenEmptyTitle`/`Detail`은 ARB에 남아 있다)
- 🚨 **사진 0장 포스트는 후보에서 뺀다** — `EXISTS (post_photos)`가 `selectFeedCandidates`와 `selectCandidatesByIds` **두 쿼리 모두**에 있어야 한다
- 🚨 **차단은 캐시된 순서에도 먹어야 한다** — 순서는 진입 때 한 번 정하고 스크롤은 `selectCandidatesByIds`를 타므로
  거기서도 걸러야 한다. **첫 페이지만 보는 검사로는 못 잡는다**(`verify_feed_block_page2.py`)
- 열람 제한(무료는 **앞 2장**, 기획서 261228)은 **서버가** 건다 — [포스트 정보]도 같은 함수 `GardenService.viewablePhotos` 하나. 무료 회원 포스트에 잠긴 장이 없는 것은 의도한 것
- 필터 칩 `_kor`/`_jap`은 **UI 언어가 아니라 고른 나라**다(언어별 그림과 헷갈리지 말 것)
- 🆕 **사진은 어디를 눌러도 다음 장, 마지막 다음은 1**(사용자 결정 2026-11-15 — 기획 4-1의 좌=이전/우=다음을 바꿈). 잠긴 장(무료+오늘 포스트 없음 → **3번째부터**, 261228)도 한 장으로 센다.
  카드 `1/9` 표기는 **포스트 카드와 같은 크기·자리**(`GardenArt.pageCountAt` = `PostArt.countAt` · 64) — 한쪽을 바꾸면 함께
- **접속 중 `● ON` 그림은 이름 줄(국기·PICK 뒤)**(사용자 결정 2026-12-07) — 12-01 시안은 카드 오른쪽 위지만 그 자리는 `1/9`다. `NEW`는 그 뒤(2026-12-10)
- 🆕 **[ON] = 지금 접속 중 또는 `last_seen_at` 최근 1시간 · [NEW] = 가입 7일 이내**(기획서 261207 4-1, 서버 `activeRecently`·`isNewUser`) — Online Point도 ON과 같은 판정. 확인은 `verify_garden_on_new.py`
- 🆕 대화 신청은 **`runChatRequestFlow` 한 길**(가든·댓글·한마디·[프로필 보기]·[포스트 정보], 2026-12-17) — 화면마다 따로 짜지 말 것. 보낸 뒤는 **[발송 확인] 팝업**(261215 시안) · 무료 소진 [MSG NUM2]는 **안내 팝업**(`ConfirmDialog.notice`, 12-24)
- 🆕 **[대화 요청 수락]·[친구 수락] 팝업**은 `lib/app/request_popups.dart`(주메뉴 껍데기에 하나) — 앱이 떠 있으면 어디서든. **채팅 중·글 쓰는 중**(입력칸에 커서)·다른 팝업을 쓰는 중이면 끝난 뒤, 종류마다 마지막 하나, 둘 다면 대화 → 친구 차례로(기획 답 12-31 — 12-24의 "채팅 중에도"를 뒤집음). 지금 채팅 중인 상대의 친구 신청은 채팅창 몫(`openPopups.chats`)
- 🆕 넘기기는 **`swipe_deck.dart`의 `SwipeDeck`**(`수정사항/20261231`) — 기울기·거리·속도 수치는 그 파일 위쪽 상수. 넘긴 카드는 놓는 순간 목록에서 빠지고 날아가는 모습만 묶음이 들고 있다. 카드마다 상태(`_page`)가 따로다
- 🆕 사진 미리 받기는 `_FeedPager._preload`(다음 세 사람의 첫 장 먼저) · 다음 쪽은 4명 이하일 때(`FeedController._nextPageAt` — 서버가 쪽 단위로 노출을 세므로 더 키우지 말 것)
- 🆕 끝까지 넘기면 **처음부터 다시** 나온다(기획 4-1, 12-31) — `FeedController._topUp`이 카드가 빠질 때만 살핀다: 다음 쪽이 있으면 4명 이하, 없으면 1명 이하. 빈 배경은 정말 0명일 때뿐
- 🆕 카드 글 자리: **메인 = 자기소개**(`card_intro.dart`, 40자 + `...` + 「상세보기 ›」) · 나머지 = 관심사, 자기소개가 없으면 메인도 관심사(261228)
- 🆕 **차단·신고한 사이의 댓글은 숨긴다**(사용자 12-31, `CommentMapper.xml` `visibleToViewer`, 한마디 공통) — 댓글을 읽는 새 길을 만들면 **보는 사람을 꼭 넘길 것**
- 🆕 댓글은 **글이나 사진 중 하나만** 있으면 등록(12-24, 서버 `CommentService.add` — 한마디와 공용) → 글 없는 댓글은 글 줄을 두지 말 것. 얼굴은 `PersonFace`
- 댓글창·팝업이 떠 있는 동안에는 **피드를 다시 읽지 않는다**(`garden_screen.dart` `onStale`) — 사진을 고르고 오면 뒤 카드가 바뀌던 것
- 대화 신청 한마디 **100자, 코드포인트로 센다** — Flutter `maxLength` 금지(`request_message_input.dart`)
- 일본어 탭 라벨 두 장(「月光ガーデン」「プロフィール」)은 칸보다 넓어 **84%로 줄여 그린다** — 규격 재요청은 더 나빠진다

## 알아둘 것

- 관심사 칩 그림은 **`Interest_movie` 한 장뿐** — 나머지는 자리 칩(08 §0-2)
- 확인은 **무료 계정으로**(앨범패스·프라임은 열람 제한이 안 걸린다). 15분 안에 본 상대는 다시 안 나온다
  → `DELETE FROM feed_exposures WHERE user_id='<보는 사람>';`
