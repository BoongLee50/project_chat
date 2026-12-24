# tools — 검증·기획서 도구

> 여기 있는 것은 **앱이 쓰는 코드가 아니다.** 규칙이 정말 그대로 도는지 확인하는 도구다.
>
> 왜 저장소에 두는가: 예전에는 이런 스크립트를 `scratchpad/`에 두고 커밋하지 않았다.
> 그래서 다른 기기가 받으면 **문서만 스크립트를 가리키고 실물은 없었다**
> (`docs/09`에 *"`verify_garden.py`는 저장소에 없다"* 는 하소연이 남아 있었다).
> 규칙을 확인하는 방법은 규칙만큼 오래 남아야 한다.

## build/ — 빌드해서 드라이브 `빌드` 폴더에 올리기

```bash
python tools/build/publish_build.py              # 빌드(릴리스 · 목 로그인 · AWS 서버) → 올리기 → 최대 5개 정리
python tools/build/publish_build.py --no-build   # 이미 만든 app-release.apk만 올리기
python tools/build/publish_build.py --dry-run    # 무엇을 올리고 지울지 보기만
```

사용자 결정(2026-12-12): 빌드하면 드라이브 `달빛톡/빌드`에 `YYYYMMDD-N.apk`로 올려 구글 드라이브에 자동으로 들어가게 한다. **최대 5개** — 6개째가 되면 가장 오래된 것(이름의 날짜 → N 순) 하나를 지운다. 이름 규칙에 안 맞는 파일은 건드리지 않는다. 바로 앞 빌드와 바이트까지 같으면 올리지 않는다. 경로는 `MOONLIGHT_BUILD_DIR`로 바꾼다.

## verify/ — 규칙이 그대로 도는가

로컬 스택이 떠 있어야 한다(`docs/07` §2-2 루틴):
MariaDB 기동 → `cd server && ./gradlew bootRun --args='--spring.profiles.active=local'`.

```bash
python tools/verify/verify_moderation.py
python tools/verify/verify_feed_block_page2.py
python tools/verify/verify_talk_room.py
python tools/verify/verify_friend.py
```

| 파일 | 무엇을 지키는가 |
|---|---|
| `verify_moderation.py` | 받은 신청 **14일 무응답 만료**(대화·친구) · **만료 ≠ 거절**(만료 뒤 재신청 가능) · 신고·차단이 **양방향으로** 신청을 닫는다 · 차단당한 쪽 가든·[포스트 정보]에서도 사라진다 |
| `verify_feed_block_page2.py` | 🚨 **순서가 정해진 뒤 차단해도 2페이지에서 사라지는가.** 첫 페이지만 보는 검사로는 절대 못 잡는 회귀다 |
| `verify_talk_room.py` | 대화방 개편(V26): 신청 한마디 **100자**(대화·친구) · 이모지·공백을 **코드포인트**로 · 줄바꿈 → 공백 · 받은 신청 `viewed`(받는 사람만 찍힘) · 미리보기는 마지막 **글**·시각은 마지막 **메시지** · 받은 신청 번역 **무료** |
| `verify_friend.py` | 친구 개편(V27): 목록 순서 **고정 > 신규 7일 > (온라인) > 최근 접속** · 7일 경계 · 🚨 **고정은 보는 사람마다 따로** · pin/unpin(남의 관계 403 · 대기 중 409) · **끊었다 다시 친구 → 옛 고정 없음** · 받은 친구 신청 `viewed`(받는 사람만 찍힘) |
| `verify_comment_once.py` | 댓글 규칙(포스트·한마디 공통, V30): 게시자 1차 금지 · 1차는 몇 번이든 · 2차는 게시자만·**1차 하나당 1번** · 3차는 1차 쓴 사람만·**2차 하나당 1번** · 4차 없음 · 🚨 **동시에 두 번 보낸 답글은 하나만**(DB 유니크 → 500 아닌 409) |
| `_common.py` | 목 로그인 · SQL · 검사 집계 |

**local 프로필에서만 돈다** — 목 로그인(`app.auth.social.mock.enabled`)과 배치 수동 실행
(`app.scheduler.dev-trigger-enabled`)이 켜져 있어야 한다. 운영에서는 둘 다 꺼져 있다.

접속 정보는 환경변수로 바꿀 수 있다:
`VERIFY_BASE` · `VERIFY_MYSQL` · `VERIFY_DB_USER` · `VERIFY_DB_PASS` · `VERIFY_DB_NAME`.

### 🚨 이 검사들을 쓸 때 조심할 것

- **배치는 개발 DB 전체를 본다.** 만료 건수를 `==`로 세면 남의 오래된 신청이 함께 정리되며
  틀린다 — `>=`로 볼 것(함정 #61).
- **가든은 한 페이지만 보면 안 된다.** 오늘 공유한 사람이 여럿이면 찾는 사람이 2페이지로 밀려
  **버그가 없는데도 실패**한다. `verify_moderation.py`의 `garden_of()`는 끝까지 훑는다.
- **18시가 지나면 후보가 빈다**(그날 공유한 사람이 아직 없어서다). 스크립트가
  `publish_post()`로 직접 만들어 두므로 시간과 무관하게 돈다.
- 🚨 **`publish_post()`로 만든 포스트는 스크립트가 끝나면 지워진다**(2026-10-11, 실패·예외로 끝나도).
  검증 계정은 이름도 사진 파일도 없어서, 남겨 두면 **그날 실제 가든에 검은 카드로 깔린다** —
  `verify_feed_block_page2.py`가 남긴 15장이 임시 유저 40명을 가려 "가든이 어둡고 비었다"로 보였다.
  끝난 뒤 DB를 봐야 하면 `VERIFY_KEEP_POSTS=1`. 포스트를 `publish_post()` 없이 직접 넣는 검증은 **스스로 치울 것**
  (`verify_post_lock.py`는 끝에서 `reset()`으로 치운다).

## spec/ — 전달본 리소스 비교

```bash
python tools/spec/compare_ui_delivery.py               # 기본: 달빛톡 드라이브의 그래픽 소스(구글 드라이브 데스크톱 앱)
python tools/spec/compare_ui_delivery.py "<다른 경로>"  # 드라이브 글자가 다른 기기
```

🚨 **기획은 같은 이름으로 내용만 살짝 바꿔 보내기도 한다.** "그 해시가 에셋 어딘가에 있나"로는
못 잡는다 — 이 도구는 **같은 이름끼리** 맞대서 `같음` / `🔴 이름 같고 다름`(규격·바뀐 영역) /
`🆕 새 그림` / `저장소에만`으로 나눈다. 이름 규칙(`_jap`→`ja/`, `_kor`→원문, 공백→밑줄)은
09-14 들여오기와 같다. 새 전달본을 받으면 **들이기 전에 먼저** 돌릴 것.

🚨 **2026-11-15부터 전달 폴더는 `그래픽 소스`이고 폴더 이름이 한글이다** — 한글 폴더는 소문자·밑줄 규칙으로 저장소 경로가 안 나오므로
도구 안의 **`KOREAN_DIRS`** 표가 짝을 지어 준다(저장소는 옛 `scene_*` 그대로). 짝이 없는 새 폴더는 `⚠️ 짝 없음`으로 나온다 → 표에 한 줄.
**시안(한글 파일명 — 좌표값·참고화면·샘플)은 도구가 건너뛴다**(`is_mockup`). `상점 화면 (구버전)`은 통째로 건너뛴다(`SKIP_DIRS`).
🚨 **같은 그림은 한 벌만**(2026-11-15) — 도구의 **`SHARED`** 표가 "전달본의 이 자리 → 실제로 쓰는 공용 한 벌"이다.
공용 그림이 한 폴더에서만 바뀌어 오면 `🟠 공용 그림 다름`(고치면 쓰는 화면 전부 바뀐다), 새 그림이 이미 다른 곳에 있으면
`🆕 … ⚠️ 같은 그림이 이미 있다: <경로>`(들이지 말고 SHARED에 한 줄)로 알려 준다 — **세션이 모든 리소스를 뒤질 필요가 없다.**

⚠️ 픽셀 비교는 `getbbox(alpha_only=False)`로 한다 — 기본값은 RGBA에서 **알파만** 봐서
색만 바뀐 그림을 "픽셀 동일"로 잘못 말한다(만들다가 실제로 걸렸다).

## spec/ — 기획서 비교

```bash
# 본문 전체 비교 (달라진 줄이 곧 할 일이다)
python tools/spec/diff_docx_text.py "<옛 기획서.docx>" "<새 기획서.docx>"

# 어느 화면 그림이 교체됐는가
python tools/spec/diff_docx_text.py "<옛.docx>" "<새.docx>" --media

# 본문만 뽑기
python tools/spec/diff_docx_text.py "<기획서.docx>" --dump out.txt
# 🚨 새 판이 오면 바로 뽑아 tools/spec/text/<판>.txt 로 커밋 — 드라이브는 옛 판 docx를 지운다(2026-12-09).
#    옛 판과는 이 텍스트끼리 difflib으로 비교한다.
```

🚨 **기획서를 새로 받으면 화면·이미지만 보지 말 것.**
`260906`판에서 **아홉 줄**이 달라졌는데, 화면 위주로 본 세션은 **네 줄로 기록**했고
6-1·6-2에 조용히 늘어난 다섯 줄(**받은 신청 14일 만료**, 신고·차단 시 목록 삭제)을 놓쳤다.
이 도구면 몇 초다. 정본은 **달빛톡 드라이브 `기획서\`에서 가장 최근 `.docx`**(2026-11-28부터 — 경로는 `.claude/content-sessions.md` §1 머리) + 같은 날의
**`YYYY-MM-DD 기획사항.txt`**(기획서보다 우선)다. 파일명이 계속 바뀐다 —
`수정2` → `260906` → `260919`. 리소스 전달본은 **달빛톡 드라이브 `그래픽 소스\`**(2026-11-15부터 — 그 전엔 `UI\Scene_*`).
⚠️ `기획사항.txt`는 **CP949(윈도우 한글)** 로 온다 — `iconv -f cp949 -t utf-8`로 읽을 것.

## demo/ — 화면을 눈으로 보기 위한 데이터

| 파일 | 무엇 |
|---|---|
| `demo/demo_talk.sql` | 대화방 UI 확인용. **[LINE] 목 로그인 계정**에게 대화 3칸(안 읽음 `N` · 일본어 글 · 음성 뒤 글 미리보기 · 사진 없는 빈 칸) + 받은 신청 2칸(안 열어 본 일본어 · 열어 본 한국어). 전부 `demo-` 접두어, 다시 돌리면 먼저 비운다 |
| `demo/demo_friend.sql` | 친구 화면 확인용. 같은 계정에게 친구 5(고정 1 · 신규 `N` 1 · 접속 시각 셋 · 사진 없음 1 · 일본어 소개) + 받은 친구 신청 2(안 열어 봄 · 열어 본 일본어). 전부 `demo-f` 접두어. 수락해 보며 생긴 친구 대화방까지 CLEANUP이 지운다 |
| `demo/seed_users.py` | **임시 유저 40명**(한남·한여·일남·일여 각 10, 나이 18~44 랜덤) — 전원 얼굴 사진(`photo_key`)·자유 사진(`main_photo_key`)·**오늘 공유한 포스트 1~9장**(사람마다 다름, 3장부터는 앨범 패스도 — 없으면 남에게 2장만 보인다)·소개·관심사·지역. 사진은 `people_photos.py`의 실사. 전부 `temp-` 접두어.
📌 **관계는 붙이지 않는다**(대화·친구는 각 콘텐츠 작업에서 직접 만든다 — 2026-10-04). 붙이려면 `--ties`(대화 6·신청 4·친구 8·친구 신청 4).
📌 **다시 돌려도 유저를 지우지 않는다** — 있는 사람은 그대로, 오늘 포스트만 채운다(그들과 만든 관계가 안 날아가게). 처음부터는 `--reset`, 지우기는 `--clean`.
🚨 **포스트는 KST 18:00 배치에 지워진다 — 다음 날 가든이 비면 옵션 없이 다시 돌릴 것**(AWS 테스트 서버는 18:02에 `deploy/seed_daily.py`가 알아서 채운다) |
| `demo/temp_received_requests.sql` | 받은 **대화** 신청 10칸 — 임시 유저 10명 → Nari(LINE)·테스(KAKAO) 둘 모두에게 같은 글. 먼저 `seed_users.py` |
| `demo/temp_friend_requests.sql` | 받은 **친구** 신청 10칸 — 같은 방식. 다시 돌리면 **대기 중인 것만** 갈아끼운다(폰에서 수락한 친구·고정은 그대로). 먼저 `seed_users.py` |
| `demo/people_photos.py` + `.json` | 임시 유저 50명의 **실사 인물 사진**을 `uploads/seed/people/`에 받는다(없는 것만). 🚨 **실존 인물이 아닌 AI 가상 인물**만 쓴다 — Hugging Face `willalexm/synthetic-identity-faces`(CC BY 4.0). 누가 어느 장면을 쓰는지는 `.json`. 서버가 요청 수를 제한해 처음엔 몇 분 걸린다 |

```bash
python tools/demo/seed_users.py         # 임시 유저 40명(사진까지) · 다음 날은 다시 돌려 오늘 포스트만 채움 · --reset / --clean / --ties
mysql -umoonlighttalk -pmoonlighttalk moonlighttalk --default-character-set=utf8mb4 < tools/demo/temp_received_requests.sql
mysql -umoonlighttalk -pmoonlighttalk moonlighttalk --default-character-set=utf8mb4 < tools/demo/temp_friend_requests.sql
python tools/demo/people_photos.py      # 사진이 없을 때 한 번(seed_users.py는 알아서 부른다)
mysql -umoonlighttalk -pmoonlighttalk moonlighttalk --default-character-set=utf8mb4 < tools/demo/demo_talk.sql
mysql -umoonlighttalk -pmoonlighttalk moonlighttalk --default-character-set=utf8mb4 < tools/demo/demo_friend.sql
```

⚠️ 검증(`verify/`)과 달리 **일부러 남겨 두는 데이터**다. 다 봤으면 파일 맨 위 CLEANUP 블록만 돌려 지울 것.
사진은 `server/server/uploads/seed/`를 쓰는데 이 폴더는 저장소에 없다(gitignore) — 없으면 사진 칸만 빈다. `people_photos.py`로 받을 것.
