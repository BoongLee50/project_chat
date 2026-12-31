---
name: post
description: 이 세션을 달빛톡 '포스트' 콘텐츠 전담으로 설정한다 — 기획서 3장, 달빛톡 드라이브\그래픽 소스\포스트 화면 위주. 사용자가 /post를 입력할 때만 쓴다.
disable-model-invocation: true
---

# 📸 포스트 세션

이 세션은 이제 **포스트** 담당이다. 이후 요청은 별말 없으면 포스트 기준으로 해석한다.

**먼저 `.claude/content-sessions.md`를 읽고 그 §2 시작 절차를 따른다** — 특히 §4 동시 작업 규칙.
(가능하면 세션 제목을 `📸 포스트`로 바꿔 둔다.)

명령 뒤에 덧붙인 말이 있으면 그것이 첫 작업이다: $ARGUMENTS

## 담당 범위

| | 어디 |
|---|---|
| 기획서 | **3장** 포스트 등록(3-1 오늘의 포스트 등록창 · 3-2 등록 프로세스) |
| UI | **`D:\Plan_Chat\UI\Scene_Post\`** (+ `Example/` 시안). 하단 주메뉴·상단 버튼은 `Scene_Garden` · 🚨 **2026-11-15부터 그래픽은 `달빛톡 드라이브\그래픽 소스\포스트 화면\`**(옛 `UI\Scene_Post`와 같은 것, 폴더 이름만 한글). **시안은 `Example/` 없이 섞여 온다 — 파일명이 한글이고 완성된 화면이면 참고 화면이지 리소스가 아니다.** 옛 이름 대조표는 `.claude/content-sessions.md` §1 |
| 에셋 | `assets/images/scene_post/` (+ `ja/`) |
| 클라 | `lib/features/post/` — 화면은 **`home_screen.dart`**(이름이 home이다), 그림 좌표 `post_art.dart` |
| 서버 | `server/.../post/` · `db/migration` V11(메인 사진·9장·삭제 3회) |
| 문서 | `01` post API · `02` `posts`/`post_photos` · `08` §0-1(일본어판 #1·#7~9) · `13` 포스트 화면 |
| 인접 | 부스트·앨범 패스 화면 `store/presentation/screens/boost_screen.dart`·`pass_screen.dart`(👑 **`/shop` 몫** — 버튼만 포스트에 있다) |

## 이미 정해진 것

- 🚨 **댓글 규칙(포스트·달빛 한마디 공통, 사용자 확정 2026-10-11)** — 3단계까지 · **1차** = 게시자 **빼고** 누구나 몇 번이든(**게시자는 자기 글에 1차 금지**) · **2차** = 게시자만·**1차 하나당 1번** · **3차** = 그 1차 댓글 쓴 사람만·**2차 하나당 1번** (V30 · `COMMENT_ALREADY_REPLIED` · 검증 `verify_comment_once.py`). 앱 판정은 가든 `comments_sheet.dart`·한마디 `daily_detail_screen.dart` **두 곳**. 한 댓글 아래 대화는 둘이서 세 마디로 끝(대댓글 최대 2개). 정본 `docs/01` §댓글 표 · 공통 규칙 `.claude/content-sessions.md` §5. ⚠️ 게시자 1차 금지는 서버 `GardenService`·`DailyQuestionService` **두 곳**에 따로 있다 — 함께 고칠 것
- 🚨 **포스트 화면은 스크롤하지 않는다** — 카드가 남은 높이에 정확히 들어차므로 `NeverScrollableScrollPhysics`.
  그래서 **당겨서 새로고침도 없다**(실기기에서 "울렁" 잡힌 것, 함정 #79)
- 영업일은 **KST 18시** 기준(게이트는 폐지됨). 메인 사진이 첫 장, 최대 9장, 삭제 3회
- **포스트 앨범 관리(기획서 261207 3-1 · 12-10 반영)** — 메인 카드 [포스트 앨범 관리] → 앨범 화면(`post_album_screen.dart`) → [사진 편집]. **슬롯 순서 = 메인이 1번 칸, 나머지는 사용자가 정한 순서**(서버 `PostPhotoVisibility.slots` — 가든·[포스트 정보]·친구 포스트도 이 순서) · 카드 [TOP] = 1번으로 옮기기 · 앨범의 X·교체는 **[등록하기] 때 실제로 빠진 장수만큼 삭제 하루 3회에서 깐다**(`PUT /posts/album`, 모자라면 409 · 앱은 미리 세어 그 자리에서 이유) · **공유 단계 없음 — 사진 등록 = 곧 공개**. 추가·교체·[촬영]은 온보딩 STEP 7의 [사진 선택] 창 + [사진 편집](프로필 세션 파일 — 고칠 땐 공용 변경으로 알릴 것). 🚨 화면 확인용 사진을 `seed/…` 키로 넣고 지우면 시드 그림 파일이 지워진다(07 함정 #96)
- **장수(기획서 261207 12-12 다시 저장)** — 등록·편집은 **무료·유료 모두 9장**(`max-photos-pass`). 다른 건 남에게 보이는 장수뿐: 무료 2(`max-photos-free`) · 유료 9. 앱은 `MyPost.maxPhotos`(등록 한도)와 `publicPhotos`(공개 장수 = 자물쇠 시작 칸)를 따로 본다
- **앨범 9칸 끌기(수정사항 20261231)** — 0.2초에 집히고 손끝 30dp 흔들림까지 봐준다(폰 기본 8dp라 안 잡혔다). TOP·자물쇠는 칸에, X는 사진에 붙는다. 시험 `post_album_drag_test`는 폰의 `gestureSettings`를 넣고 돈다
- **메인 카드 빈 칸(수정사항 20261212)** — 등록한 사진 뒤에 빈 칸 **하나**만(새 사진은 맨 뒤에 붙으므로). 빈 칸을 누르면 바로 사진 넣기. 문구는 임시로 「사진을 추가해주세요」(ARB `homeEmptySlotHint`, 배경은 글자를 지운 `back_nopost_blank.jpg`) — 정식 문구는 나중 기획안(수정사항 20261224)
- `back_nopost_kor`/`_jap`은 **언어별 빈 상태 그림**이다(국가 아님) → 원문은 그대로, 일본어는 `ja/`
- 🚨 **공유 뒤 사진을 다 지운 포스트**는 가든 후보에서 빠진다(`EXISTS post_photos`) — 사진 삭제 흐름을 바꾸면 가든 세션에 알릴 것

## 알아둘 것

- 일본어판 그림 대기 4장: `title_post` · `button_postalbum` · `button_boost` · `button_postmake`(08 §0-1)
- 18시가 지나면 그날 공유한 사람이 없어 가든이 비는 것은 정상 — 검증용 공유는 `tools/verify/_common.py`의 `publish_post()`
