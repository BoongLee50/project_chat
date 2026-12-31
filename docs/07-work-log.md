# 달빛톡 — 작업 로그 & 인수인계 (WORK LOG)

> **이 문서의 목적**: 여러 기기 / 여러 AI 세션(Claude)에서 **같은 맥락으로 이어서 작업**하기 위한 단일 진입점.
> 새 기기·새 세션에서 작업을 시작하면 **이 문서를 먼저 읽고**, §1(현재 상태) → §2(재개 절차) 순으로 따라온 뒤,
> **무엇을 어떻게 할지는 [09 인수인계](09-next-task-handoff.md)** 를 볼 것.
> 작업을 진행하면 **§4에 세션 로그를 추가**하고 [04 로드맵](04-progress-and-roadmap.md)도 함께 갱신할 것.

문서 지도
| 문서 | 내용 |
|------|------|
| [01](01-protocol-api-spec.md) | REST/WebSocket API 명세 (클라·서버 계약) |
| [02](02-db-schema.md) | DB 스키마 (MariaDB + Redis(선택)) |
| [03](03-flutter-structure.md) | Flutter 구조 |
| [04](04-progress-and-roadmap.md) | 진행 현황·남은 작업·미결정 사항 |
| [05](05-server-structure.md) | Spring Boot 서버 구조 |
| [06](06-dev-environment-setup.md) | 개발 환경 세팅(기기별 1회) |
| [08](08-assets-checklist.md) | 리소스(이미지·아이콘) 체크리스트 — 디자이너 전달용 |
| [09](09-next-task-handoff.md) | **다음 작업 인수인계** — 바로 다음에 할 작업 한 건의 배경·설계·순서 |
| [10](10-open-questions.md) | **기획 확인 필요 목록** — 미팅에서 정하고 와야 하는 것 |
| [11](11-change-impact-map.md) | **변경 영향 지도** — "이거 바꿀 수 있어요?"에 그 자리에서 비용을 답하는 표 |
| [12](12-plan3-diff.md) | **Plan_3(기획서 v2.0) 변경 분석** — 없어진 것·새로 생긴 것·값 변경·확인 필요 |
| [13](13-screen-audit.md) | **화면 감사** — 기획서 이미지 31장 대 실제 화면. 원본 이미지 꺼내는 법도 여기 |
| [14](14-ui-ground-rules.md) | 🚨 **UI 작업 대전제** — 언어는 한·일 둘 · 글자 든 그림은 **통째로 교체** · 폰트는 상태 표시. **UI 전에 필독** |
| **07(이 문서)** | 작업 로그 · 재개 절차 · 함정 모음 |

---

## 1. 현재 상태 스냅샷 (2026-11-15 기준)

> 🧭 **2026-10-04부터 콘텐츠별 세션으로 나눠 동시에 작업한다** — `/post` `/garden` `/talk` `/chat` `/friend` `/profile` `/word` `/shop` + 명령 없는 **"그 외"**, 모두 아홉.
> 🚨 **시작 전에 [`.claude/content-sessions.md`](../.claude/content-sessions.md)(공통 규칙)부터** — 여러 세션·여러 기기·여러 계정이 한 저장소를 쓰는 규칙이 거기 있다.
> **콘텐츠별 "지금 어디까지 · 다음 할 일"은 [09](09-next-task-handoff.md) §0 표가 정본**이다. 이 절은 전체 그림만 적는다.
>
> 📂 **기획 자료 자리**(2026-11-28부터): **구글 드라이브 "달빛톡" 폴더** `G:\.shortcut-targets-by-id\16J-v7zLfufEWJm6ywqeqlbo6QMvFoEE4\달빛톡\` — `D:\Plan_Chat`은 지웠다(공통 규칙 §1 머리).
> (아래 두 줄은 그 전 기록) 기획서 `D:\Plan_Chat\기획서\` — 지금 최신 **`달빛톡 기획서_261111.docx`**(2026-11-15 10:00 저장, 325,647,949바이트).
> 그래픽 `D:\Plan_Chat\그래픽 소스\`(한글 폴더, 2026-11-15부터). 다른 기기는 `D:\MyProject\Plan_Chat\…`.
> 옛 기록의 `Plan_2`·`Plan_3`·`Plan_4`·`Plan_Chat\UI\Scene_*` 경로는 **그때의 자리**이니 그대로 찾지 말 것.
> **기획서를 새로 받으면 본문 전체를 옛 판과 diff할 것**(`tools/spec/diff_docx_text.py`) — 화면만 보면 문장 몇 줄이 조용히 늘어난다.
>
> 📜 기획서 판 흐름: 260906 → 260919(7장 친구) → 261002(8장 프로필) → 261011(9장 달빛 한마디 · 10장 상점) → 261101 → 261111(루나 폐지 · 상점 상품별 구매 · 대화 신청 하루 2회 무료 · 가든 믹싱 5:5).
> 261111 반영 현황: 상점(10장)·가든(4-1·4-3)·포스트(3장 문구) ✅ — 나머지 장은 각 세션이 대조할 몫(09 §0).
> 261128(2026-11-28 12:08): 2장 로그인 새로 씀 + 3-1 한 줄 — 나머지 장은 261111과 같았다.
> 🆕 **261207**(2026-12-09 15:33): 2장 두 줄 · **3-1 포스트 새로 씀** · 4장 ON/NEW 규칙 · **8장 프로필 새로 씀** — 5·6·7·9·10장은 261128과 같다(그 외 전체 diff). 옛 판 docx는 드라이브에서 지워졌다 → 본문 텍스트 `tools/spec/text/`.

> 🚨 **UI를 건드리기 전에 [14 UI 작업 대전제](14-ui-ground-rules.md)를 읽을 것**(2026-09-14 확정).
> 언어는 **한국어·일본어 둘뿐** · **그림에 글자가 붙어 있으면 그림 자체가 언어별로 바뀐다**
> (폰트로 다시 그리지 말 것) · 폰트가 그리는 글자는 **상태·수치 표시**가 기본.
> 여기서부터 들어가는 UI는 **실제 라이브까지 갈 확률이 높다.**

**한 줄 요약**: 기획서 화면 전부 구현·전 화면 실연동. 서버 Flyway **V31**. 콘텐츠마다 새 그래픽 전달본(`그래픽 소스`)으로
화면을 다시 그리는 중이고, 루나는 상점·화면에서 걷혔다(서버 `luna` 지갑 코드는 남아 있음). 다국어 한↔일 ARB 완비(원어민 검수만 남음).

| 영역 | 상태 (2026-11-15) |
|------|------|
| 기획 | 기획서 **261207**까지 — 3-1 포스트 · 4장 ON/NEW · 8장 프로필이 새로 쓰였고 각 세션 줄에 미반영으로 기록(09 §0) |
| 클라 UI | 콘텐츠별 시안으로 다시 그리는 중 — 가든·포스트·대화방·친구·프로필·채팅창·상점·달빛 한마디 모두 시안 적용. 채팅창·상점은 **밝은 바탕** |
| 클라 데이터 | Riverpod + go_router + Dio + secure storage + image_picker + web_socket_channel. **하드코딩 화면 없음** |
| 서버 | Spring Boot. auth/profile/post/garden/postinfo/chat(+WebSocket)/friend/comment/dailyquestion/luna/store/moderation/scheduler/presence |
| DB | 로컬 MariaDB 11.4.5, Flyway **V31까지** (아래 표) |
| 검증 | 에뮬(Pixel_10) + 실기기 폰 2대. API 검증 스크립트 `tools/verify/` 10개 — ⚠️ `verify_post_lock.py`는 V31 뒤로 깨져 있다(포스트 몫, 09 §0) |
| 다국어 | `app_ko.arb`/`app_ja.arb` **각 500키**. 오류 문구는 서버 `ErrorCode`를 클라가 번역. 🚨 **원어민 검수만 남았다(출시 블로커)** |
| 리소스 | `assets/images/scene_*` 275장. **같은 그림은 한 벌만**(공용은 대조 도구 `SHARED` 표). 남은 그림·일본어판은 [08 §0](08-assets-checklist.md) |

> 📌 아래 1-1 표는 Plan_3 반영 때(2026-09)의 기록이다. 그 뒤 일은 §4 세션 로그와 09 §0에 있다.

> 🚨 **UI를 건드리기 전에 [14 UI 작업 대전제](14-ui-ground-rules.md)를 읽을 것**(2026-09-14 확정).
> 언어는 **한국어·일본어 둘뿐** · **그림에 글자가 붙어 있으면 그림 자체가 언어별로 바뀐다**
> (폰트로 다시 그리지 말 것) · 폰트가 그리는 글자는 **상태·수치 표시**가 기본.
> 여기서부터 들어가는 UI는 **실제 라이브까지 갈 확률이 높다.**

**한 줄 요약**: 기획서 화면 전부 구현·전 화면 실연동. 서버 도메인 전부(Flyway **V27**).
다국어 한↔일 ARB 완비(원어민 검수만 남음). Plan_3의 게이트 폐지·영업일 18시·달빛 한마디·
[포스트 정보]·대화방/친구 개편·BM 쿼터 재정의까지 반영 완료.

| 영역 | 상태 |
|------|------|
| 기획 | ✅ **Plan_3(v2.0) 반영 완료**. 분석 [12](12-plan3-diff.md) · 화면 대조 [13](13-screen-audit.md) |
| 클라 UI | 기획서 화면 31장 **전부 시안과 대조 완료**. 다크 테마 고정 |
| 클라 데이터 | Riverpod + go_router + Dio + secure storage + image_picker + web_socket_channel. **하드코딩 화면 없음** |
| 서버 | Spring Boot. auth/profile/post/garden/**postinfo**/chat(+WebSocket)/friend/comment/**dailyquestion**/luna/store/moderation/scheduler/presence |
| DB | 로컬 MariaDB 11.4.5, Flyway **V27까지** (아래 표) |
| 실기기 검증 | 에뮬 2대(Pixel_10 · Pixel_B) end-to-end 성공 |
| 다국어 | `app_ko.arb`/`app_ja.arb` **각 ~520키**. 오류 문구는 서버 `ErrorCode`를 클라가 번역. 🚨 **원어민 검수만 남았다(출시 블로커)** |
| 리소스 | 달빛가든 시안 적용. **나머지는 코드로 그려 둔 상태**([08 §0](08-assets-checklist.md)) |

### 1-1. Plan_3 반영 단계 (전부 완료)

| 단계 | 내용 | 마이그레이션 |
|---|---|---|
| ① | 게이트 폐지 + **영업일 KST 18시** | V10 |
| ② | 포스트 — 메인 사진 · 9장 · 삭제 3회 | V11 |
| ③ | 달빛가든 — 열람 제한 · 노출 알고리즘(Online+Recency+Engage, 부스트 6:4 믹싱) | V12 |
| ④ | 댓글 — 3단계 · 이미지 · 50자 | V13 |
| ⑤ | 달빛 한마디(신규 도메인) | V14 |
| ⑥ | **[포스트 정보] 공통 화면** + 대화방·친구 개편 | V15~V18 |
| ⑥-B | 남은 화면 맞춤 — **31장 전부 대조** | V19 |
| ⑦ | **BM·쿼터 마무리** | V20~V22 |

### 1-2. 마이그레이션 지도

| 버전 | 무엇 |
|---|---|
| V1~V9 | 초기 스키마 · 포스트 · 댓글 · 채팅 · 친구 · BM · 번역 쿼터 · 스킵 복귀 · 음성 |
| **V10** | 게이트 폐지 정리 |
| **V11** | `posts.main_photo_id` — 메인 사진(FK 없음: 순환 캐스케이드 회피) |
| **V12** | `feed_exposures` · `post_stats.comments` — 노출/전환율 |
| **V13** | 댓글 3단계 · 이미지 · 50자 |
| **V14** | `comments`(공용 target_type/target_id) · `daily_*` 3표 |
| **V15** | `post_likes` — 좋아요 하루 한 번 |
| **V16** | `users.last_seen_at` — "N시간 전 접속"(프레즌스는 60초 TTL이라 못 만든다) |
| **V17** | `friendships.message` — 친구 신청 한마디 25자 |
| **V18** | `chat_requests.responded_at` — 거절 후 1일 차단 |
| **V19** | 대화 신청 한마디 200자 (→ **V25에서 150자로 정정**) |
| **V20** | `translate_rooms` — 번역 쿼터 재정의(`daily_translate_targets` 삭제) |
| **V21** | `lifetime_usage` — **초기화되지 않는** 사용량(음성 5회) |
| **V22** | `chat_requests.priority_until` — 프라임 신청 1일간 최상단 |
| **V23** | `boost_*.kind`에서 **SPOTLIGHT_BOOST 제거** — Plan_3에서 폐지된 상품이 enum에만 남아 있었다 |
| **V24** | `chat_requests.status`에 **EXPIRED** 추가 — 받은 신청 14일 무응답 만료(거절과 구분해야 한다) |
| **V25** | `chat_requests.message` **200 → 150자** — V19가 시안(`0/200`)만 보고 넓혔는데 **본문은 150**이었다(기획 확인 2026-09-19). 🚨 **좁히는 방향이라 넘치는 행을 먼저 잘랐다** |
| **V26** | 신청 한마디 **100자 통일**(대화 150 → 100 · 친구 25 → 100) + `chat_requests.viewed_at`(받은 신청을 **열어 봤는가** — 셀의 `N`) — 기획사항 2026-09-19. 🚨 대화 쪽은 또 **좁히는 방향**이라 넘치는 행을 먼저 잘랐다 |
| **V27** | `friendships`에 **목록 상단 고정** 칼럼 둘(`requester_pinned_at`·`addressee_pinned_at` — 보는 사람마다 따로) + `viewed_at`(받은 친구 신청을 열어 봤는가 — `N`). 기획서 260919 7-1·7-2. 늘리기만 하는 방향이라 기존 행에 영향 없음 |
| **V28** | 프로필 개편(기획서 261002 8-1) — `main_photo_key`(자유 사진) · 자기소개 50 → **300자** · 활동 지역 최대 2 → **1** |
| **V29** | 달빛 한마디 답변글 100 → **200자**(261011 9-1) |
| **V30** | 댓글 하나에 답글 하나 — `UNIQUE uk_comments_parent(parent_id)`, 409 `COMMENT_ALREADY_REPLIED` |
| **V31** | 상점 — 프라임 구독분 / 상점 구매분 나눠 담기(261111 10장). `boost_inventory`·`user_entitlements` 출처(PRIME/STORE)별 행 · `boost_activations.source` · `subscriptions.boost_granted_at` |
| **V32** | 로그인 수단에 **APPLE** — `users.provider` ENUM 넓힘(2026-11-15) |

> 🚨 **새 번호는 만들기 직전에** `ls server/src/main/resources/db/migration | sort -V | tail -3`로 확인하고 **바로 커밋·푸시**(공통 규칙 §4-3). 이 표도 정본은 그 폴더다.

### 1-3. 🚧 막혀 있는 것 셋 (다음 작업은 여기서 나온다)

**기획 답변 대기 하나**
1. **로그인 배경 그림 교체** — `login_bg.jpg`에 *"밤에만 만나는 대화"* 가 구워져 있는데
   24시간 운영으로 바뀌었다. 글자가 그림 안이라 코드로 못 고친다

> ✅ **부스트 "3회 우선권"** — 2026-09-06 구현(V23). "구매 즉시"가 아니라 **사용했을 때**,
> 세는 단위는 **본 사람 수**다.
> ✅ **대화방 종료 규칙** — 2026-09-06 구현(마이그레이션 없음). **30일 무대화면 `ENDED`**,
> 친구 방도 예외 없고, 필요하면 새 방을 만든다. 둘 다 §4 세션 로그 참고.

**외부 키 대기 둘**
2. **번역 공급자** — 인터페이스·쿼터·버튼이 전부 준비돼 있다. `TranslationProvider` 구현
   하나 + `app.translate.provider` 설정이면 켜진다(개발 중엔 `mock`, ⚠️ 운영 금지). 화면 쪽은 `/chat` 세션과 걸친다
3. **인앱결제 스토어 계정** — 검증은 붙어 있고 결제창만 없다. 상점 화면은 `/shop` 세션(261111부터 상품을 결제창으로 바로 산다)

그 밖에 **GIF 검색 API 키**(KLIPY·Tenor)도 기다린다 — `/chat`, 09 §0.

### 1-4. 출시 준비로 남은 것

- 🚨 **일본어 원어민 검수** — 한·일 **동시 오픈이 확정**(2026-08-08)이라 **출시 블로커**다.
  `app_ja.arb`는 전부 AI 초벌이고 검수자가 아직 미정
- 앱 아이콘·스플래시(아직 Flutter 기본값)
- 피드 후보 쿼리 LIMIT(§5-1) — ③단계에서 크게 줄었지만 남아 있다
- 운영 도구(신고 처리·배치 모니터링·오류 알림)
- ~~친구 영역 동결~~ — 풀렸다(260919·261002 7장 반영, `/friend` 세션)
- 🆕 **구글 플레이 준비**([10 §0-9](10-open-questions.md), 2026-11-21): **앱 안 계정 삭제(없음 — 필수)** · 큰 화면 **가운데 세로 화면** ✅(2026-11-21 `PortraitFrame`) ·
  데이터 보안 양식 · 연령 등급 18+ · 크래시 수집 · 🚨 일본 出会い系サイト規制法 법률 검토

**작업 분담**: 서버 개발자(abombspy) = 초기 뼈대 + 추후 클라우드(AWS) 배포.
그 사이 실제 개발(서버 도메인 + 클라 연동 + 로컬 통합)은 이 저장소에서 직접 진행.

---

## 2. 다른 기기에서 이어서 작업 시작하기

### 2-1. 최초 1회 — 환경 세팅
[06 개발환경 세팅](06-dev-environment-setup.md) 참고. 요약:
1. `git clone https://github.com/BoongLee50/project_chat`
2. **Flutter**(stable) + **Android Studio**(SDK·에뮬레이터)
3. **JDK 17** 별도 설치 (⚠️ 안드로이드 스튜디오 내장 JBR은 21이라 서버 toolchain 17과 불일치)
4. **MariaDB 11.4.x** (무설치 ZIP) + DB/계정 생성 — 이름·계정·비번 모두 `moonlighttalk`
5. Gradle은 설치 불필요(`server/gradlew` 래퍼 커밋됨)
6. **Python 3.12** — [`tools/`](../tools/README.md)의 검증 스크립트를 돌리려면 필요하다.
   `winget install --id Python.Python.3.12 --scope user`
   > ⚠️ 설치해도 **이미 열려 있던 셸에서는 안 잡힌다**(PATH가 새 셸부터 반영되고,
   > 윈도우 스토어 별칭이 먼저 잡혀 *"Python was not found"* 가 뜬다). 그 셸에서는
   > `~/AppData/Local/Programs/Python/Python312/python.exe`를 **절대경로로** 부를 것.
   > 한글 출력이 깨지면 `PYTHONUTF8=1 PYTHONIOENCODING=utf-8`을 앞에 붙인다.

### 2-2. 매번 — 개발 시작 루틴
```bash
# ① MariaDB 기동 (재부팅하면 꺼짐)
<MariaDB>/bin/mariadbd.exe --datadir="<데이터경로>" --port=3306 --console

# ② 서버 기동 (Flyway가 스키마 자동 적용)
cd server && JAVA_HOME="<jdk17>" ./gradlew bootRun

# ③ 에뮬레이터 + 앱
flutter emulators --launch Pixel_10
flutter run -d emulator-5554
```
확인: 로그의 `Started ServerApplication` + 아래 한 줄이 **400**이면 정상이다.
```bash
curl -s -o /dev/null -w "%{http_code}\n" -X POST http://localhost:8080/auth/social
```
> 🚨 **옛 `curl /system/gate` 확인법은 쓰지 말 것.** 그 경로는 게이트와 함께 삭제됐는데,
> **없는 경로도 404가 아니라 401**이 온다(인증 인터셉터가 라우팅보다 먼저 돈다).
> 서버가 멀쩡한데 401만 보고 죽은 줄 알기 딱 좋다(함정 #57).

**`git pull`로 새 커밋을 받았다면 ②를 반드시 한 번 돌릴 것** — Flyway가 새 마이그레이션을 적용한다.
**ARB(`lib/l10n/*.arb`)가 바뀐 커밋을 받았다면** `flutter gen-l10n`도 돌린다. 생성물이 저장소에 있어
안 돌리면 `undefined_getter`가 쏟아진다(함정 #28).

**⚠️ 채팅(WebSocket)을 건드릴 땐 반드시 `adb reverse` 방식으로.**
기본값 `10.0.2.2`는 에뮬레이터 NAT가 소켓을 30~60초마다 끊어서 실시간 검증이 불가능하다(함정 #12).
```bash
# 기기마다 1회 (에뮬 재시작하면 다시)
adb -s emulator-5554 reverse tcp:8080 tcp:8080
adb -s emulator-5556 reverse tcp:8080 tcp:8080

# localhost 로 붙게 빌드/실행
flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://localhost:8080
```

**에뮬 2대로 채팅 테스트하기**
```bash
flutter emulators --launch Pixel_10          # 첫 번째 → emulator-5554
flutter emulators --launch Pixel_B           # 두 번째 → emulator-5556  (⚠️ 같은 AVD 재사용 불가, 함정 #32)
```
- 두 기기에서 **서로 다른 소셜 버튼**으로 로그인해야 다른 계정이 된다(`dev-line` / `dev-kakao` / `dev-google`).
- 흐름: A 달빛가든에서 B에게 **대화 신청** → B 대화방에 신청 카드 → **수락** → 양쪽에 방 생성 → 채팅.
- 소켓 상태는 앱 로그로 확인: `adb -s <기기> logcat -d | grep "\[socket\]"` → `연결됨` / `AUTH_OK` / `연결 종료됨`.
- 서버 쪽은 `소켓 인증 성공` / `소켓 종료 ... status=` / `푸시 op=... 세션수=` 로그로 추적.

### 2-3. 로그인 방법 (실제 소셜 키 없음)
소셜 3사 키가 아직 없어 **개발용 목 로그인**을 쓴다.
- 서버: `application-local.yml`의 `app.auth.social.mock.enabled: true` → `MockAuthProvider`가 비활성 provider 자리를 대체.
- 클라: 소셜 버튼을 누르면 `dev-line` / `dev-kakao` / `dev-google` 토큰을 전송 → **버튼마다 다른 테스트 계정**이 된다.
- 계정 초기화하려면 DB에서 해당 `users` row 삭제(또는 DB 재생성 후 서버 재기동).

### 2-4. 배치/결제 우회

> ✅ **게이트 우회(`--app.gate.open-hour=0`)는 더 이상 필요 없다.** Plan_3 ①단계에서 운영시간이 폐지돼
> **낮에도 전 기능이 열려 있다**. 옛 문서를 보고 이 옵션을 주면 서버가 알 수 없는 설정으로 무시한다.

⚠️ 대신 **영업일 경계가 KST 18시**다. 18시 이전은 `session_date`가 **어제**로 잡히므로,
"오늘 것"이 안 보인다고 느껴지면 게이트가 아니라 이 경계를 의심할 것(`app.session.rollover-hour`).

🇯🇵 **일본어로 켜서 보는 법**(글자가 든 그림은 이렇게만 확인된다)
```bash
adb shell cmd locale set-app-locales com.example.project_chat --locales ja-JP
```
일본어판이 없는 그림은 **한국어가 그대로 보이는 게 정상**이다(깨지지 않는다 — 14 §2).
어느 그림에 일본어판이 있는지는 `DesignCanvas.localizedAssets`가 정본이고,
`flutter test test/localized_assets_test.dart`가 목록·파일·규격을 함께 검사한다.

📌 **검증 스크립트는 [`tools/`](../tools/README.md)에 있다**(저장소에 들어 있다).
```bash
python tools/verify/verify_moderation.py        # 신청 만료 · 신고/차단 정리 범위
python tools/verify/verify_feed_block_page2.py  # 차단이 캐시된 순서에도 먹는가
python tools/spec/diff_docx_text.py "<옛 기획서>" "<새 기획서>"
```
`tools/verify/_common.py`의 `login()`·`publish_post()`·`clear_ties()`를 쓰면 새 검증도 몇 줄이다.
⚠️ 옛 세션 로그가 가리키는 `scratchpad/verify_*.py`는 **커밋된 적이 없다** — `tools/`를 볼 것.

**배치를 기다리지 않고 실행**(local 프로필에서만 열림 — `app.scheduler.dev-trigger-enabled`)
```
POST /internal/scheduler/daily-cleanup      # 지난 영업일 정리
POST /internal/scheduler/expire-requests    # 무응답 신청 만료(대화·친구 14일)
POST /internal/scheduler/purge-messages     # 메시지 보관 만료 삭제 → 비어 버린 방 종료
POST /internal/scheduler/expire-benefits    # 구독·엔티틀먼트·부스트 만료 정리
```
> 📌 `purge-messages`는 **①메시지 삭제 → ②방 종료**를 실제 잡과 **같은 순서로** 부르고
> `{ deleted, closedRooms }`를 돌려준다. 순서가 반대면 지워질 메시지가 아직 남아 방이 안 닫힌다.
>
> 🗑️ **`close-match-rooms`는 2026-09-06에 삭제했다.** 06시 게이트 시절의 "매칭방 일괄 종료"라
> 확정된 규칙(30일 무대화·친구 방도 동일)과 **정반대**로 동작했다 — 나이와 무관하게 다 닫고
> 친구 방만 남겼다. `SYSTEM_CLOSE` 옵코드도 함께 지웠다(클라가 한 번도 처리한 적 없다).
> **옛 문서를 보고 이 엔드포인트를 부르지 말 것.** 지금은 404다.

**오래된 개발 데이터가 한 번에 닫힐 수 있다** — 30일 넘게 손대지 않은 방은 18:20 배치나
`purge-messages` 한 번에 전부 `ENDED`가 된다. 놀라지 말 것(친구 방은 [대화하기]로 다시 만들면 된다).
**받은 신청도 같다** — 14일 넘게 답하지 않은 신청은 `expire-requests` 한 번에 전부 사라진다
(대화 신청은 `EXPIRED`, 친구 신청은 행 삭제). 실제로 개발 DB에서 다른 계정의 35일 된 신청 3건이
한 번에 정리됐다 — 배치는 **내 테스트 계정만 보지 않는다.**

**결제 없이 상점 테스트**(`app.store.mock-purchase-enabled: true`, local 전용)
- 영수증 토큰이 **`dev-`로 시작하면 통과**한다(`MockReceiptVerifier`). 앱의 충전/구독 버튼이 이미 이 토큰을 보낸다.
- 대화 신청 무료 횟수가 소진돼 막히면: `DELETE FROM daily_usage WHERE kind='CHAT_REQUEST';`

### 2-5. 실기기(폰)에서 확인하기
에뮬레이터 기본값 `10.0.2.2`는 **실기기에서 의미가 없다**. 두 방법 중 하나를 쓴다.

**① USB + adb reverse (추천 — 방화벽·Wi-Fi 불필요)**
```bash
adb -s <폰시리얼> reverse tcp:8080 tcp:8080
flutter build apk --debug --dart-define=API_BASE_URL=http://localhost:8080
```
폰 2대를 꽂고 각각 걸면 **실기기끼리 실시간 채팅**까지 된다. IP가 바뀌어도 무관.

**② 같은 Wi-Fi + PC의 LAN IP**
```bash
flutter build apk --debug --dart-define=API_BASE_URL=http://<PC의 LAN IP>:8080
```
- 서버는 이미 `0.0.0.0:8080`에 바인딩되어 있다.
- ⚠️ **Windows 방화벽 인바운드 8080을 열어야 한다**(기본 차단). 관리자 PowerShell:
  `New-NetFirewallRule -DisplayName "달빛톡 개발서버 8080" -Direction Inbound -LocalPort 8080 -Protocol TCP -Action Allow -Profile Private`
- PC 재부팅 시 IP가 바뀔 수 있다.

> 어느 쪽이든 **PC에서 MariaDB + 서버가 떠 있어야** 한다. 실기기에서만 제대로 보이는 것: 실제 카메라 촬영, 국기 이모지 실물, 노치/둥근 모서리 레이아웃, 스크롤 체감.

### 2-6. 노트북을 들고 나갔을 때(공유기가 바뀔 때)
**대부분 문제없다.** 서버·DB·에뮬레이터가 모두 같은 노트북 안에 있어 트래픽이 밖으로 나가지 않는다.

| 연결 방식 | 공유기 영향 |
|---|---|
| 에뮬 + `10.0.2.2` | 없음 — 에뮬 내부 NAT가 호스트 루프백으로 이어준다 |
| 에뮬 + `adb reverse` | 없음 — adb 채널로 터널링 |
| 실기기 USB + `adb reverse` | 없음 — 케이블로 통신 |
| 실기기 Wi-Fi + LAN IP | ⚠️ **여기만 영향** |

앞의 셋은 **인터넷이 아예 없어도** 된다. 인터넷이 필요한 건 개발이 아니라 주변 작업이다 —
`git pull/push`, 의존성이 바뀐 뒤의 `flutter pub get`, Gradle 의존성(캐시가 따뜻하면 불필요).

**환경이 바뀔 때 실제로 걸리는 것 2가지**
1. **LAN IP가 바뀐다.** `192.168.0.x` → `192.168.1.x` 등. 실기기를 Wi-Fi로 붙이려면 매번 IP를 확인해 다시 빌드해야 한다.
2. **Windows 방화벽 프로필이 바뀐다.** 새 네트워크에 처음 붙으면 "공용/개인"을 묻는데, §2-5의 규칙은 `-Profile Private` 한정이라 **공용을 고르면 규칙이 적용되지 않는다.** "집에선 됐는데 밖에서 안 된다"의 흔한 원인.

→ **밖에서는 에뮬레이터를, 실기기가 필요하면 USB + `adb reverse`를 쓸 것.** 둘 다 네트워크와 무관하다.

> ⚠️ **DB는 기기마다 별개다.** 새 노트북에 MariaDB를 세팅하면 Flyway가 스키마는 만들지만 **데이터는 비어 있다.** 테스트 계정·포스트는 목 로그인(`dev-line` 등)으로 다시 만들어야 하며, 기기 간 데이터가 공유되지 않는다.

### 2-7. 일본어로 확인하기
기기 전체 언어를 바꿀 필요 없이 **앱 하나만** 일본어로 돌릴 수 있다(Android 13+).

```bash
adb shell cmd locale set-app-locales com.example.project_chat --locales ja-JP
```

한국어로 되돌릴 때:

```bash
adb shell cmd locale set-app-locales com.example.project_chat --locales ko-KR
```

- 앱을 **재시작**해야 반영된다(`adb shell am force-stop com.example.project_chat` 후 실행).
- `adb`가 PATH에 없으면 `%LOCALAPPDATA%\Android\Sdk\platform-toolsdb.exe`.
- **아직 안 옮긴 문구는 한국어로 남는다**(ARB에 키가 없으면 원문 폴백). 진행 상황이 눈에 보이는 셈이라
  다국어 작업 중에는 이 상태로 켜 두고 확인하면 편하다.
- 화면 확인은 `adb exec-out screencap -p > shot.png`.

---

## 3. 반드시 알아야 할 함정 (실제로 겪은 것들)

| # | 함정 | 대응 |
|---|------|------|
| 1 | **에뮬레이터의 `localhost`는 호스트 PC가 아님** | API base URL 기본값 **`http://10.0.2.2:8080`**(AppConfig). 실기기는 PC의 LAN IP를 `--dart-define=API_BASE_URL=`로 주입 |
| 2 | **MariaDB는 생성 컬럼(GENERATED ALWAYS AS)에서 CONCAT/LEAST/GREATEST 불허**(err 1901) | `chat_rooms.active_pair_key`를 앱이 채우는 일반 컬럼으로 변경(커밋 `40d9130`). **향후 마이그레이션에서도 생성 컬럼에 문자열 함수 쓰지 말 것** |
| 3 | JDK 버전 | 서버 toolchain=**17**. 안드로이드 스튜디오 JBR(21)로는 빌드 안 됨 |
| 4 | Flyway는 **적용된 마이그레이션 수정 불가**(체크섬) | 스키마 변경은 **V2, V3…** 새 파일로 추가 |
| 5 | **서버 응답 날짜는 오프셋 없는 KST naive ISO-8601**(`"2026-08-01T17:00:00"`) | `DateTime.parse`가 **기기 로컬 시간대**로 해석해 KST가 아닌 기기(에뮬 기본 GMT)에서 그대로 시차만큼 어긋난다. 클라는 반드시 `core/util/server_time.dart`의 **`parseServerTime()`**을 쓸 것 |
| 6 | Redis | `app.redis.enabled=false`로 **없이도 동작**(단일 인스턴스). 수평 확장 시에만 필요 |
| 7 | adb 자동 탭 좌표 | 스크린샷(1080x2424) 기준으로 계산. 표시 이미지 좌표에 **×1.21** 해야 실제 좌표 |
| 8 | **Windows: pub 캐시(C:)와 프로젝트(D:)가 다른 드라이브** → 플러그인 Kotlin 증분 컴파일 실패(`different roots`) | `android/gradle.properties`에 `kotlin.incremental=false` (커밋 `c47aced`) |
| 9 | 로컬 스토리지 업로드 경로 | 서버 작업디렉터리 기준이라 실제 저장 위치는 **`server/server/uploads/`** (gitignore 처리됨) |
| 10 | 서버가 주는 이미지 URL | **상대경로**(`/files?key=`) + **인증 헤더 필요** → baseUrl 접두 + `Image.network(headers:)` (`authHeadersProvider`). **새 화면에서 맨 `Image.network`를 쓰지 말 것 — 반드시 `AuthedImage`.** 실패가 `errorBuilder`로 조용히 삼켜져 "업로드가 안 된 것"처럼 보인다(2026-08-08 프로필에서 재발) |
| 11 | Windows 셸에서 curl로 한글 JSON 전송 | 인코딩이 깨져 500 → python으로 UTF-8 파일 작성 후 `--data-binary @file` |
| 12 | **에뮬레이터 NAT(`10.0.2.2`)가 WebSocket을 30~60초마다 끊음** (서버 로그 `CloseStatus 1006` + `EOFException`) | **서버 문제 아님**(호스트에서 직접 붙이면 150초+ 무중단). 소켓 테스트는 반드시 아래 `adb reverse` 방식으로: <br>`adb -s <기기> reverse tcp:8080 tcp:8080` <br>`flutter build apk --debug --dart-define=API_BASE_URL=http://localhost:8080` |
| 13 | `WebSocketChannel.connect()`는 **핸드셰이크 실패/지연을 던지지 않음** | `await channel.ready.timeout(10s)` 필수. 안 기다리면 연결 실패해도 `_channel`이 남아 **모든 send가 조용히 버려지고 재연결도 안 걸린다** |
| 14 | `WebSocketSession`은 **동시 전송에 안전하지 않음** | 내 ACK와 상대 읽음영수증이 다른 스레드에서 같은 세션에 쓰이면 세션이 깨진다 → `ConcurrentWebSocketSessionDecorator`로 감싸 등록 |
| 15 | **에뮬 I/O 포화 시 `screencap`·IME가 D상태로 wedge** | 화면이 갱신을 멈추고 `input text`가 조용히 무시됨(`mBoundToMethod=false`). 스냅샷 재시작으론 안 풀림 → **콜드 부팅** `emulator -avd Pixel_10 -no-snapshot-load`. 스크린샷은 기기 디스크에 쓰지 말고 `adb exec-out screencap -p`를 **cmd 리다이렉트**로 받을 것(PowerShell `>`는 바이너리가 깨짐) |
| 16 | **Windows 개발자 모드 OFF면 `flutter pub get` 실패** | 네이티브 플러그인이 심볼릭 링크를 요구("Building with plugins requires symlink support") → 기기당 1회 `start ms-settings:developers`에서 켤 것 |
| 17 | **빈 컬렉션에 `clamp(0, length - 1)`** | 비면 상한이 `-1`이 되어 `ArgumentError`("Invalid argument(s): 0"). 홈 화면이 사진 0장일 때 깨졌던 원인 — 길이 의존 clamp는 **비어있는지 먼저 분기**할 것 |
| 18 | **클라가 화면을 가리는 건 규칙이 아니다** | API를 직접 호출하면 그만이다. 실제로 chat에 서버측 게이트가 빠져 있어 **낮에도 대화방이 만들어졌다**. 시간·권한 제한이 필요한 새 API에는 **반드시 서버 검사**를 함께 넣을 것(`requireGateOpen()` 패턴) |
| 19 | **릴리즈 APK에 `INTERNET` 권한이 없다** | Flutter 템플릿이 debug/profile 매니페스트에만 넣어 준다 → **릴리즈만 네트워크가 전부 막히고 디버그로는 멀쩡**해서 안 드러난다. `android/app/src/main/AndroidManifest.xml`에 추가함(2026-08-02). 새 권한도 main에 넣을 것 |
| 20 | **MariaDB는 다중 테이블 DELETE에 LIMIT 불가** | `DELETE a FROM a JOIN b ... LIMIT n`이 문법 오류. 배치로 나눠 지우려면 **id를 먼저 SELECT한 뒤 `DELETE ... WHERE id IN (...)`** |
| 22 | **`supportedLocales`의 첫 항목이 폴백이다** | ARB 파일이 알파벳순이라 `ja`가 먼저 와서, **영어 기기 사용자가 일본어를 보게 된다.** `localeResolutionCallback`으로 원문 언어(한국어) 폴백을 명시할 것 |
| 21 | **`@Transactional`은 같은 빈 안에서 호출하면 안 먹는다** | 프록시 기반이라 self-invocation은 우회된다. 반복 호출하는 쪽과 트랜잭션 단위를 **다른 빈으로 분리**할 것(`MessageRetentionPurger` 사례) |
| 23 | **l10n 이전에서 `const`가 깨지는 방식이 세 가지다** | 위젯은 `invalid_constant`지만 **맵은 `non_constant_map_key`, 레코드는 `non_constant_record_field`** 로 뜬다. `invalid_constant`만 훑는 자동화는 `const {…}` 맵과 `static const items = <(IconData, String)>[…]` 를 놓친다 |
| 24 | **프로바이더·네트워크 계층엔 `BuildContext`가 없다** | `L10n.of(context)`를 못 쓴다. 전역 인스턴스를 두면 언어 전환·테스트가 어려워지므로, **프로바이더는 코드를 반환하고 화면이 문구로 바꾼다**(서버 `ErrorCode` 세분화와 같은 작업) |
| 25 | **문구를 식별자로 쓰면 언어를 못 바꾼다** | 관심사 시트의 펼침 상태 `Set`이 그룹 **제목 문자열**을 키로 쓰고 있었다. 문구가 언어를 타는 순간 상태가 어긋난다 — 상태 키는 **항상 코드**로 |
| 26 | **에뮬 언어를 `adb shell setprop`으로 못 바꾼다** | Pixel_10은 프로덕션 이미지라 `adb root`·`setprop persist.sys.locale`이 거부된다. **앱별 언어 설정**으로 우회: `adb shell "am start -a android.settings.APP_LOCALE_SETTINGS -d package:com.example.project_chat"` → 우상단 검색에서 언어 선택 → 앱 `force-stop` 후 재실행. 원복은 같은 화면의 System default |
| 27 | **`gradlew bootRun`을 죽일 때 포트가 남는다** | Gradle 래퍼만 죽이면 자식 JVM이 8080을 붙들고 있어 재기동이 `Port 8080 was already in use`로 실패한다. 포트 점유자를 직접 찾아 종료할 것: `Get-NetTCPConnection -LocalPort 8080 -State Listen` → `Stop-Process`. 반대로 **래퍼를 죽여도 서버 프로세스는 살아 있으므로**, 메모리 확보용으로 Gradle 잔여 프로세스를 정리해도 서버는 유지된다 |
| 28 | **ARB를 고쳤으면 `flutter gen-l10n`을 돌려야 한다** | `lib/l10n/app_localizations*.dart`는 **생성물이지만 저장소에 커밋돼 있다.** ARB만 고치고 넘어가면 `undefined_getter`가 쏟아진다. `flutter pub get`이 자동으로 돌려 주기도 하지만 믿지 말 것 |
| 29 | **폰용 빌드에 `--dart-define`을 빼면 조용히 죽는다** — 🆕 2026-12-12부터 기본값이 AWS(`https://54-153-129-174.sslip.io`)라 이제는 **빼면 AWS로 간다**(로컬 시험 때만 넣는다). 아래는 옛 이야기 | `AppConfig.apiBaseUrl` 기본값이 **에뮬레이터 주소**(`10.0.2.2`)라 실기기에선 아무 데도 닿지 않는다. 오류 로그도 안 남아 로그인 화면에서 반응만 없다 → 폰 빌드는 **항상** `--dart-define=API_BASE_URL=http://localhost:8080` + `adb reverse tcp:8080 tcp:8080`(함정 #12와 같은 조합) |
| 30 | **`pubspec.yaml`의 `assets:`는 하위 폴더를 자동 포함하지 않는다** | `assets/images/`만 적혀 있으면 `assets/images/garden/`은 **번들에 안 들어간다.** 런타임에야 "Unable to load asset"으로 드러난다 → 폴더를 추가하면 `- assets/images/garden/` 줄도 같이 넣을 것 |
| 32 | **같은 AVD는 두 번 못 띄운다** | `flutter emulators --launch Pixel_10`을 두 번 하면 두 번째가 조용히 실패한다(`The Android emulator exited with code 1`). AVD 하나에 실행 인스턴스 하나다 → 2대 테스트는 **서로 다른 AVD**(`Pixel_10` + `Pixel_B`). 새로 만들려면 `flutter emulators --create --name <이름>` |
| 33 | **두 기기로 봐야만 보이는 버그가 있다** | 음성 메시지를 넣고 한 대로 볼 땐 멀쩡했는데, 두 대로 보니 **대화방 목록 미리보기가 "대화를 시작해보세요"** 였다. 보낸 사람은 방 안에 있어 목록을 안 보기 때문에 안 드러난다. **목록·배지·미확인 수처럼 "상대 쪽에서만 보이는 화면"은 반드시 2대로 확인**할 것 |
| 31 | **`centerSlice`는 모서리를 원본 픽셀 크기로 그린다** | 9-patch식으로 늘리면 테두리가 안 굵어질 거라 기대하지만, 코너는 **스케일을 안 받아** 1080폭 원본 기준 ~90 논리픽셀 두께로 박힌다. 얇은 라운드 테두리는 이미지가 아니라 **`Border.all` + `BorderRadius`로 코드로 그릴 것**(크기·비율이 기기마다 달라 래스터는 찌그러지고 번진다) |
| 32 | **`SafeArea`는 `padding`뿐 아니라 `viewPadding`도 지운다** | 그래서 SafeArea 안에서 `MediaQuery.viewPaddingOf(context).top`을 읽으면 **0이 온다.** 배경을 상태바까지 올리려고 상단 인셋이 필요하면 `MediaQueryData.fromView(View.of(context)).padding.top`으로 **뷰에서 직접** 읽을 것 |
| 33 | **안드로이드 15+는 `systemNavigationBarColor`를 무시한다** | edge-to-edge가 강제라 색 지정이 안 먹고, **3버튼 내비**면 시스템이 가독성용 밝은 대비 스크림을 덧씌운다 — 다크 앱인데 내비 영역만 회색으로 뜬 원인. 바를 투명하게 두고 앱 배경을 비추되, `styles.xml`(values·values-night **양쪽**)에 `android:enforceNavigationBarContrast=false` / `enforceStatusBarContrast=false`를 넣어야 한다. 아이콘 밝기는 `SystemChrome`으로 지정 가능 |
| 34 | **Git Bash가 `/sdcard`를 Windows 경로로 바꾼다** | `adb shell screencap -p /sdcard/s.png`가 `C:/Program Files/Git/sdcard/...`로 둔갑해 실패 → `export MSYS_NO_PATHCONV=1`. 스크린샷은 **기기에 저장 후 `adb pull`**로 받을 것 |
| 35 | **PowerShell 5.1의 `Get-Content`/`Set-Content`는 UTF-8 한글을 깨뜨린다** | 인코딩을 안 주면 **ANSI로 읽어** 한글이 전부 뭉개진다(`?щ튆??`). 문서 일부를 잘라내려고 `Get-Content \| Set-Content -Encoding utf8`을 쓰면 **파일 전체가 손상**된다. md 편집은 **Edit 도구나 bash 리다이렉트**를 쓸 것 — 실제로 07·09를 이렇게 날렸다가 `git checkout --`으로 되돌렸다 |
| 36 | **정규식으로 여러 줄 프로바이더를 지우면 엉뚱한 곳에서 끝난다** | `provider = ...(?:.\|
)*?\}\);` 같은 비탐욕 패턴이 **안쪽 `ref.listen(...)`의 `});`** 에 먼저 걸려, 프로바이더 절반만 지우고 나머지가 남는다(실제로 `chat_provider`·`friend_provider`에서 분석 오류 60~78건). **여러 줄 블록 삭제는 정규식 말고 문자열 전체를 그대로 매칭**할 것 |
| 37 | **"N개가 한 줄에 딱 맞게"식 배율은 개수가 줄면 확대된다** | 가든 필터가 `availableWidth / (칩 폭 합)`로 배율을 구하고 있었다. 스포트라이트 칩 하나를 지우자 남은 셋이 **1.5배로 부풀었다** — 폭을 셋이 나눠 갖기 때문이다. 개수에 의존하는 배율은 **시안 배율을 상한으로 두고 넘칠 때만 줄일 것**(`min(fit, design)`) |
| 38 | **사진 위의 탭이 조용히 죽어 있었다 — 스크림이 먹고 있었다** | 달빛가든 카드에서 좌우를 눌러 사진을 넘기는 기능이 **한 번도 동작한 적이 없었다.** 원인은 가독성용 그라데이션 `DecoratedBox`다 — `RenderDecoratedBox.hitTestSelf()`가 `BoxDecoration.hitTest()`를 부르고, 사각형이면 **무조건 true**라 카드 전체를 덮은 스크림이 아래 사진의 탭을 전부 삼킨다. 겹쳐 놓는 **장식 레이어에는 항상 `IgnorePointer`**를 씌울 것(테두리에는 이미 씌워 두고 스크림에는 빠져 있었다). 더해서 `GestureDetector`의 기본값 `deferToChild`는 **`Image` 위에서 안 먹는다**(`RenderImage`는 자기를 히트테스트하지 않는다) → 사진을 탭 대상으로 쓸 땐 `behavior: HitTestBehavior.opaque`. **증상이 "아무 일도 안 일어남"이라 눈으로는 절대 못 찾는다** — 핸들러에 `debugPrint` 한 줄을 넣어 호출 자체가 오는지부터 확인할 것. <br>📌 **같은 실수가 반복돼 `TappableImage`(shared/widgets/image_viewer.dart)로 모아 뒀다** — 사진을 누르는 자리는 그걸 쓸 것 |
| 39 | **`COALESCE`가 안쪽에 있으면 "행이 없을 때"를 못 막는다** | `SELECT COALESCE(likes, 0) FROM post_stats WHERE ...` 는 **컬럼 NULL만** 막는다. 조건에 맞는 행이 아예 없으면 결과가 **0행**이라 MyBatis가 null을 돌려주고, `int`로 받는 순간 `BindingException`. 반드시 **바깥**에 둘 것: `SELECT COALESCE((SELECT ...), 0)`. 통계·집계 표는 **첫 이벤트 때 행이 생기므로 초기에는 늘 없는 상태**라 개발 중에는 잘 안 드러난다 — 실제로 새 영업일에 들어가자마자 포스트 화면이 통째로 실패했다 |
| 40 | **메뉴 항목이 있다고 동작하는 건 아니다** | 채팅창 ⋯ 의 `[프로필 보기]`가 **눌러도 아무 일도 하지 않았다.** `itemBuilder`에는 있는데 `onSelected`에 분기가 없었다 — 오래 죽어 있었고 아무도 몰랐다. 컴파일도 통과하고 분석도 조용하다. **화면을 눈으로 대조하지 않으면 영영 안 드러난다** |
| 41 | **셸 heredoc을 거치면 `
`이 한 겹 풀린다** | 파이썬으로 ARB에 `\n`을 넣었는데 파일에는 **진짜 개행**이 박혔다. JSON 문자열 안의 개행은 문법 오류라 `gen-l10n`이 그 키를 통째로 못 만들고, 증상은 엉뚱하게 `undefined_getter`로 나온다. 이스케이프가 들어가는 편집은 **스크립트를 파일로 써서 실행**할 것(heredoc에 직접 넣지 말 것) |
| 42 | **PowerShell `Start-Process -ArgumentList`가 `--args="a b c"`를 공백에서 쪼갠다** | `gradlew bootRun "--args=--x=1 --y=2"`를 넘기면 Gradle이 `Unknown command-line option '--y'`로 죽는다. 따옴표가 보존되지 않기 때문 → **bash 도구로 실행**할 것(따옴표가 그대로 간다). 설정값 여러 개를 주입해 돌리는 검증에서 매번 걸린다 |
| 43 | **`local a=$1 b="...$a..."` 는 같은 줄에서 `a`를 못 본다** | 한 줄에 여러 변수를 `local`로 선언하며 앞 변수를 참조하면 **빈 문자열**이 들어간다. 케이스별 로그 파일명이 전부 같은 이름이 되어 **결과가 서로 덮어써졌다.** `local`은 한 줄에 하나씩 |
| 44 | **`bootRun`을 백그라운드 Bash 작업으로 띄우면 그 작업이 끝날 때 같이 죽는다** | `nohup ... &` 로 띄워도 도구의 백그라운드 작업이 종료되면 자식 JVM이 함께 정리된다. 서버를 살려 둔 채 검증하려면 **서버 기동과 대기를 별도 호출로 나눌 것**(기동 → `until grep -q "Started ServerApplication"` 대기 → 검증) |
| 45 | **`MSYS_NO_PATHCONV=1`이 켜진 셸에서 `gradlew`를 부르면 JAVA_HOME이 안 먹는다** | `ERROR: JAVA_HOME is set to an invalid directory: /c/Program Files/...` — 경로 변환이 꺼져 POSIX 형식 그대로 `.bat`에 넘어간다. #34(`/sdcard`) 때문에 켜 둔 변수가 다음 명령까지 따라온 것 → **adb 호출과 gradle 호출을 같은 셸에 섞지 말 것** |
| 46 | 🚨 **`Center`는 `heightFactor`가 없으면 허용된 최대 높이까지 늘어난다** | `bottomNavigationBar`에 `Center`를 씌웠더니 **내비가 화면 전체를 차지**해 본문 높이가 0이 되고, 내비 자신은 그 안에서 세로 가운데로 가 **화면 중앙에 떠 보였다.** 오류도 경고도 안 난다. 자식 크기만 쓰려면 `heightFactor: 1`(가로는 `widthFactor`). `Align`도 같다 |
| 47 | **`Stack`은 기본이 `StackFit.loose`라 자식에게 느슨한 제약을 준다** | 그 안의 `SingleChildScrollView`가 **내용 높이만큼만 줄어든다.** 화면에 배경을 깔려고 기존 본문을 Stack으로 감싸는 순간 레이아웃이 위로 뭉친다 → 배경 Stack에는 **`fit: StackFit.expand`**. (Column+Expanded 구조는 느슨해도 채워져서 이 증상이 안 보인다 — 그래서 화면마다 다르게 나타난다) |
| 48 | **시안 좌표 표기가 Plan_4에서 바뀌었다** | Plan_3은 `X*Y` 단위 쌍(1단위 ≈ 28.4px), **Plan_4는 1080 캔버스의 픽셀값을 그대로** 적는다(`47, 106`). 같은 폴더의 `*_참고용.png`가 **옛 표기라** 둘을 섞어 읽으면 위치가 28배 어긋난다. `*_좌표값.png`가 정본 |
| 49 | 🚨 **배율이 걸리는 값과 안 걸리는 값을 섞으면 화면마다 크기가 갈라진다** | 카드 좌우에 포스트는 `AppDimens.pagePad`(24 **논리**px), 가든은 시안 값(23 **디자인**px = 8.8 논리)을 쓰고 있었다. **같은 카드인데 폭이 달랐다.** 시안에서 온 치수는 **예외 없이 `* scaleOf(context)`** 를 태울 것 — 토큰(`AppDimens`)은 시안과 무관한 자리에만 |
| 50 | 🚨 **`Row`의 줄 높이는 가장 큰 요소가 정한다 — 타이틀이 아니다** | 머리글 높이를 타이틀(66~71)로 계산했는데 실제로는 **Prime 버튼(83)** 이 정한다. 두 화면의 타이틀 크기가 달라 **카드 시작 위치가 7px 어긋났다.** 시안에서 줄 높이를 읽을 땐 그 줄에서 **제일 큰 요소**를 볼 것 |
| 51 | **외곽선 PNG마다 투명 여백이 다르다 — 같은 상자에 채우면 안 맞는다** | 실측(알파): `card_frame` 1032×1797은 선이 가장자리에 붙었는데(여백 0), `card_frame_pass` 1053×1817은 발광이 번져 **선이 사방 6~8px 안쪽**이다. 그대로 채우면 패스 쪽만 선이 안으로 들어가 **사진이 밖으로 나온다** → 여백만큼 **상자 밖으로 넓혀** 그릴 것. 곡률도 실측할 것(24인데 30을 쓰고 있었다) |
| 52 | **그림 위에 사진을 맞출 땐 곡률만으론 부족하다** | 계산이 정확할 때만 맞고, 기기 비율이 달라지면 또 삐져나온다. **사진을 선 두께만큼 안으로 밀어 넣으면** 구조적으로 못 나간다(70%만 넣으면 선 아래에 물려 틈도 안 생긴다) |
| 53 | **PowerShell은 한글이 든 `.ps1`을 못 읽는다** | 스크립트 안에 한글 문자열이 있으면 `Input string was not in a correct format` 파싱 오류가 난다(#35와 같은 인코딩 문제). 화면·이미지 실측용 스크립트는 **영어로 쓸 것** |
| 54 | 🚨 **"갓 만든 것"과 "다 사라진 것"은 DB에서 같은 모습이다** | 대화방 종료 규칙이 *"로그가 하나도 없으면 삭제"* 인데, `COUNT(*) = 0`으로 구현하면 **방을 만들자마자 닫힌다** — 갓 만든 방도 0건이기 때문이다. 기획이 "처음 만들 때는 예외"라고 따로 말했다면 그건 **예외가 아니라 기준을 잘못 잡았다는 신호**다. `마지막 활동 시각(없으면 생성 시각)`으로 바꾸면 예외 없이 하나의 규칙이 된다 |
| 55 | 🚨 **무언가를 닫으면 그걸 만드는 길이 남아 있는지 볼 것** | 친구 방을 30일 뒤 `ENDED`로 닫게 했더니 **친구인데 대화를 못 걸었다.** 방을 만드는 곳이 *친구 수락 시점 하나뿐*이라 한 번 닫히면 친구 목록의 `roomId`가 영영 비어 [대화하기]가 무반응이었다(#40과 같은 "조용한 죽음"). 수명이 생긴 자원은 **재생성 경로**를 같이 만들 것(`ChatService.ensureFriendRoom()`) — 단, **자격 검사는 그대로**(친구가 아니면 안 만든다. 모르는 사이의 방은 신청·수락으로만 생겨야 루나 비용을 건너뛰지 않는다) |
| 56 | 🚨 **"평생 N개"를 방 상태로 세면 평생이 아니다** | 무료 번역 자리를 `status='ACTIVE'`인 방으로 세고 있었다. 방에 수명이 생기는 순간 **닫힐 때마다 자리가 돌아와** 무한히 쓸 수 있게 된다. 평생 한도는 **켜 둔 이력의 수**로 세고, 그 이력 행은 **지우지 않는다**. 📌 새 수명·삭제 규칙을 넣을 때는 **그 자원을 세고 있는 쿼터가 있는지** 먼저 훑을 것 |
| 57 | **없는 경로도 404가 아니라 401이다** | 인증 인터셉터가 라우팅보다 먼저 돌아서, **오타든 삭제된 경로든 전부 401**로 돌아온다. 옛 문서의 확인법 `curl /system/gate`(게이트와 함께 삭제됨)를 그대로 따라 하면 **서버가 죽은 줄 알게 된다.** 기동 확인은 `POST /auth/social`(본문 없이) → **400**으로 할 것. 404가 안 온다는 걸 모르면 "API가 배포에 안 들어갔나"로 한참 헤맨다 |
| 58 | 🚨 **목록에서 빼는 것과 "안 보이게 하는 것"은 다르다** | 달빛가든은 차단을 **후보 산정 질의**에서만 걸렀다. 그런데 순서는 **가든에 들어올 때 한 번** 정해지고(FeedSessionStore), 그 뒤 스크롤은 전부 `selectCandidatesByIds`를 탄다 — 이쪽에는 조건이 없었다. 그래서 **A가 B를 차단해도 B가 스크롤하는 동안 A가 계속 나왔다.** 옛 주석은 *"그 사이 차단이 생겨도 한 세션이면 지나간다"* 고 **의식적으로 넘긴 것**이었는데, 차단은 잠시 뒤에 반영되면 되는 일이 아니다. 📌 **캐시해 둔 순서로 무언가를 그린다면, 그리는 시점에도 자격을 다시 볼 것** |
| 59 | 🚨 **만료를 거절로 처리하면 남이 벌을 받는다** | 받은 신청 14일 만료를 `REJECTED`로 두려다 멈췄다. 거절에는 **1일 재신청 금지**(V18)가 딸려 있어서, **내가 답을 안 했을 뿐인데 상대가 다시 신청도 못 하게 된다.** 상태값을 재활용하기 전에 **그 값에 붙어 있는 부수효과**를 먼저 셀 것 — 이름이 비슷하다고 뜻이 같지 않다(EXPIRED를 따로 만들었다, V24) |
| 60 | **같은 규칙인데 표 구조가 달라 처리도 갈린다** | 14일 만료가 대화 신청은 **상태 변경**, 친구 신청은 **행 삭제**다. `friendships.pair_key`가 UNIQUE라 만료 행을 남기면 **그 사람에게 다시 신청할 수 없다.** 한 규칙을 두 도메인에 넣을 때는 각 표의 **유니크 제약**을 먼저 볼 것 |
| 61 | **배치 검증은 개발 DB 전체를 건드린다** | 만료 배치를 처음 돌렸더니 예상 2건이 아니라 5건이 나왔다. 남의 계정의 35일 된 신청 3건이 같이 정리된 것 — **코드가 아니라 내 검증 코드가 틀렸다**(전역 배치를 내 계정 기준으로 셌다). 배치 결과 수를 `==`로 단정하지 말 것 |
| 62 | 📌 **고친 뒤에는 되돌려서 실패하는지 볼 것** | 가든 차단 누수는 고친 코드로 테스트가 통과해도 *원래 통과했을 수도* 있다. 매퍼만 `git stash`로 되돌리고 서버를 다시 띄워 **차단한 사람이 2페이지에 그대로 나오는 것**을 눈으로 확인한 뒤 복구했다. 이 왕복이 없으면 "고쳤다"가 아니라 "고쳤다고 믿는다"가 된다 |
| 63 | 🚨 **일본어 그림은 규격이 다르게 온다 — 그리고 자리보다 넓을 수 있다** | *"같은 규격으로"* 를 그렇게 적어 놓고 **첫 일본어 전달본부터 달랐다**(`달빛가든` 146 → 「月光ガーデン」 232). 규격을 목록에 함께 적어 해결했는데, **탭 한 칸이 206px이라 그래도 넘쳤다** — 일본어로 켜니 옆 글자와 겹치고 맨 오른쪽은 잘렸다. 📌 **자리에 맞춰 줄이는 보정**(비율 유지 축소)을 넣어 두면 규격이 맞는 그림이 왔을 때 저절로 안 걸린다. 그리고 이건 **한국어로 테스트하면 절대 안 보인다**. 🔴 **"한국어와 같은 폭으로 다시 받자"는 틀린 처방이다** — 한국어 폭(146)이 더 좁아 글자가 **더** 작아진다. 여럿이 한 줄에 서는 자리의 기준은 "같은 규격"이 아니라 **"제 칸 안에"** 이고, 글자를 키우려면 **규격이 아니라 문구**를 줄여야 한다 |
| 64 | 🚨 **시안에서 온 줄 폭을 상수로 굳히지 말 것** | 달빛가든 필터 줄을 시안의 `1031`로 박아 뒀는데, `달빛 한마디` 그림이 330 → **335**로 커진 전달본에서 **줄이 1.9px 넘쳐 잘렸다.** 놓을 것들의 **합으로 재면** 그림 규격이 바뀌어도 저절로 맞는다. 시안 숫자는 **그때의 그림 크기**일 뿐이다 |
| 65 | **전달본 파일명은 규칙적이지 않다 — 경로를 조립하지 말 것** | 주메뉴 그림이 `menu_post_icon_`·`menu_garden_icon_`인데 대화방만 `menu__room_icon_`(밑줄 둘), 친구만 `main_menu_icon_friend_`(접두어·어순이 다름)였다. 이름으로 조립하면 **그 둘만 조용히 못 찾는다**(그림 자리가 비고 오류는 안 난다) → 경로를 **명시**할 것 |
| 66 | 📌 **새 전달본이 오면 먼저 해시로 갈라 볼 것** | 69장을 받았는데 **46장이 기존과 픽셀까지 같았다**(개명일 뿐). 갈라 두지 않으면 "전부 새로 붙인다"고 착각해 **진짜 바뀐 23장**을 놓친다. `tools/spec/diff_docx_text.py --media`와 같은 발상이다 |
| 67 | 🚨 **시안이 좌표를 따로 줬다면 Row로 묶지 말 것** | 포스트 카드의 하트·말풍선을 한 `Row`에 붙여 뒀는데, 시안은 둘 사이를 **260이나 벌려** 놓았다 — 그 틈이 **좋아요 수가 놓이는 자리**였다. 붙이면 숫자가 들어갈 곳이 없어 넷이 몰린다. PICK도 `[TOP]` 바로 옆이 아니라 106 떨어져 있다. **좌표를 따로 준 것은 각자 제자리가 있다는 뜻이다** |
| 68 | 🚨 **컨트롤을 "사진 상자"에 얹으면 시안 좌표가 밀린다** | 카드 안 컨트롤이 사진을 자르는 안쪽 Stack에 있었다. 그 상자는 사진이 외곽선 밖으로 못 나가게 `photoInset`만큼 줄여 둔 것이라 좌표가 그만큼 밀리고, **앨범패스 여부에 따라 밀리는 양까지 달라진다**(4.9 vs 9.1). 시안 좌표를 쓰는 층은 **카드 상자**에 얹을 것 |
| 69 | **`adb push`에 `MSYS_NO_PATHCONV=1`을 쓰면 원본 경로가 깨진다** | 기기 경로(`/sdcard/...`)는 변환을 막아야 하는데(함정 #34), 그 변수를 켜면 **로컬 윈도우 경로까지** 변환이 안 돼 `cannot stat`이 난다. 원본은 `C:/...` 형태로 넘길 것 |
| 70 | **미포맷 저장소에서 한 파일만 `dart format` 하지 말 것** | 이 저장소는 103개 중 51개가 미포맷이다. 한 파일만 포맷하면 **491줄이 바뀌어 실제 변경이 묻힌다**(리뷰가 불가능해진다). 포맷을 도입하려면 **따로 한 커밋으로** 전체를 돌릴 것 |
| 71 | 🚨 **분석해서 적어 둔 변경이 반영 안 된 채 목록만 남을 수 있다** | 2026-09-19에 찾은 어긋남 둘(관심사 3 vs 8 · 대화 신청 150 vs 200)은 **새로 발견된 것이 아니었다** — [12 §5](12-plan3-diff.md)가 **2026-08-29에 이미 둘 다 `🟡 @Size라 코드 수정`으로 적어 뒀고** D1에 *"이미 8개 고른 사용자는 앞 3개만 남긴다"* 는 답까지 받아 뒀다. 그런데 같은 줄의 **댓글 50자만 반영되고 나머지 둘은 조용히 빠졌으며**, V19는 오히려 시안(`0/200`)만 보고 **반대 방향으로**(100 → 200) 갔다. 🚨 **목록을 만들면 "했다"는 착각이 생긴다** — 적어 두는 것과 반영하는 것은 다른 일이다. 📌 변경 목록은 **항목마다 체크오프**하고, 단계가 끝날 때 **설정값과 한 번 대조**할 것(숫자가 든 문단만 뽑으면 몇 분이다). 오늘 그렇게 전수 대조해 보니 나머지 8개 항목은 전부 맞았다 |
| 72 | **전달본을 파일명으로 세면 맞출 수 없다** | 69장 중 **13장이 개명**돼 있었다(`_jap` → `ja/`, `_kor` → 원문, 공백 든 이름). 이름으로 비교하면 "빠진 13장"처럼 보이고, 개수만 세면 맞는지 알 수 없다. **해시로 갈라야** 빠진 것·개명된 것·저장소에만 있는 것이 구분된다(#66의 반대 방향 — 그때는 같은 그림을 새 그림으로 착각했다) |
| 73 | **winget으로 깐 Python은 열려 있던 셸에서 안 잡힌다** | PATH는 **새 셸부터** 반영되는데, 그 전까지는 윈도우 스토어 별칭이 먼저 잡혀 *"Python was not found"* 가 뜬다 — **설치가 실패한 것처럼 보인다.** 그 셸에서는 `~/AppData/Local/Programs/Python/Python312/python.exe`를 절대경로로 부를 것. 한글 출력이 깨지면 `PYTHONUTF8=1 PYTHONIOENCODING=utf-8` |
| 74 | **docx 이미지가 `r:embed`가 아니라 `v:imagedata r:id`일 수 있다** | 이 기획서는 **VML**로 그림을 넣어 둬서, DrawingML 기준(`r:embed`)으로 찾으면 **0장**이 나온다(그림은 31장 있다). 어느 쪽인지 먼저 세어 볼 것. EMF는 Read로 못 보므로 .NET `System.Drawing.Imaging.Metafile`로 PNG 변환해서 봤다 |
| 75 | 🚨 **기획 답을 옮겨 적는 것도 틀릴 수 있다 — 특히 "바꾸지 말라"는 답은** | 본문·시안이 어긋난 곳 둘을 물어 답을 받았는데, 관심사를 *"8개 유지"* 로 잘못 옮기고 **그 위에 교훈까지 세웠다**(*"본문이 이긴다는 규칙이 아니다"*). 실제 답은 **3개**였고, 둘 다 본문이 맞았다. 🚨 **"바꾸지 말라"는 답은 코드가 그대로라 검증할 것이 없다** — 그래서 틀려도 아무 데서도 안 걸린다. 바꾸는 답은 컴파일·테스트가 잡아 준다. 📌 값을 **바꾸지 않기로 한 결정일수록** 받아 적은 숫자를 한 번 되읽을 것 |
| 76 | 🚨 **컬럼 폭을 좁히면 서버가 아예 안 뜬다** | `varchar(200)` → `varchar(150)`은 넘치는 행이 하나라도 있으면 MariaDB가 `Data too long`(1406)으로 ALTER를 거부하고, **Flyway가 실패해 기동 자체가 막힌다**(넓힐 때는 이런 게 없어서 방심하게 된다 — V19가 *"반대로 좁힐 때만 조심하면 된다"* 고 적어 둔 그 경우다). 좁히는 마이그레이션은 **넘치는 행을 먼저 자르고** 폭을 줄일 것. 자르는 것도 기록으로 남길 것 |
| 77 | **한도는 네 군데에 흩어져 있다** | 대화 신청 한마디를 150자로 바꾸는 데 ① 설정값 ② `@Value` 폴백 ③ DB 컬럼 폭 ④ **클라의 폴백 기본값**을 다 고쳐야 했다. 클라는 서버가 준 `maxLength`를 쓰지만 못 받을 때의 기본값이 따로 있어서, 그것만 200으로 남으면 **입력칸이 200자를 받아 놓고 전송에서 거절당한다** |
| 78 | 🚨 **머티리얼 아이콘(`Icons.*`)은 결정이 아니라 자리 표시다** | 관심사 시트를 보고 *"이 화면은 코드로 그리니 새 그림이 필요 없다"* 고 기록했는데, 기획은 **버튼·아이콘이 전부 이미지**라고 답했다. **코드가 지금 그렇게 그린다**는 것과 **그렇게 그리기로 되어 있다**는 것을 혼동한 것이다. `Icons.*`는 화면이 멀쩡해 보이게 만들어서 **완성된 자리처럼 읽힌다** — 실제로는 아무것도 안 온 자리다. 📌 리소스 상태를 판단할 땐 **화면이 아니라 [08](08-assets-checklist.md) 목록**을 볼 것. 그리고 받은 한 장이 **아이콘+라벨 한 장**이면 언어별 두 벌이 필요해져 요청 규모가 두 배가 된다(37 → 74장) |
| 79 | 🚨 **내용이 화면에 딱 맞는 스크롤뷰는 "움직이는데 아무 데도 안 가는" 상태가 된다** | 포스트 화면은 카드 높이를 남은 높이로 계산해 **한 화면에 정확히 들어찬다.** 그런데 `AlwaysScrollableScrollPhysics`가 남아 있어(당겨서 새로고침용) 위아래로 끌면 **안드로이드 12+ stretch 오버스크롤로 화면 전체가 늘어났다** — 스크롤이 있는 줄 알고 끌었는데 아무 일도 안 일어난다. 오류도 경고도 없다. 📌 **스크롤이 필요 없는 고정 화면이면 `NeverScrollableScrollPhysics`로 막을 것**(위젯을 걷어내는 것보다 낫다 — 짧은 기기에서 오버플로 줄무늬 대신 잘린다). 대신 **당겨서 새로고침이 사라진다**는 것을 같이 결정할 것 |
| 80 | 🚨 **"공유했다"와 "보여 줄 것이 있다"는 다르다** | 달빛가든 후보 조건이 `published_at IS NOT NULL`뿐이라 **사진 0장인 빈 카드**가 떴다(이름·나이·사진 전부 null인 검은 칸). 공유는 사진 1장 이상이어야 하지만 **그 뒤에 지울 수 있고**(교체 3회), `deletePhoto()`는 `published_at`을 지우지 않는다. 📌 **목록에 넣는 조건은 "상태 플래그"가 아니라 "실제로 그릴 것이 있는가"로 쓸 것.** 조건은 후보 산정과 페이지 재조회 **두 쿼리 모두**에 넣어야 한다(#58) |
| 81 | ⚠️ **검증 스크립트가 만든 데이터가 실기기 화면에 나타난다** | 위 빈 카드의 실제 출처는 `tools/verify/_common.py`의 `publish_post()`였다 — posts만 넣고 `post_photos`를 안 넣어서, 그 계정 17개가 **가든에 검은 칸으로 떠 있었다.** 스크립트는 API를 거치지 않고 DB에 직접 넣으므로 **서버가 막는 조건을 그냥 통과한다.** 📌 검증용 데이터도 **실제 API가 만들어 내는 모양과 같게** 만들 것, 그리고 **끝나면 지울 것** |
| 82 | 🚨 **Flutter `maxLength`는 글자 모양 단위, 서버·DB는 코드포인트 단위다** | 기획사항이 *"공백·이모지·특수문자까지 모두 문구로 취급"* 이라 한도를 100으로 맞췄는데, `TextField(maxLength:)`는 `👍🏽`(코드포인트 2)·`👨‍👩‍👧`(5)를 **1로 센다.** 그대로 두면 **화면은 100자를 받아 놓고 서버·`VARCHAR(100)`이 거절**한다. `maxLength`를 쓰지 말고 코드포인트로 세는 입력 규칙(`shared/widgets/request_message_input.dart`)으로 막을 것. 자를 때는 **글자 모양 단위로** 잘라야 결합 이모지가 반쪽으로 남지 않는다 |
| 83 | **서버가 앞뒤 공백을 다듬고 세면 "공백도 한 글자" 검증이 헛돈다** | 검증에서 `공백 50 + 글 51`을 보냈더니 통과해서 버그인 줄 알았다 — 서버가 **저장되는 글 기준**(앞뒤 공백 제거 후)으로 세기 때문이다. "공백도 센다"는 **글 사이에** 공백을 넣어 확인할 것 |
| 84 | 🚨 **기획서에서 문장이 빠졌다고 동작까지 빠진 건 아닐 수 있다** | 260919판 6-1·6-2는 통째로 다시 쓰이며 *나가기·신고·차단 시 목록 삭제*, *받은 신청 14일 만료*, *[포스트 정보]의 신고·차단* 문장이 **사라졌다.** "기획서에 없으면 사라진 것으로 본다"(12 §6)를 그대로 적용하면 **V24 만료·차단 정리를 걷어내야** 한다. 문장이 빠진 이유가 **정리(한 줄로 합침)** 인지 **폐지**인지는 문서만으로 모른다 — **동작은 남기고 안건으로 올렸다**([10 §0-2](10-open-questions.md)) |
| 85 | 🚨 **시안 높이를 그대로 쌓으면 짧은 폰에서 조금 넘치고, 그 조금이 "울렁임"이 된다** | 받은 신청 팝업은 시안(1080×2640)대로 쌓으면 2344px인데, 갤럭시 S24+는 폭 기준으로 환산하면 세로가 약 2340이라 **몇 픽셀 넘쳐** 스크롤뷰가 살짝 움직였다(끌면 울렁인다). 스크롤을 **막기만 하면 아래 버튼이 잘린다.** 📌 고정 크기로 쌓지 말고 **늘어나도 되는 칸 하나**(여기선 사진)가 `Expanded`로 **남는 높이를 먹게** 할 것. 그 칸의 테두리 그림이 세로로 늘면 모서리가 타원이 되므로 **사진도 같은 비율의 타원**으로 자른다(#51·#52). #79(포스트)와 같은 뿌리 — **스크롤이 필요 없는 화면은 스크롤이 없어야 한다** |
| 86 | 🚨 **두 사람이 한 행을 같이 쓰는 표에 "내 설정"을 칼럼 하나로 넣지 말 것** | `friendships`는 A-B 관계가 **한 행**이다. "목록 상단 고정"을 `pinned` 칼럼 하나로 두면 A가 고정하는 순간 **B의 목록에서도 A가 고정**된다. 신청한 쪽·받은 쪽 칼럼을 **둘** 두고 `CASE WHEN requester_id = 나`로 고른다(V27). 별도 표로 빼지 않은 이유: 해제·차단이 **행 삭제**라 칼럼이면 고정도 저절로 사라진다 — 따로 두면 다시 친구가 됐을 때 **옛 고정이 되살아난다**(verify_friend §5가 지킨다) |
| 87 | **Gradle `bootRun` 백그라운드 작업을 멈춰도 서버 java는 남는다** | 작업(래퍼)을 멈췄는데 8080이 계속 응답했다 — 자식 `java.exe`가 살아 있다. 다시 띄우기 전에 `Get-NetTCPConnection -LocalPort 8080`으로 PID를 찾아 `Stop-Process`할 것. 안 그러면 **새 설정(예: `APP_TRANSLATE_PROVIDER=mock`)이 안 먹은 옛 서버**를 보고 헤맨다 |
| 88 | 🚨 **안드로이드 뒤로 키는 자판만 내리고 포커스는 그대로 둔다** | 자기소개를 "포커스가 풀릴 때 저장"으로만 만들었더니, 뒤로 키로 자판을 내린 사람의 글이 **저장되지 않았다**(실기 확인). 게다가 그 상태로 시트·창을 열었다 닫으면 **포커스가 칸으로 돌아와 자판이 다시 올라온다**(Flutter가 닫힌 라우트 밑의 포커스를 되살린다). 📌 입력 칸 저장은 **입력이 멈추고 잠시 뒤(디바운스) + 포커스 해제** 둘 다 걸고, 다른 창을 열기 **전에** `unfocus()` 할 것(`profile_screen.dart`) |
| 89 | **흰 화면을 닫은 뒤 상태바 시계가 검은 바탕에 묻힌다** | 흰 [미리 보기]가 `AnnotatedRegion(dark)`로 상태바 글자를 어둡게 바꿨는데, 메인 셸은 상태바 자리를 `SafeArea`로 **비워 둬서** 그 자리를 다시 정하는 위젯이 없다 → 닫아도 어두운 글자가 남았다. 📌 밝은 화면은 **닫을 때(`dispose`) `SystemChrome.setSystemUIOverlayStyle(light)`로 되돌린다**(`profile_preview_view.dart`). 셸 아래 화면의 `AnnotatedRegion`은 상태바 자리에 닿지 않아 **효과가 없다** |
| 90 | 🚨 **`centerSlice`(9분할 늘이기)에 `scale`을 같이 주면 안 늘어난다** | 자기소개 회색 칸(`aboutme_testbox`)을 `DecorationImage`/`Image.asset`에 `centerSlice` + `scale: 1/s`로 깔았더니, 글이 길어져 칸이 커져도 **회색이 처음 크기에 머물러 글자가 밖으로 넘쳤다**(실기 확인). Flutter가 조각 경계를 구할 때 그림 픽셀과 논리 픽셀을 섞어 빼기 때문이다. 📌 `scale` 없이 **시안 픽셀 크기(950 × 높이/s)로 늘려 그린 뒤 `FittedBox`로 통째로 줄인다**(`profile_screen.dart` `_IntroBox`) |
| 91 | **`resizeToAvoidBottomInset: false` 화면의 스낵바는 키보드 뒤에 숨는다** | 달빛 한마디 등록 시트는 배경 그림이 밀려 찌그러지지 않게 Scaffold가 키보드를 무시하게 했는데, 그러자 **"200자까지 입력할 수 있어요" 안내가 키보드 아래에 떠서 안 보였다**(실기 확인 — 글자가 왜 안 들어가는지 모른다). 📌 ✅ 지금은 스낵바를 안 쓴다(12-24) — 안내는 `ConfirmDialog.notice`로 띄우면 자판을 알아서 피한다 |
| 92 | **`Row`에 `Flexible`과 `Spacer`를 같이 두면 남는 폭을 반씩 나눈다** | 목록 셀 이름 줄을 `Flexible(이름) … Spacer() [원문보기] >`로 짰더니 **`>`가 셀마다 다른 자리**에 섰다 — 둘 다 flex 1이라 남는 폭을 나눠 가진다. 📌 왼쪽 묶음을 `Expanded(Row(...))`로 감싸고 `Spacer`를 빼면 오른쪽 버튼이 늘 끝에 붙는다(`daily_list_screen.dart`) |
| 93 | 🚨 **`autoDispose`인데도 화면을 다시 열면 옛 값이 나온다** | 달빛 한마디의 "오늘 이미 답했나"를 `FutureProvider.autoDispose`로 두고 화면을 닫았다 다시 열었더니, 서버에선 답이 지워졌는데 **옛 값("답함")으로 타이틀을 건너뛰었다**(실기 확인 — 앱을 껐다 켜야 맞았다). Riverpod은 버릴 provider를 **다음 프레임에** 치우는데, 뒤 화면(가든)이 가만히 있으면 그 다음 프레임이 곧 **새 화면이 같은 provider를 다시 구독하는 프레임**이라 버려지지 않는다. 📌 들어올 때 반드시 새로 읽어야 하는 값은 **첫 `didChangeDependencies`에서 `ref.invalidate`** 할 것(`initState`에서는 `ref`를 못 쓴다 — `dependOnInheritedWidgetOfExactType … before initState() completed`로 빨간 화면). `daily_intro_screen.dart` |
| 94 | **`centerSlice` + `scale`은 늘이기 전에 단언부터 깨진다** | 채팅창 말풍선을 `DecorationImage(centerSlice:, scale: 1/s, fit: fill)`로 깔았더니 `centerSlice was used with a BoxFit that does not guarantee that the image is fully visible`로 빨간 화면 — 내부에서 `원본/배율×배율 == 원본`을 **부동소수로 비교**한다(#90과 같은 뿌리). 📌 9조각은 **`CustomPainter`에서 `canvas.scale(s)` 후 그림 원본 픽셀 좌표로 `drawImageNine`** 을 부를 것 — 모서리가 배율대로 줄고 단언도 없다(`chat_screen.dart` `_SlicedBubble`) |
| 95 | **에셋 파일 이름을 바꾸면 `flutter test`가 옛 이름을 찾는다** | `button_kakao.png` → `button_kakao_kr.png`로 옮겼더니 위젯 테스트가 *"Unable to load asset"* 으로 실패했다 — 파일도 `pubspec.yaml` 선언도 맞는데, 테스트용 에셋 묶음 `build/unit_test_assets/`가 **옮기기 전 그대로** 남아 있었다. 📌 에셋을 옮기거나 지운 뒤 테스트가 이상하면 `build/unit_test_assets`만 지우고 다시 돌린다(`flutter clean`까지는 필요 없다 — 다른 세션의 빌드도 날아간다) |
| 96 | **검증용 사진을 `seed/…` 키로 넣으면 앨범 삭제가 시드 그림 파일을 지운다** | 에뮬 계정 포스트에 `seed/temp/01_post1.jpg`를 가리키는 행을 넣고 [포스트 앨범 관리]에서 X → [등록하기] 했더니 **`temp-01` 봇의 포스트 그림이 디스크에서 사라졌다** — 삭제·교체·앨범 등록은 빠진 사진의 **파일도** 지운다(키가 남의 것이어도 DB 행만 보고 지운다). 📌 화면 확인용 사진은 **지워도 되는 키**(`verify/…`)로 넣거나 지우기를 누르지 말 것. 지워졌으면 `tools/demo`에서 `python -c "import seed_users as s; s.make_photos(s.build_users())"`(그림만 같은 시드로 다시 그린다 — DB는 안 건드림) |

---

## 4. 세션 로그

> 📌 **여기까지가 다른 기기와 싱크된 범위다**(2026-09-19, 대화방 UI 개편 + V26 + 확인창·팝업 스크롤 제거 + **친구 화면 개편 V27**).
> 다음에 할 일은 [09 인수인계](09-next-task-handoff.md) §2의 **막힌 것 3건**에서 고른다(A·B가 해소됐다).
> 다음 "싱크용 문서" 요청은 **그 이후 작업부터** 정리하면 된다.


### 2026-12-31 [그 외] — 수정사항 20261231 묶음 검수 (배포·빌드는 아직)

- 가든 → 프로필 → 대화방 → 친구 → 한마디 → 포스트 → 가든(반복) 순서로 모두 끝(`c6605bc`~`2d11f7d`). 커밋마다 읽고 시험을 다시 돌렸다. **서버·DB·ARB는 바뀐 것이 없다** → 배포 없이 앱 빌드만 하면 된다.
- 합친 앱: 분석 0 · 앱 시험 322 통과 · ARB 504/504 · 그림 대조 다름 0. 에뮬(한국어)에서 가든 기울기·되돌아옴, 상세 [원문] 왼쪽, 앨범 끌기·[앨범 등록] 팝업, 친구 상세 글 크기, 관심사 비활성/활성을 눈으로 봄.
- 이번 검수에서 다시 안 본 것: 한마디 본문(그 세션이 에뮬로 봄) · 일본어 화면 · 실기기(앨범 끌기 손맛·진동은 새 빌드로 확인할 것).
- 📦 빌드 `20261231-2.apk`(19:25, 코드 `cbcb0aa`, AWS 서버) — 사용자 요청으로 **바탕화면에만** 두고 드라이브에는 올리지 않았다. 드라이브의 최신은 아직 `20261231-1`(이 묶음이 안 들어간 것)이고, 오늘 도구로 올리면 이름이 똑같이 `-2`가 된다.
- 📦 빌드 `20261231-3.apk`(19:56, 코드 `a171bff` — 앨범 나가기 팝업까지) — 역시 **바탕화면에만**. 드라이브에 올릴 때는 이것(또는 더 새것)을 쓸 것.
- ❓ 사용자 답 기다림: 앨범에서 나갈 때 팝업 바깥을 누르면 화면에 남길지 · 볼 사람이 둘뿐일 때 가든 노출 수가 두 배로 세어지는 것(그대로 두기를 권함) · 300자 친구 소개(답 없으면 지금처럼 다 보여 줌).

### 2026-12-31 [가든] — 끝까지 넘기면 처음부터 다시 나온다 (수정사항 20261231 맨 끝)

- 기획서 4-1 "소진 되었을 경우, 다시 반복하여 출력" · 사용자 "다시 보여주는 쪽으로". 다음 쪽이 없고 **한 명 남으면** 커서 없이 다시 받아 뒤에 잇는다(`FeedController._topUp`). 서버는 그대로 — 안 본 사람이 없으면 넘긴 사람까지 다시 준다.
- 방금 넘긴 얼굴은 다시 받은 것의 **맨 뒤**로. 두 명이면 번갈아, 한 명뿐이면 넘긴 뒤 그 사람이 다시(처음 장부터).
- **되풀이해 부르지 않는다**: 카드가 빠질 때(넘김·신고·차단)만, 한 번에 하나. 0명이거나 새로 붙은 사람이 없으면 거기서 멈춘다. 넘긴 것이 서버에 닿은 뒤에 부르고, 받는 도중 차단한 사람은 거르고, 필터를 바꾸면 옛 결과는 버린다.
- **못 받으면**: 카드가 남아 있으면 조용히 두고 다음에 넘길 때 다시. 하나도 없으면 "피드를 불러오지 못했어요" + [다시 시도]가 뜨고, 탭에 돌아오기만 해도(1분을 안 기다리고) 다시 받는다. 그 화면에 `ApiException(...)`이 그대로 보이던 것도 안내 글로 바꿈.
- 같은 사람이 날아가는 도중 다시 와도 되게 `SwipeDeck`의 카드 key에 넘긴 횟수를 붙였다(전에는 날아가던 카드가 사라졌다).
- 📌 **노출(전환율 분모)**: 다시 받은 쪽에 화면에 남은 한 명도 들어 있어 한 바퀴에 한 번 더 세어진다. 사람이 많으면 묻히지만 **두 명뿐이면 넘길 때마다** 둘 다 세어 실제의 두 배다. 정확히 하려면 서버가 "보여 준 순간"을 따로 받아야 한다 — 이번에는 안 바꿈.
- 확인: 분석 0 · 앱 시험 전체 통과(`garden_swipe_test` 24 — 이제 모두 폰의 흔들림 허용값 8dp로 돈다) · 에뮬+로컬 서버: 두 명 번갈아, 한 명 다시, 40명을 45번 넘겨 한 바퀴 넘김, 가만히 두면 요청 0, 서버를 끄고 넘기기 → 안내 → 켜고 탭에 돌아오면 복구. 실기기는 안 봄. 배포·빌드 안 함.

### 2026-12-31 [포스트] — 수정사항 20261231: 앨범 관리 9칸의 끌어 옮기기가 잘 잡히게

- 🔴→✅ **안 잡히던 까닭을 에뮬에서 재현했다**: 끌기가 허락하는 손끝 흔들림은 **폰의 설정값(8dp)**을 따르는데(`MediaQuery.gestureSettings` ← 안드로이드 `ScaledTouchSlop`), 기본 0.5초를 누르는 동안 그만큼만 움직여도 끌기가 취소됐다. 옛 앱은 0.8초를 눌러도 12dp쯤 흔들리면 안 집혔다. ⚠️ **위젯 시험의 기본값은 18dp라 이 문제가 안 드러난다** — 끌기·밀기 시험은 `tester.view.gestureSettings`에 폰 값을 넣을 것.
- 집히는 시간 0.5 → **0.2초**, 흔들림 8 → **30dp**(스크롤이 없는 화면이라 헷갈릴 동작이 없다). 집히면 사진이 1.1배로 커지고 그림자 + 길게 누르기 진동.
- 끄는 동안 다른 사진이 미끄러지며 자리를 비키고 놓을 칸이 비어 보인다. 빈 칸 = 맨 뒤, 격자 밖 = 제자리. **TOP·자물쇠는 칸에 고정**이라 사진을 따라가지 않는다.
- **톡 누르기는 지금대로 0.5초까지 바꾸기** — 0.2초에 집혀도 안 움직이고 0.5초 안에 떼면 바꾸기로 친다. X는 끌기 바깥으로 빼서 느리게 눌러도 지우기다(대신 X 위에서는 끌기가 시작되지 않는다).
- 그대로인 것: [등록하기]를 눌러야 저장 · 스크롤 없음 · 순서만 바꾸고 `<`로 나가도 [앨범 등록]을 묻는다. 서버 변경 없음.
- 확인: analyze 0 · 앱 시험 308(새 `post_album_drag_test` 11) · 에뮬+로컬 8081에서 한·일로 직접 끌기(앞→뒤 · 뒤→앞 · 빈 칸 · 격자 밖) · 등록 뒤 앱을 껐다 켜도 순서 유지 · 팝업 셋([앨범 등록]·등록 완료·[사진 삭제]) 화면 가운데. **안 본 것**: 실기기(진동 세기 · 손맛). AWS 배포·드라이브 빌드 안 함.
- ✅ `<`로 나갈 때의 [앨범 등록]에서 **팝업 바깥을 누르거나 뒤로 가면 바꾼 순서 그대로 화면에 남는다**(사용자 12-31 "화면에 남게" — 전에는 [아니요]와 같게 되어 버리고 나갔다). [아니요]는 그대로 버리고 나간다. 🧩 공용 `ConfirmDialog`에 **`ask`**를 더했다: `show`와 같은 팝업인데 바깥 누름을 `null`로 알려 준다. `show`를 쓰는 다른 화면은 달라지지 않는다. 확인: analyze 0 · 앱 시험 324(새 2). 에뮬·실기기로는 안 봤다. 바탕화면용 빌드 `20261231-2`에는 없다.

### 2026-12-31 [달빛 한마디] — 사람들이 올린 글의 본문 1.5배 (수정사항 20261231)

- [답글 목록] 셀과 [답글 상세](내 한마디 포함)의 본문 **32 → 48**. 두 곳이 늘 같도록 글자 모양을 `WordArt.body` 한 곳에 뒀다. 줄 높이는 1.62 → **1.4**(비율 그대로면 줄 사이가 너무 벌어진다), 본문·사진·♥ 줄 사이는 조금씩 넓혔다.
- 그대로 둔 것: 주제 글씨 · 이름·나이·시간 · ♥/💬 수 · **댓글 본문 33**(나란히 봐도 본문과 댓글이 구별돼 어색하지 않았다) · [내 한마디 등록]의 입력 글.
- 확인: analyze 0 · 앱 시험 297(새 `daily_body_size_test` 4 — 200자 한·일 × 높이 2424·1920에서 크기·넘침·이름 줄/[원문보기]/사진과 겹침) · 에뮬+로컬 8081: (한·일) 200자 글이 목록과 상세에서 다 보임 · 내 한마디. 팝업은 가운데로 뜬다 — (한) 신고·차단 물음, (일) 내 글 좋아요 안내. `⋯` 메뉴는 아래 그대로. 한마디에는 **삭제 팝업이 없다**. **안 본 것**: 신고·차단의 완료 팝업(이번에는 누르지 않음) · 실기기. 서버 변경 없음. AWS 배포·드라이브 빌드 안 함.

### 2026-12-31 [친구] — 수정사항 20261231: 친구 상세 둘의 글을 프로필과 같은 크기로

- `friend_post_view.dart`의 `_Message`(두 상세가 같이 씀): 48 → `ProfilePreviewView.introStyle(s)`(57.6), 최대 높이 560 → `RequestDetailArt.textMaxHeight(...)`. 대화방 [받은 신청] 상세와 같은 규칙.
- **신청 한마디(100자)**: 한·일, 높이 1920~2640 모두 57.6 그대로.
- **친구의 소개(최대 300자)**: 사진을 폭의 절반(506)까지 줄이고도 모자라면 글자가 준다. 통째로 축소하면 오른쪽이 비고 글자가 더 작아져서, 여기는 **줄을 다시 나누며** 들어가는 가장 큰 크기를 찾는다(폭을 다 씀). 300자일 때 한국어 1920에서 37~39 · 2424에서 51~55 · 2640에서 57~57.6, 일본어 37 · 49~50 · 55.
- [사진 등록 안내]: 이름·나라·오른쪽 아래 핀과 안 겹친다(시험 + 에뮬 1080×1920). 고칠 것 없음.
- 팝업이 가운데로 돌아간 뒤 친구 화면 확인: 거절 완료(한) · 수락 완료 · 해제 물음 · 해제 완료 · 저절로 뜨는 [친구 수락](일) 모두 가운데. `[친구 관리]`는 아래 그대로. 고칠 것 없음.
- ✅ **정해짐**(사용자 12-31 "지금대로 둔다"): 소개를 300자까지 쓴 친구는 사진이 폭의 절반 높이로 낮아진다. 글을 `...`로 자르지 않는다.
- 확인: analyze 0 · 앱 시험 293(새 `friend_post_text_test` 11) · 에뮬+로컬 서버 한·일. **안 본 것**: 내가 보내는 [친구 신청] 팝업(친구 화면에서는 안 뜬다 — 프로필·채팅창 몫) · 실기기. 서버·DB 변경 없음, 배포·빌드 안 함.

### 2026-12-31 [대화방] — 수정사항 20261231: [받은 신청] 상세의 글을 프로필과 같은 크기로

- `received_request_screen.dart`의 신청 글 48 · 1.2 → `ProfilePreviewView.introStyle(s)`(57.6 · 1.309). 색은 전과 같은 회색이라 그대로.
- **높이 규칙**: 글 칸 최대 560을 없앴다 — 100자가 7줄(572)이면 넘쳐서 글이 줄어들었다. 이제 **사진이 506(폭의 절반)이 될 때까지 양보**하고, 그보다 길 때만 글자가 준다(`RequestDetailArt.textMaxHeight` · `photoMinHeight`). 1080×1920에 아래 버튼 줄이 있어도 100자가 그대로 들어간다. 시안 높이에서 짧은 글은 사진·버튼 자리가 그대로.
- **[사진 등록 안내]**(`PopupLockGuide`, 친구 상세도 씀): 사진이 낮아지면 이름·나라와 겹쳐서, 그때만 이름 아래 칸으로 내리고 모자라면 줄인다. 사진이 920보다 높으면 전과 같이 가운데.
- 대화방 쪽 다른 포스트 정보 창은 **없다** — [보낸 신청] 목록이 없고(12-24 확정), [프로필]은 프로필 화면을 그대로 연다. 옛 `post_info_screen.dart`는 여는 곳이 없어 손대지 않았다.
- 📌 **`/friend`에게**: `friend_post_view.dart`의 `_Message`도 같은 두 가지(`introStyle` · `textMaxHeight`)를 쓰면 된다. 안내 조각은 이미 함께 바뀌었다.
- 확인: analyze 0 · 앱 시험 282(100자 한·일 × 높이 넷, 안내 겹침 한·일, 사진 최소 높이 추가) · 에뮬+로컬 서버: 100자 한(일본 사람)·일(한국 사람), 1080×1920에서 짧은 글·100자. [사진 등록 안내]는 시험이 그린 그림으로만 봄. **안 본 것**: 실기기. 서버 변경 없음, 배포·빌드 안 함.

### 2026-12-31 [프로필] — 수정사항 20261231: 관심사 세 칸의 비활성·말풍선 글자 · 상대 프로필 [원문]을 왼쪽으로

- **비활성 칸**(가입 STEP 4 · [관심사 편집]): 안 고른 칸은 **보라 칩과 말풍선을 함께 흐리게**(35%, `InterestLayout.offOpacity`), 고르면 그 칸만 진해진다. 드라이브에 비활성 그림·모습이 없어(시안은 셋 다 고른 모습) 정한 것 — 전의 회색 테두리 칩은 목록의 "안 고름"과 같아 비활성으로 안 읽혔다. 약관 [다음]의 비활성과 같은 느낌. 그림이 오면 바꾼다.
- **말풍선 글자**: 재 보니 몸통(꼬리 빼고) 가운데보다 2px 처져 있었다 → 3px 올림(`bubbleTextLift`). 지금은 가운데보다 1px 위, 한·일 같음(에뮬 화면에서도 잼).
- **상대 프로필 [원문]**: 오른쪽 [원문보기](248×72) → **왼쪽 65(자기소개 글과 같은 선)**, 받은 신청 상세와 같은 [원문] 그림(203×72, 한·일). 보이는 조건(나라가 다를 때만)은 그대로. 🚧 눌러도 하는 일이 없는 것도 그대로(번역 기능 대기). 옛 그림 `scene_friend/application_received/button_view_trans.png`와 `TalkArt.viewOriginal`은 쓰는 곳이 없어져 지움.
- 📌 **`/talk`·`/friend`에게**: 자기소개 글 모양을 `ProfilePreviewView.introStyle(s)`로 꺼내 두었다(크기 `introFontSize` 57.6 · 줄 간격 `introLineHeight` 1.309 · 색 `gray`). 색이 다르면 `.copyWith(color:)`.
- 확인: analyze 0 · 앱 시험 261(새 `profile_view_original_test` 2, `interest_step_test`에 비활성·활성) · 대조 도구 🔴🟠🆕 0 · 에뮬+로컬 서버: 가입(한 0·1개, 일 1·3개·해제) · 편집(한 0·1개, 일 3개) · 가든 상세보기(일본 사람 한·일, 한국 사람은 [원문] 없음). 서버 변경 없음. **안 본 것**: 실기기. AWS 배포·드라이브 빌드 안 함.

### 2026-12-31 [가든] — 넘기면 카드가 손가락을 따라 기울고, 다음 사람 사진은 미리 받는다 (수정사항 20261231)

- **넘기는 연출**: `Dismissible` → 새 조각 `swipe_deck.dart`(`SwipeDeck`). 카드가 손가락을 따라 움직이며 기운다(카드 폭만큼 끌면 16도, 위쪽을 잡으면 끄는 쪽·아래쪽을 잡으면 반대로). 뒤에는 다음 사람 카드가 조금 작게(94%) 있다가 끄는 만큼 커진다. 폭의 30%를 넘기거나 빠르게 튕기면 날아가고, 아니면 제자리로 돌아온다. 되돌리며 튕기면 안 넘어간다. 위아래로는 30%만 따라간다(필터 줄을 덮지 않게).
- 다 날아가기를 **기다리지 않고** 다음 카드를 바로 넘길 수 있다. 탭(다음 장)·상세보기·좋아요·댓글·신청은 그대로.
- **사진 미리 받기**: 다음 **세 사람의 첫 장**(한 장 100KB 안팎 → 300KB쯤)과 이 사람의 둘째 장을 먼저, 이 사람의 나머지는 그다음. 빠르게 넘기면 나머지는 아예 안 받아 데이터도 아낀다. 같은 사진을 두 번 받지 않는 것은 시험으로 확인(폰 저장을 끈 채).
- **다음 쪽**: 남은 사람 1명 → **4명 이하**일 때 받는다. 서버가 쪽을 보낼 때 10명을 "노출"로 세므로 더 이르게 하지 않았다.
- 🐛 고친 것 둘: ① 받는 도중 또 넘기면 같은 쪽을 두 번 받거나 방금 넘긴 사람이 되살아날 수 있던 것(`loadMore` — 한 번에 하나, 그때의 목록에 붙임, 겹친 사람 빼기) ② 새로 만든 묶음에서 화면이 다시 그려지기 전에 또 튕기면 같은 카드가 두 번 넘어가던 것(에뮬에서 발견, 시험으로 남김).
- ✅ 물었던 것(끝까지 넘기면 빈 배경만 남음)은 같은 날 고쳤다 — 위 항목.
- 확인: 분석 0 · 앱 시험 259(새 `garden_swipe_test` 10) · 에뮬+로컬 서버: (한) 끄는 중간 양쪽·되돌아옴·연달아 넘기기, (일) 연달아 넘기기 프레임에서 빈 사진 없음 · 0.3초 간격 10번 모두 넘어감 · 끝까지. 📌 앞 손짓과 거의 틈 없이 이어진 손짓은 버려진다(에뮬 디버그 빌드에서 봄). 실기기는 안 봄. 서버·DB 변경 없음, 배포·빌드 안 함.

### 2026-12-31 [그 외] — 팝업을 다시 화면 가운데로 (수정사항 20261231)

- 같은 날 낮의 "전부 아래에서 위로"를 사용자가 다시 뒤집었다("가운데로 바꿔줘"). 확인·안내·신고·친구/대화 신청·상점 팝업이 모두 새 **`showPopup`** 하나로 뜬다: 가운데에서 0.3배 → 1배로 펼쳐지고(220ms), 닫힐 때 거꾸로.
- 크기는 20% 줄인 그대로(카드 폭 942×0.8). 자판이 올라오면 남은 자리 가운데로 옮겨 **두 버튼이 다 보인다** — 그래서 `PopupCanvas.keepVisible`은 없앴다. 끌어내려 닫기는 없어졌다(바깥 누름·뒤로 가기는 그대로).
- **아래에 남긴 것**: `⋯` 메뉴(`showMenuSheet`)·댓글 창·사진 추가·거주 지역 — 고르는 목록이라서.
- 🐛 하다가 `⋯` 시트가 내용 폭만큼 좁아졌다(에뮬에서 발견). 시험이 `BottomSheet`를 재고 있었는데 그건 판이 좁아져도 화면 폭이다 → 흰 판(`Material`)을 재게 바꿈.
- 확인: 분석 0 · 앱 시험 249 통과 · 에뮬에서 대화 신청(자판 포함)·신고·차단·프라임 구매 완료·연출 프레임. 서버 변경 없음. 실기·빌드는 아직.

### 2026-12-31 [그 외] — 드라이브 확인(17:17): 새 `수정사항/20261231` (코드 변경 없음)

- 빌드 `20261231-1`(13:56)을 올린 뒤 14:51에 쓴 문서. 일곱 칸을 세션별로 나눠 09 §0 맨 위 표에 적었다. **물을 것 셋**: 팝업을 가운데로 되돌리는지 · 앨범 끌기(이미 있음) · 한마디 글자(이름/본문).
- 기획서·그래픽 소스·`수정사항/20261224`는 그대로.

### 2026-12-31 [그 외] — AWS 배포(V40) · 드라이브 빌드 `20261231-1.apk` (사용자 "배포하고 빌드해줘")

- 서버 먼저: `deploy.sh` → V40 적용, 오류 없이 뜸. 새 목록 넷(`?offset=` — `{items,total,newIds}`)도 200, `offset` 없이 부르는 옛 앱의 모양도 그대로다.
- 앱: 커밋 `7bae2bf`로 빌드(102.3MB) → 드라이브 `빌드`에 올림(지금 4개: 20261218-2 · 20261224-1 · 20261224-2 · **20261231-1**).
- 올린 파일 그대로 에뮬에 깔아 로그인 화면까지 열림을 봤다. **로그인 뒤 화면은 이 APK로 안 봤다** — 로그인하면 AWS에 새 계정이 생길 수 있어서(같은 코드의 로컬 빌드로는 봤다). 다음: 실기기 확인.

### 2026-12-31 [그 외] — 팝업 크기를 모두 20% 줄임 (사용자 "버튼·글자가 너무 커서 이상하다")

- `popup_parts.dart`의 **`popupScale = 0.8` 하나**로 정한다 — 글자·버튼·얼굴 그림·간격이 같은 비율이라 줄바꿈은 그대로. 더 줄이거나 키우려면 이 값만 바꾼다. 가운데 카드일 때의 시안 크기를 화면 폭 전체의 시트에 그대로 올린 것이 커 보인 까닭.
  - 자리가 정해진 팝업(신청·신고·`⋯` 메뉴·상점 넷)은 `PopupCanvas`가, 확인·안내 팝업은 `ConfirmDialog`가 곱한다. **부르는 쪽은 시안 픽셀 그대로** 쓴다.
  - [사진 추가] 창(`PhotoPickSheet`)도 같은 비율 — 두 줄의 너비만 시안 그대로.
- 안 바꾼 것(버튼 없는 목록·창이고 글자가 이미 작다): 거주 지역 목록 · 채팅·댓글 사진 고르기(`PhotoSourceSheet`) · 댓글 창.
- 확인: analyze 0 · 앱 시험 248(새 `popup_scale_test` 3) · 에뮬: 대화 신청(자판 올라온 때도)·신고·차단 확인·친구 메뉴·프라임 구매 완료·사진 추가, 일본어 신청·차단. **안 본 것: 실기기.** 상점 팝업의 혜택 설명이 가장 작은 글자다(약 11dp).

### 2026-12-31 [그 외] — 12-31 묶음 전체 검수: 자판·댓글 창·얼굴 그림·안내 문구 넷 고침 (배포·빌드는 사용자가 말할 때)

일곱 세션이 끝난 뒤(`f928a30`) 한 번에 확인했다. 드라이브는 기획서 261228(12-31 10:32) 뒤로 새것 없음, 그림 544개 같음.

- 🔴→✅ **메뉴를 열었다 돌아오면 자판이 저절로 다시 떴다**(글을 쓰다 `⋯` → [프로필 보기] → 돌아옴). `FocusScope.of(context).unfocus()`는 **글 칸을 기억해 둔다** — `showMenuSheet`가 직접 `FocusManager.instance.primaryFocus?.unfocus()`를 부르고, 부르는 쪽 셋(채팅창·한마디 상세·댓글 창)의 줄은 뺐다. 새로 메뉴를 붙이는 화면은 아무것도 안 해도 된다.
- 🔴→✅ **가든 댓글 창에서 자판이 뜨면 [X]가 상태바 밑으로 올라가 안 눌렸다** → `useSafeArea: true`.
- 🔴→✅ **사진 없는 상대의 얼굴 그림이 채팅 중에 남자→여자로 바뀌었다**(상대가 나를 차단해 대화 목록에서 빠질 때). 방으로 들어가는 길 셋(신청 수락 팝업·받은 신청·친구 상세)이 성별을 안 넘겨 목록에서 찾던 탓 → 함께 넘긴다.
- 🔴→✅ **안내 문구 셋을 기획서대로**(ko·ja): 거절 1일도 차단과 **같은 말** 「현재 이 사용자에게 대화 신청을 보낼 수 없어요.」(4-3-1 MSG NUM1 — 전에는 "거절된 상대예요"라고 알려 줬다) · 「오늘의 사진 교체 횟수를 모두 사용했습니다.」 · 「등록 가능한 포스트 사진 수를 초과했습니다…」(3장). 숫자를 안 말하므로 ARB 자리표시도 뺐다.
- 낡은 주석 다섯("최근 2시간" → 1시간, 잠긴 사진 "메인 1장" → 앞 2장).
- 확인: analyze 0 · 앱 시험 **245**(새 셋) · 서버 시험 39 · `tools/verify` 17개 모두 통과 · ARB ko/ja 열쇠 같음 · 가운데 뜨는 팝업·스낵바 없음.
- 에뮬+로컬 서버로 본 것: 글 쓰는 동안 온 대화 신청은 기다렸다가 댓글 창을 닫으면 뜸 · 채팅 상대의 친구 신청은 바로, 한 번만 · 거절 완료 · 상대 100명 문구 · 댓글 쓴 사람 차단 → 댓글·수가 바로 줄어듦 · 친구 N마크(고정한 친구는 N이 되었다가 보면 다시 핀) · 자기소개 없는 카드는 관심사 · 프라임 구매 완료 · 일본어 가든/대화방/친구.
- **안 본 것: 실기기 · 푸시(Firebase 보류).** `post_info_screen.dart`는 아무 데서도 안 여는 옛 화면이라 그대로 뒀다.
- 🚨 **배포 순서: 서버 먼저, 앱 나중** — 새 앱은 목록의 새 모양(`{items,total,newIds}`)과 V40이 있어야 한다. 옛 앱은 새 서버에서도 돈다(친구 N만 안 보임).

### 2026-12-31 [상점] — 상점 팝업 넷도 아래에서 올라오는 시트로 · 짧은 화면에서 왼쪽으로 쏠리던 것 고침

- **상품 구매 완료 · 프라임 구매 완료 · 부스트 사용 확인 · 구독 해지**가 공용 `showPopupSheet` + `PopupCanvas`로 뜬다(사용자 12-31 "전부 아래에서 위로"). 안의 자리·크기는 시안 좌표 그대로이고, 바깥 누름·끌어내림·뒤로는 `null`(사지도 해지하지도 않는다). 상점 안에 가운데로 뜨는 창은 더 없다. 상점 밖에서 이 팝업을 여는 곳도 없다 — 밖의 문은 전부 [프라임]·상품 **화면**을 연다.
- 📌 09 줄에는 "틀 그림은 그대로"라고 있었지만, 틀 그림 셋(`frame_buypopup` · `frame_primebuypopup` · `frame_subcandelpopup`)은 **무늬 없는 흰 둥근 판**이라 흰 시트가 대신한다 → 앱이 안 쓰지만 전달본과 맞대 보려고 파일은 남겼다.
- 🔴→✅ **일본어 프라임 이름** 「プライムメンバーシップ 1か月」이 회색 칸을 넘어 잘렸다 → 칸 안에서 줄어든다(`_nameRow`).
- 🔴→✅ **짧은 화면(16:9)에서 상점 화면 셋(프라임 · 상품 구매 · 관리)이 왼쪽으로 쏠렸다** — 줄어든 판이 가운데로 안 갔다(`ShopCanvas`·`_PrimeCanvas`). 보통 폰은 그대로.
- 확인: analyze 0 · 앱 시험 242(새 `shop_popup_sheet_test` 24 — 한·일 × 긴 폰·짧은 폰, 버튼·바깥·뒤로·끌어내림) · `verify_post_lock` 19 · `verify_post_album` 32 · `verify_chat_request_free` 20 · 에뮬+로컬 서버(시험용 구매): 팝업 넷 한·일, 1080×1920에서도 넷(프라임·해지는 일본어, 앨범·부스트는 한국어). **안 본 것: 실기기 · 자동 번역 구매 완료(앱 시험만).** 서버·DB는 안 바꿨고, 시험 구매 기록은 지웠다.
- 공용 파일은 `popup_parts.dart`의 **주석 한 줄**만("상점 팝업만 따로" → 전부).

### 2026-12-31 [달빛 한마디] — 답글 `⋯`를 아래 시트로 · 상세에서 신고·차단 확인

- **답글 `⋯`**(`daily_detail_screen.dart`): `PopupMenuButton` → `showMenuSheet`. 줄 순서·글·아이콘은 가든 `comments_sheet.dart`의 `_onMenu`와 한 벌이고, 열기 전에 자판을 내린다. 🚧 [대화 신청]은 그림이 없어 `Icons.mail_outline_rounded`로 자리만.
- **고친 것 하나**: 답글을 쓰려고 고른 사람을 차단하고 돌아오면, 답글 대상은 풀렸는데 자판이 다시 올라왔다 → 신고·차단을 마치고 돌아올 때 자판을 내린다(`_openProfile`). 📌 **`/garden`에게(미반영)**: 댓글 창 `_onMenu`도 같은 방식(`FocusScope.of(context).unfocus()`)이라 같을 수 있다 — 거기서는 확인하지 않았다.
- 채팅창(글쓴이를 신고·차단하면 상세가 닫힘)과 가든(차단한 사람의 댓글이 바로 사라짐 · 답글 대상 해제)이 넣은 두 가지는 함께 잘 돈다.
- 확인: analyze 0 · 앱 시험 218(새 `daily_moderation_test` 4) · 로컬 8080에서 한마디 31 · 댓글 숨김 34 · 댓글 한 번 17 · 신고차단 22 · 에뮬+로컬 서버: (일) 자판이 뜬 채 `⋯` → 시트 → 댓글 쓴 사람 차단 → 줄·답글 대상·숫자(8 → 7)가 바로 바뀜, (한) 댓글 쓴 사람 신고(7 → 6) · 글쓴이 차단 → 상세가 닫히고 목록에서 빠짐 · 메뉴 [대화 신청] 팝업(보내지는 않음). **안 본 것**: 글쓴이 신고(차단과 같은 길) · 실기기. 서버 코드·마이그레이션 없음. AWS 배포·드라이브 빌드 안 함.

### 2026-12-31 [프로필] — 기획서 261228 STEP4·8-5: 고른 관심사 세 칸 · 스크롤은 가로줄 밑부터 · 묶음 아이콘 새 판

- **화면**(`interest_step_screen.dart`, 가입 STEP 4와 프로필 [관심사 편집]이 같은 조각): 질문 · **고른 관심사 세 칸**(「관심1~3」 말풍선 + 칩, 고른 순서) · 가로줄까지 **고정**, 스크롤은 **가로줄 아랫변부터**(사용자 12-31). 고른 칸을 누르면 해제되고 뒤가 당겨진다. 두 화면이 다른 것은 위쪽 네 자리뿐 — `InterestLayout.step`/`edit`.
- `STEP 4` 배지는 새 시안대로 뺐다(`OnboardingFrame.showBadge`, 기본 true — 다른 단계 그대로). 묶음 줄·칩 간격도 새 시안 값.
- **그림**: 묶음 아이콘 여덟 새 판(파일 교체 + 규격 `groupIconSizes`) · 말풍선 `icon_interest_step`(167×68). 편집 폴더의 같은 그림은 안 들이고 대조 도구 `SHARED`에 한 줄씩(말풍선 1 · `icon_porfile_agreefillbar` 2) → 대조 🔴🟠🆕 0. `icon_porfile_step4.png`는 전달본에 그대로 있어 지우지 않았다(지금 안 씀).
- 관심사 표(xlsx)는 다시 생성해도 바뀐 것 없음(8묶음 39종) → 서버·DB 변경 없음.
- **판단한 것**: 아직 안 고른 칸은 말풍선 + **빈 회색 틀**(시안은 셋 다 고른 그림뿐) · 일본어 말풍선 「興味1~3」 · 시안의 진행 표시가 둘째 칸인 것은 그림 실수로 보고 넷째 그대로 · 편집 화면의 `<`는 둔다 · 기획서 글은 "최소 1개"지만 MSG9("이대로 진행할까요?")가 그대로 있고 0개도 된다는 답(11-28)이 있어 **0개 가능 유지**.
- 📌 **`/garden`에게**: 고칠 것 없음. 가든 카드의 칩은 따로 온 그림(`Interest_movie` 204×89, `GardenArt.interestArt`)이라 이번 아이콘·틀을 쓰지 않는다. 프로필 메인·[미리보기]의 칩은 틀 그림이 그대로라 안 바뀐다.
- 확인: analyze 0 · 앱 시험 214(새 `interest_step_test` 4 — 세 칸·해제·넷째 안내, 한·일 × 높이 2640·2400·1920에서 스크롤 시작 자리와 넘침) · 시안과 글자·아이콘 자리 겹쳐 재기 1~4px · `verify_profile` 28/28 · 에뮬+로컬 서버: 가입(한·일, 새 계정으로 STEP 1 → 5, 일본어는 1080×1920도)·편집(한·일, 저장 → 프로필 줄, 0개 확인 팝업)을 끝까지 스크롤. **안 본 것**: 실기기. AWS 배포·드라이브 빌드 안 함.
- 📌 1080×1920 같은 짧은 화면은 고정 부분이 커져 목록이 칩 두 줄쯤 보인다(넘치지는 않는다).

### 2026-12-31 [가든] — 기획서 261228 4-1: 무료 2장 · 메인 자기소개 · 신청 팝업 둘은 채팅 뒤에 · 차단한 사람의 댓글 숨김

- **무료 열람 1장 → 2장**: `app.garden.free-view-photos`. 가든과 [포스트 정보]가 `GardenService.viewablePhotos` 하나로 자른다. 앱은 서버가 준 장수로만 그려서 안내창이 저절로 3번째부터 뜬다.
- **카드 글**: 새 조각 `card_intro.dart` — 메인에 자기소개 40자 + `...`(앱 글꼴의 `…`는 가운데에 떠서 점 셋) + 「상세보기 ›」 → [프로필 보기]. 나머지 사진은 관심사, 자기소개를 안 썼으면 메인도 관심사. **판단한 것**: 「상세보기」는 짧은 글에도 붙는다 · 글 쪽을 누르면 사진처럼 다음 장 · 줄바꿈은 한 칸으로.
- **신청 팝업**: `app/chat_request_popup.dart` → **`request_popups.dart`**(`RequestPopupHost`). [친구 수락]도 앱 전체에(소켓 `FRIEND_REQ_INCOMING`, 창은 `/chat`의 `runIncomingFriendRequestFlow` 그대로 + 한마디까지 읽은 `info`). 채팅창은 열고 닫힐 때 `openPopups`에 상대를 적는다 → 채팅 중이면 기다리고, **지금 채팅 중인 상대의 친구 신청은 채팅창 몫**이라 여기서 버린다(두 번 안 뜸). **판단한 것**: "글 쓰는 중" = 입력칸에 커서가 있음 · 종류마다 마지막 하나, 둘 다면 대화 → 친구 · 앱 전체 팝업에서 수락해도 보던 화면에 그대로.
- **댓글 `⋯`**: `PopupMenuButton` → `showMenuSheet`. 🚧 [대화 신청]은 그림이 없어 `Icons.mail_outline_rounded`로 자리만.
- **차단·신고한 사이의 댓글 숨김**(사용자 "숨겨줘"): `CommentMapper.xml`의 `visibleToViewer` 한 곳 — 목록·수·답글 대상이 모두 보는 사람을 받는다. 숨긴 댓글 아래 답글도 숨고, 숨은 댓글에 답글은 404 `COMMENT_PARENT_NOT_FOUND`. 차단하면 댓글 창과 한마디 상세에서 **바로** 사라지고 뒤 카드의 숫자도 준다(`commentsProvider` 무효화 → `commentsCounted`). "답글은 하나" 때문에 엉뚱한 이유가 뜨는 경우는 없다 — 답글이 숨으려면 글 주인이 숨어야 하는데 그러면 글부터 안 보인다. 📌 한마디 [인기] 순서와 Engage 점수는 전처럼 모든 댓글로 센다(사람마다 순서가 달라지지 않게).
- **남의 파일에서 고친 것**: `/chat` `chat_screen.dart`(열고 닫힘 적기) · `friend_request_flow.dart`(`info` 인자) · 공용 `moderation_provider.dart`(댓글 무효화) · `/word` `daily_detail_screen.dart`(댓글 쓴 사람을 차단하면 답을 다시 읽음). 📌 **`/word`에게**: 답글 `⋯`는 안 건드렸다. 📌 **`/talk`에게**: `received_request_screen.dart` 주석의 "메인 1장"·"2번째부터"가 낡았다(동작은 맞다).
- 확인: 서버 시험 전체 · analyze 0 · 앱 시험 210(새 `garden_card_intro_test`·`comment_menu_test`, `request_popups_test`에 여섯) · 로컬 8080에서 댓글 숨김 **34**(새)·사진 잠금 19(무료 열람 더함)·댓글 한 번 17·내 포스트 댓글 5·사진 댓글 12·한마디 31·친구 49·신고차단 22·대화방 34·무료 신청 20·온라인 16·새 가든 13·차단 2쪽 4·앨범 32 · 에뮬+로컬 서버: (한) 자기소개 · 2장과 3번째 안내 · 댓글 시트 · 차단하면 3 → 1, (일) 카드 · 채팅 중 온 신청 둘이 나온 뒤 차례로 · 수락 완료 · 한마디 상세에서 차단. **눈으로 안 본 것**(자동 시험만): 글 쓰는 중 기다림 · 지금 채팅 중인 상대의 신청이 한 번만 뜨는 것 · 자기소개 없는 카드 · 실기기. AWS 배포·드라이브 빌드 안 함.

### 2026-12-31 [대화방] — 기획서 261228 6장: 두 목록 큰 사진 카드 · 안 읽음 > 온라인 > 최근 접속 · 20개씩 · 안 읽은 글만

- **서버**(마이그레이션 없음): 순서는 `chat/service/ChatListRules` 한 곳. 두 목록 `?offset=&limit=` → `{items,total,newIds}`(친구와 같은 모양), `offset`이 없으면 **옛 APK용** 전체 배열. `unreadText` = 상대가 보낸 안 읽은 마지막 글(사진·음성만 왔으면 비어 N만 켜진다). 접속은 `OnlineStatus`만.
- **카드**: `TalkCell` 새로(485×663) — 왼쪽 위 `ON`/시간, 오른쪽 위 N, 안 읽은 글 11자+`…`, 파란 이름표(친구의 `frame_chat_name` 한 벌). `>`·국기·신청 글 없음. 받은 신청 상세는 그대로. 밝은 사진 위 시간이 안 보여 그림자를 진하게 했다.
- **공용 새 조각** `lib/core/util/paged_list.dart`(`PagedList`·`PagedListController`): 친구의 이어 읽기를 옮겨 둘이 같이 쓴다. 옮기며 두 가지를 고쳤다 — 100개 넘게 읽은 목록이 새로 읽을 때 짧아지던 것, 새로 읽기와 이어 읽기가 겹치면 옛 순서가 덮던 것. 친구 쪽은 모델·프로바이더 두 파일만 바뀜.
- 방에서 나오면 순서를 다시 받는다(읽은 방은 내려간다). 주메뉴 [대화방] N은 이제 `newIds`로 본다 → **이미 열어 본 신청으로는 안 켜진다**.
- **판단한 것**: 프라임 신청은 하루 동안 새 순서보다도 앞(기획서 9장 혜택) · 이름이 8자를 넘으면 `…` · 받은 신청 카드의 시간은 접속이 아니라 **신청한 때**.
- 정리: 쓰는 곳 없는 그림 8개 삭제(국기 2 · 옛 받은 신청 팝업 4 · 친구 폴더의 옛 수락·거절 2), 대조 도구 `SHARED`에 9줄. `scene_talk/application_received/button_back`(온보딩)·`talk_list/icon_unconfirm`(빨간 점)·`scene_friend/…/button_view_trans`(프로필 미리보기)는 쓰이므로 남김.
- 확인: 서버 시험 전체 · analyze 0 · 앱 시험 198 · 로컬 8080에서 대화방 **34**(새 규칙으로 다시 씀)·사진 메시지 13·온라인 16·무료 신청 20·친구 49·신고차단 22 · 에뮬+로컬 서버: (한) 카드 · 탭 숫자 · 끝까지 이어 읽기 · 맨 아래를 보는 중 새 글이 와도 자리 그대로·숫자만 오름 · 방·신청을 열고 나오면 N 꺼지고 내려감, (일) 두 목록 · 사진 없는 사람 · 빈 받은 신청 · 친구 목록. **안 본 것**: 빈 [대화 목록]은 자동 시험만 · 실기기. AWS 배포·드라이브 빌드 안 함.

### 2026-12-31 [친구] — 기획서 261228 7장: 두 목록·두 상세 새 판 · N마크 새 규칙(V40) · 20개씩 · 완료 팝업

- **서버**: V40 `friendships.requester_seen_at`·`addressee_seen_at`. N마크 = 새 친구 + **오늘 포스트**(공유했고 사진 있음)가 내가 본 뒤 바뀐 친구. 수락 7일 규칙(`app.friend.new-days`)은 없앰. 순서는 `FriendListRules` 한 곳(고정 > N > 온라인 > 최근 접속 · 신청은 N > 온라인 > 최근 접속). 목록은 `?offset=&limit=` 한 쪽씩 `{items,total,newIds}` — `offset`이 없으면 **옛 APK용** 전체 배열을 그대로 준다(옛 APK에서는 친구 N만 안 보임). `POST /friends/{id}:seen`. 상대가 100명이면 신청·수락 모두 `FRIEND_TARGET_LIMIT_EXCEEDED`.
- **두 목록**: 새 조각 `friend_circle.dart` — 흰 원 392 · 사진 386, 이름표 424×86, 표시 자리 하나(N이 있으면 핀 대신 N), `ON`/시간(친구는 7일 넘으면 안 씀, 신청은 신청 시간). 빈 목록 글은 목록 자리 가운데. 제목 아래 「새로운 친구도, 소중한 친구도 이곳에서!」(시안 12-30, 일본어는 우리가 씀).
- **두 상세**: 새 조각 `friend_post_view.dart` — 대화방 [받은 신청] 상세와 같은 자리(`RequestDetailArt`). 친구 관리는 `showMenuSheet`, 떠 있는 동안 버튼이 보라. 고정한 친구는 사진 오른쪽 아래 핀.
- **팝업**: 거절·해제 완료, 해제 물음(`friend_request_dialog.dart`). 거절 완료는 `runIncomingFriendRequestFlow`에도 → 채팅창에서도 뜬다. 수락하면 [친구 목록]으로. 기획서 글의 띄어쓰기만 고침("해제되었습니다."·"삭제됩니다.").
- 📌 **`/talk`에게**: 친구는 이제 `TalkCell`·`CellGrid`·`CellEmpty`를 안 쓴다 — 마음대로 바꿔도 된다. 아직 함께 쓰는 것은 `ArtTabs`·`ArtTopBar`·`RequestDetailArt`·`PopupLockGuide`. `request_popup.dart`의 옛 팝업 조각(`PopupPhotoArea`·`PopupPanel`·`PopupDecideRow` …)과 `scene_friend/application_received/{button_accept,button_refusal,button_view_trans}`는 친구가 떠나 쓰는 곳이 `TalkArt`뿐이다. 대화방 새 시안의 이름표(`frame_chat_name`)는 `scene_friend/friend_list/`에 이미 있다(같은 그림) — 들이지 말고 SHARED에. 대화방 시안에도 부제 「새로운 인연과 이야기를 나눠보세요.」가 있다.
- 주메뉴 [친구] N은 그대로 **안 본 친구 신청**에만 켜진다(12-24 결정) — 친구의 새 포스트로는 안 켜진다.
- 확인: 서버 시험 35 · analyze 0 · 앱 시험 전체(새 `friends_screen_test`) · 8081에서 친구 **49**(새 규칙으로 다시 씀)·온라인 16·대화방 23·신고차단·새 가든 통과 · 에뮬 한·일: 두 목록 · 두 상세 · 메뉴 · 해제 물음과 완료 · 수락 · 거절 · 빈 목록. **눈으로 안 본 것**: 상대 100명 문구 · 채팅창에서 거절(자동 시험만) · 실기기. AWS 배포(V40)·드라이브 빌드 안 함.

### 2026-12-31 [채팅창] — `⋯`를 아래 시트로 · [프로필 보기]에서 신고·차단 · 친구 신청·수락 완료 팝업

- **채팅창 `⋯`**: `PopupMenuButton` → `showMenuSheet`(프로필 보기 · 신고 · 차단 · 친구 신청 · 나가기). 🚧 친구 신청·나가기는 그림이 없어 `Icons.person_add_alt_1_outlined`·`Icons.logout`으로 자리만. 친구가 되면 [친구 신청] 줄이 빠지는 것은 그대로.
- **[프로필 보기] `⋯`**: 기획서 5장 그림에서 잰 자리(가운데 970,187 — `<`와 같은 높이), 그림은 채팅창 `⋯`과 같은 한 벌. 내 프로필·내 [미리 보기]에는 없다. 🚨 **`showProfileView`가 이제 `bool`을 준다** — 신고·차단을 마치고 닫혔으면 `true`. 그 사람의 화면에서 열었다면 **부른 화면도 닫는다**: 채팅창 → 목록 · 대화방/친구 [받은 신청] 상세 → 목록 · 친구 상세 → 목록 · 한마디 상세와 가든 댓글 창은 **글쓴이**일 때만(댓글 쓴 사람이면 그대로 남는다). 새 화면에서 열 때도 이 값을 볼 것.
- 신고·차단하면 **가든 카드와 한마디 목록에서도 바로 빠진다**(`ModerationActions` → `FeedController.removeUser` · `dailyListProvider`). 전에는 다시 읽을 때까지 남았다.
- **친구 신청·수락 한 바퀴를 한 파일로**: `lib/features/friend/presentation/widgets/friend_request_flow.dart`
  - `runFriendRequestFlow(context, userId:, info:)` → 보냈으면 `true`
  - `runIncomingFriendRequestFlow(context, userId:, friendshipId:)` → 수락 `true` · 거절 `false` · 답 안 함/실패 `null`
  - 막힌 이유와 완료 팝업을 **스스로 띄운다** — 또 띄우지 말 것. 팝업만 필요하면 `friend_request_dialog.dart`의 `showFriendRequestSent`·`showFriendAccepted`. 글은 ARB `friendRequestDone`·`friendAcceptDone`(일본어는 우리가 씀). 옛 글 셋(`chatFriendRequestSent`·`chatFriendAccepted`·`friendsRequestSent`)은 지웠다.
  - 📌 [친구 거절 완료] 팝업은 `/friend` 몫이라 넣지 않았다 — 넣을 때 `runIncomingFriendRequestFlow`의 거절 자리에도 한 줄이면 채팅창까지 같이 뜬다.
- 신청을 보내면 열려 있는 [프로필 보기] 버튼이 바로 `신청 대기`로 바뀐다(전에는 다시 열어야 했다). 이미 신고·차단한 사람의 프로필을 열면 "불러오지 못했어요" 대신 이유를 말하고, 그 화면의 상태바 글자도 어둡게.
- 지금 채팅 중인 상대의 친구 신청 팝업은 바로 뜨는 그대로.
- 확인: analyze 0 · 앱 시험 175(새 `profile_view_more_test` 10) · 로컬 8080에서 신고차단 22 · 친구 26 · 대화방 23 · 가든 13 · 한마디 31 · 가든 차단 4 모두 통과 · 에뮬+로컬 서버로 실제 신고·차단·신청·수락(한: 채팅창 · 대화방 받은 신청 · 친구 상세 · 친구 신청 상세 / 일: 채팅창 · 가든 댓글). **안 본 것**: 한마디 상세와 이미 차단한 사람의 이유 화면(자동 시험만) · 실기기. 서버 코드는 안 바꿨다. AWS 배포·드라이브 빌드 안 함.
- ❓ **차단한 사람의 댓글은 그대로 보인다**(가든 댓글 · 한마디 댓글, 전부터 — 서버 `CommentService.list`가 거르지 않는다). 기획서는 "프로필 및 포스트 노출 차단"까지만 적혀 있어 손대지 않았다.

### 2026-12-31 [그 외] — 기획서 다시 올라옴 확인(11:02) (코드 변경 없음)

- 빠졌던 기획서가 **새로 저장된 네 판**(261128·261207·261215·261228)으로 돌아왔다 → 아래 10:44의 🚨는 풀림. 네 판 모두 본문 전체를 저장소 글과 비교했다.
- **최신 261228**(12-31 10:32)이 아침 판(09:32)과 다른 곳 둘: ① 6-2 [받은 신청] 빈 목록 문구 두 줄 ② 그림 46장 중 한 장(8-5 [관심사 편집], 드라이브 시안과 같음).
- 261215는 가든 4-1(자기소개·무료 2장)이 들어간 판으로 바뀌었지만 261228과 같은 내용이다. 261128·261207은 글이 그대로.
- `tools/spec/text/261215.txt`·`261228.txt`를 새 판으로 바꿨다. 그래픽·수정사항·빌드는 10:44 뒤로 그대로.

### 2026-12-31 [그 외] — 드라이브 다시 확인(10:44) (코드 변경 없음)

- 🚨 **`기획서` 폴더에서 261101·261207·261215·261228이 빠졌다**(10:03에는 있었다)(PC 드라이브·웹 드라이브 둘 다, 폴더 전체를 이름으로 찾아도 없음). 이 세션은 드라이브에서 읽기만 했다. 261207·261215·261228 본문은 저장소 `tools/spec/text/`에 있지만 **기획서 안의 그림은 없다**. 사용자에게 물어 둠.
- 새것은 **[관심사 편집] 시안 두 장**뿐(12-31 10:15) → `/profile` 줄에 좌표. 같은 폴더의 나머지 15개는 가입 관심사 폴더나 저장소와 바이트까지 같다. 관심사 표(xlsx)도 가입 쪽과 같은 파일.
- `수정사항` 문서 둘은 그대로(12-24 · 12-30), `빌드` 폴더도 그대로.

### 2026-12-31 [그 외] — 공용 셋: [ON] 1시간 한 곳으로 · 신고·차단 완료 팝업 · 아래에서 올라오는 메뉴

- **[ON]**: 가든은 2시간, 대화방·친구·한마디·[포스트 정보]는 접속 60초만 봐서 같은 사람이 화면마다 달랐다 → 서버 `presence/OnlineStatus` 하나로(**지금 접속 중 또는 최근 1시간 안 활동**, `app.presence.online-recent-hours`). 목록은 `among(ids)`가 DB에 한 번만 묻는다. 가든의 Online Point도 같이 1시간. 푸시를 보낼지는 그대로 접속 60초(`PresenceService`). 마이그레이션 없음.
- **완료 팝업**: `ReportDialog.show`·`BlockDialog.show`가 성공하면 스스로 띄우고, [확인] 뒤에 `true`를 준다 → 부른 화면은 닫기만. 글은 기획서 그대로(ARB `reportDone`·`blockDone`, 일본어는 우리가 씀). 채팅창이 따로 띄우던 옛 안내와 글은 없앴다.
- **메뉴 시트**: `lib/shared/widgets/menu_sheet.dart`의 `showMenuSheet`. 아이콘 다섯(고정·프로필·신고·차단·친구 해제)은 새 친구 관리 그림에서 잘라 냈다(`tools/spec/cut_menu_icons.py`). 🚧 **친구 신청·대화 신청·나가기는 그림이 없어** 코드 아이콘으로 자리만 잡았다. 화면에 붙이는 것은 각 세션(09 §0).
- ✅ 서버 시험 31 · 앱 시험 165 · analyze 0 · 8081에서 `verify_online`(새로) 16/16 · `verify_garden_on_new` 13/13 · 친구 26 · 대화방 23 · 한마디 31 · 신고차단 22 · 가든 차단 4 모두 통과 · 에뮬: 메뉴·팝업 한·일, **채팅창에서 진짜로 신고·차단 → 완료 팝업 → 목록에서 방 사라짐**.
- 📌 친구 화면·[프로필 보기]에서의 신고·차단은 같은 `show`를 쓰지만 눈으로는 안 봤다(메뉴를 붙이는 세션이 함께 확인).

### 2026-12-31 [그 외] — 물음 일곱에 답 받음 (표는 10 맨 위, 할 일은 09 §0)

- 저절로 뜨는 신청 팝업의 규칙: **채팅 중이면 기다렸다가 채팅창에서 나오면 띄운다**(대화 신청 · 친구 신청 같음). 예외는 하나 — **지금 채팅 중인 상대의 친구 신청은 바로**.
- 🆕 친구 신청 팝업이 **앱 전체**로 넓어진다 — 지금은 채팅창에서 그 상대가 보낸 것만 뜬다.
- 기다리는 동안 여러 개가 왔을 때는 답에 없다 → 지금 규칙대로 **마지막 하나만**(대화 신청 하나 · 친구 신청 하나, 차례로). 나머지는 [받은 신청]과 N마크.
- 대화방 카드 `>`는 시안 실수 — 대조 도구의 "안 들이는 그림"에도 적었다.

### 2026-12-31 [그 외] — 사용자가 더 정한 것 셋 (새 기획서 261228에 덧붙임, 코드 변경 없음)

1. **팝업은 전부 화면 아래에서 위로 올라온다** — 가운데에 뜨는 것은 없다. 프로필·친구의 신고·차단 메뉴도 같다(**시안의 친구 관리 메뉴는 가운데지만 이 말이 이긴다**).
   아직 아닌 곳: 친구 관리(`friend_post_screen`) · 채팅창 `⋯` · 댓글 `⋯` · 한마디 답글 `⋯` · 상점 팝업 넷. (`post_info_screen`의 메뉴도 옛 방식이지만 지금 이 화면을 여는 곳이 없다)
   사진 크게 보기와 가든 필터 펼침 목록은 팝업이 아니라 그대로.
2. **친구 목록·받은 신청의 동그란 사진 뒤에 흰 원** — 사진보다 6픽셀 크게, 흰 테두리가 살짝 보이게. 시안 그림을 재 보니 흰 원 392 안에 둘레 3~4픽셀이라 **지름 6(둘레 3씩)** 으로 읽었다.
3. **관심사 선택의 스크롤 영역은 고른 관심사 칸 아래 가로줄 바로 밑까지** — 그 위는 움직이지 않는다.

### 2026-12-31 [그 외] — 새 기획서 261228 · `수정사항` 12-25 · 그래픽 확인과 세션 나누기 (코드 변경 없음)

**온 것**: `달빛톡 기획서_261228.docx`(12-31 09:32, 440,684,110바이트) · `수정사항/20261224`에 **2026년 12월 25일** 칸과 고친 답 둘 · 그래픽 12-28~31. 261215와 본문 전체를 비교했다: **2장 STEP4 · 4-1 · 5장 신고/차단/친구 신청 · 6장 · 7장**만 바뀌었고 3·8·9·10장은 같다. 그림은 46장 중 10장이 새것.
글은 `tools/spec/text/261228.txt` · `fix_20261224_1231.txt`(`<기획사항>` 칸은 뺌). 세션별 할 일은 09 §0 각 줄의 🆕.

- 🔁 **뒤집힌 답**: [대화 요청 수락] 팝업을 채팅·글 쓰는 중에도 띄울지 — "띄운다" → **"띄우지 않는다"**(친구 쪽도 같게).
- ✅ **풀린 것**: 받은 신청의 신고·차단 = 바로는 없고 **[프로필 보기]에서** · 상대가 100명일 때 문구 옴.
- 📋 **완료 팝업 여섯**(공용 [확인] 한 버튼 팝업, 문단 둘 — `ConfirmDialog.alert`). 일본어는 우리가 짓는다:

| 언제 | 첫 문단 | 둘째 문단 |
|---|---|---|
| 신고 | 신고가 접수 되었습니다. | 신고 내용은 확인 후 필요한 조치를 진행하겠습니다. |
| 차단 | 사용자가 차단 되었습니다. | 차단된 사용자와는 메세지 이용이 제한됩니다. |
| 친구 신청 | 친구 신청이 완료되었습니다. | 상대방이 수락하면 친구로 등록됩니다. |
| 친구 수락 | 친구 신청을 수락하였습니다. | 친구 목록에 등록되었습니다. |
| 친구 거절 | 친구 요청을 거절하였습니다. | 거절한 친구 요청은 목록에서 삭제됩니다. |
| 친구 해제 | 친구가 해제 되었습니다 | 해제 후에도 다시 친구 요청을 보낼 수 있습니다. |

  [친구 해제] 묻는 팝업: 제목 「친구 해제」 · 「친구를 해제하시겠습니까?」 · 「해제하면 친구 목록에서 삭제 됩니다.」 · [네]/[아니요].
- 🚦 **순서**: 그 외(온라인 판정 · 신고/차단 완료 팝업) → `/chat`([프로필 보기] `⋯`) → `/friend` → `/talk`(`TalkCell`을 친구가 먼저 떠나야 함). `/garden`(④는 바로 가능)·`/profile`은 아무 때나.
- 📌 가든 무료 열람이 2장이 되면 **무료 회원의 포스트는 잠기는 사진이 없다**(남에게 보이는 장수가 원래 2장 — `PostPhotoVisibility`). 「새 사진 등록하기」는 유료 회원의 포스트(3장 이상)에서만 나온다 — **의도한 것**(답 12-31).
- 📌 그래픽 대조 도구에 짝 없는 새 폴더 다섯 — 친구방 셋은 `/friend`가 들일 때 정하고, 팝업창 둘(친구 해제·친구 요청 거절)은 시안뿐이다.

### 2026-12-24 [그 외] — [대화 목록]이 바로 맞게 (사용자 "고치고 빌드해줘", `/talk` 몫을 대신)

- 내가 보내면(`CHAT_SENT_ACK`) 목록을 다시 읽는다 — 마지막 글 · 시간 · 순서.
- 보고 있는 방은 목록에서도 바로 읽음(`ChatRoomsController.enterRoom/leaveRoom`) — 서버가 읽음을 적기 전에 목록이 먼저 와도 N이 안 켜진다.
- 🚨 함께 찾음: **한 번 들어간 방은 나온 뒤에 온 메시지까지 읽음으로 보내** N이 안 켜졌다(`chatMessagesProvider`가 계속 살아 있어서). → `autoDispose`. 들어올 때마다 새로 읽고 구독하며, 보내는 중에 나가도 끝까지 보낸다(`_keepUntil`).
- 확인: `test/chat_rooms_refresh_test.dart` 4개(앞의 셋은 고치기 전에 실패) · 앱 시험 162 · 에뮬+로컬 서버에서 상대가 보낸 글로 네 경우.
- 📦 빌드 `20261224-2.apk`를 드라이브에 올림(커밋 fc18d1e — 수정사항 12-24 전부 + 이 고침, 폴더에 3개).

### 2026-12-24 [그 외] — 수정사항 12-24 뒤 전체 확인

- **빠진 항목 없음**: 문서(기획사항 제외)를 다시 받아 저장본과 비교 — 그대로. 항목마다 코드에 있는 것을 확인. 그래픽 530장 같음 · 새 것 0. AWS는 마지막 서버 커밋(21:16) 뒤 배포(21:17), V39.
- 시험: 앱 158 · 서버 27 · 실제 서버 검증(최신 코드 8081) 11종 + 친구·댓글 3종 모두 통과. 처음 셋이 실패한 것은 로컬 8080이 18:33에 뜬 옛 코드라서.
- 에뮬에서 봄: 생년월일 빈칸·누르면 지움 · 거주 국가 「선택해 주세요」 · 둘째 빈 칸 문구 · 사진만 댓글 · 채팅 사진만 보내기 · 새 비율 · [친구] N(들어가면 꺼짐) · 앨범 관리 [확인] · 사진 없는 얼굴. 안 본 것: 자기소개 안내 한 줄 · 사진만 한마디/답글(자동 시험만) · 실기기.
- 🐞 **찾은 것(이번 수정 전부터, 미반영)**: 채팅방에서 **내가 보내거나 읽고 나와도 [대화 목록]이 그대로** — 마지막 글 · 시간 · 순서 · N마크. 서버 값은 맞다. `ChatRoomsController`가 `CHAT_SENT_ACK`와 읽음(방 구독) 뒤에 다시 읽지 않는다.

### 2026-12-24 [서버 연동] — `수정사항/20261224` 최적화의 서버 몫: 사진을 넘길 때마다 새로 연결하던 것

사용자 *"세션작업목록 확인하고 작업해줘"* — 09 서버 연동 줄의 ②(작은 판 사진)·③(서버 위치).
- 🔎 **재 보니 용량보다 연결이었다**: 같은 80KB 사진이 새 연결이면 1.1초, 쓰던 연결이면 0.4초. 그런데 앱의 dio는 **3초만 쉬어도 연결을 버려** 사진을 넘길 때마다 새로 연결했다.
- ✅ **앱**: 쉬는 연결을 30초 붙든다(`DioClient.idleTimeout`). 공용 파일 `core/network/dio_client.dart` — 모든 세션 빌드에 걸린다. **다음 빌드부터.**
- ✅ **서버**: 쉬던 연결의 전송 속도를 처음부터 다시 올리지 않게(`deploy/docker-compose.yml` caddy `sysctls`). 292KB 사진, 4초 쉰 연결: 1.30 → 0.53초. AWS에 배포함.
- 📊 **둘을 합쳐**(AWS, 임시 유저 사진 9장을 4초 간격, 이 PC에서 앱과 같은 Dart 연결): 둘째 장부터 **1.0~1.5초 → 0.2~0.4초**. 첫 장은 1.3초 그대로(첫 연결은 못 줄인다 — 서울로 옮겨야 준다).
- ⏸ **② 작은 판 사진은 지금은 안 만든다**: 새로 올리는 사진은 이미 0.3MB 안팎(JPEG)이고, 쓰던 연결이면 0.3MB도 0.4초다. 옛 PNG(가장 큰 것 3MB)만 0.7초 — 그 사람이 사진을 바꾸면 없어진다. 새 빌드를 폰으로 보고도 느리면 그때.
- ✅ **③ 서버 위치** — 05 §7에 적음.
- ✅ 덤: 사진을 받던 폰이 연결을 끊으면 서버 로그에 "처리되지 않은 예외" 오류가 남던 것(12-24 17:17, 두 건)을 없앰(`GlobalExceptionHandler`) — 진짜 오류가 묻히지 않게.
- 시도했다 되돌린 것: BBR 혼잡 제어(차이 없음) · 첫 전송량 늘리기(첫 연결 0.2초쯤 빨라지나 컨테이너를 새로 만들 때마다 사라져 안 씀).
- 확인: analyze 0 · 앱 시험 158(새 `keep_alive_test` — 3초로 되돌리면 실패함) · 서버 시험 통과(새 `GlobalExceptionHandlerTest`) · 로컬 8081(빈 시험 DB)에서 사진을 받다가 끊어도 오류 로그 0. ⚠️ **실기기·에뮬레이터 화면으로는 안 봤다.**
- 서버 점검(같은 날): 컨테이너 넷 정상 · V39 · 디스크 12% · 매일 백업 있음 · 18:00:01 정리 배치 매일 돎.

### 2026-12-24 [상점] — `수정사항/20261224` 상점 몫: 관리 화면 셋 [나가기] → [확인]

- **포스트 앨범 관리 화면 맨 아래 버튼**이 [확인] / [確認]이 됐다(누르면 예전처럼 닫힌다). [확인]이 박힌 상점 그림이 드라이브에 없어서 공용 팝업의 글자 없는 흰 틀(`scene_popup/button_popup_white.png`, 742×139)을 **가운데만 늘려** 808×139로 쓰고 글자는 폰트(`commonConfirm`) — `store_widgets.dart` `ShopConfirmButton`. 새 그림은 안 들였다.
- 문서는 포스트 앨범만 짚었지만 **사용자 결정(같은 날 "둘 다 바꾸기")으로 자동 번역 · 부스트(쓰는 중) 관리 화면도 [확인]**. 부스트를 쓸 수 있을 때는 [사용하기 (1개)] 그대로. **구매 완료 팝업 둘은 [나가기] 그대로**(바로 위에 [보유 상품 확인]이 있어 헷갈린다). "최대 9장" 문구는 문서대로 손대지 않았다.
- 대조 도구: 이름에 ` copy`가 붙은 `frame_primealbum_kr copy.png` 두 장을 `SHARED`에 넣어 더는 새 그림으로 안 뜬다(새 그림 0).
- 확인: analyze 0 · 앱 시험 157(새 `shop_manage_confirm_test` 5) · 실제 폰트로 화면을 그려 한·일 눈으로 봄. **안 본 것: 에뮬 · 실기기.** 서버는 안 바꿨다. 드라이브 빌드에는 안 올렸다(모든 세션이 끝난 뒤).

### 2026-12-24 [포스트] — `수정사항/20261224` 포스트 몫: 둘째 칸부터 「사진을 추가해주세요」

- **등록한 사진 뒤의 빈 칸 문구**가 「사진을 추가해주세요」 / 「写真を追加してください」로 바뀌었다(**임시** — 정식은 나중 기획안, 그때는 ARB `homeEmptySlotHint`만 바꾼다). 사진이 하나도 없을 때의 첫 칸은 예전 그림 그대로.
- 🎨 문구가 배경 그림에 박혀 있어 **글자만 지운 배경**을 만들었다: `scene_post/back_nopost_blank.jpg`(1022×1790, 0.5MB, 카메라 그림은 남김). 전달받은 그림이 아니라 대조 도구에 "저장소에만 있음"으로 뜨는 것이 정상. 원본 배경이 바뀌면 이것도 다시 만들 것.
- 🔴→✅ **[사진 삭제] 팝업을 띄운 채 앱을 나갔다가 18시가 지나 돌아와 [네]를 누르면 오류**가 났다 — 복귀 때 목록이 새로 읽혀(12-24 `refreshIfStale`) 비었는데 거기서 지울 사진을 골랐다. 이제 묻기 전에 사진을 정해 둔다(목록이 바뀌어도 엉뚱한 사진을 지우지 않는다).
- 확인: analyze 0 · 앱 시험 152(새 `post_empty_slot_test` 4, 삭제 건은 옛 코드에서 실패함을 확인) · 에뮬+로컬 서버에서 한·일(시험 사진은 지움). 안 본 것: 실기기. 서버는 안 바꿨다. 드라이브 빌드에는 안 올렸다(모든 세션이 끝난 뒤).

### 2026-12-24 [달빛 한마디] — `수정사항/20261224` 한마디 몫: 사진만으로 등록 · 얼굴 그림 · 상태바 글자

- **글이나 사진 중 하나만 있으면 등록된다** — [내 한마디 등록]과 [답글 상세]의 답글 둘 다(10-11 "글이 있을 때만"을 뒤집음). 서버 `CreateDailyAnswerRequest.body`의 `@NotBlank`를 빼고 `DailyQuestionService.write`가 둘 다 없을 때만 400. 글은 빈 글자로 저장 — 마이그레이션 없음.
- 글 없는 한마디·답글은 글 줄을 두지 않는다. 목록의 [원문보기]도 없다(볼 원문이 없다).
- **얼굴 사진 없는 사람** → `PersonFace`(목록 · 상세 머리 · 답글). 한마디 응답에 `gender`를 더했다.
- **목록·상세 상태바 글자**를 어둡게(`AnnotatedRegion(dark)`), 타이틀의 밝은 지정은 앱 뿌리 기본값과 겹쳐 뺐다. 함정 #91의 낡은 스낵바 설명도 고침.
- 확인: analyze 0 · 앱 시험 148(새 `daily_photo_only_test` 3) · 8081에서 `verify_word` 31/31(새 8) · `verify_comment_photo_only` 12/12 · `verify_comment_once` 17/17 · 에뮬에서 사진만 등록 → 목록 → 상세 → 사진만 답글, 한·일. 안 본 것: 카메라 촬영 · 실기기.
- ☁️ AWS 배포함. 로컬 8080은 옛 코드 — 재기동 필요. ⚠️ 옛 빌드 앱은 사진만 올린 한마디를 빈 줄로 보인다. 드라이브 빌드에는 안 올렸다(모든 세션이 끝난 뒤).
- 🔎 판단: 둘 다 비었을 때 안내는 *"답변을 입력해 주세요."* 그대로 — 새 문구가 기획서에 없다.

### 2026-12-24 [가든] — `수정사항/20261224` 가든 몫: 사진만으로 댓글 등록 · 얼굴 그림

- **댓글·답글은 글이나 사진 중 하나만 있으면 등록된다.** 서버 `CreateCommentRequest.body`의 `@NotBlank`를 빼고 `CommentService.add`가 둘 다 없을 때만 400으로 거절. 한마디 답글도 같은 코드라 **서버는 함께 풀렸다**(앱 쪽 `_canSend`는 `/word` 몫). 글은 빈 글자로 저장 — 마이그레이션 없음.
- 글 없는 댓글은 글 줄을 두지 않는다. 번역은 빈 글을 원래 건너뛴다.
- **얼굴 사진 없는 사람** → `PersonFace`. 댓글 응답에 `authorGender`를 더했다.
- 🐞 **댓글창을 닫으면 딴 사람 카드가 나오던 것**: 사진을 고르러 앱을 떠났다 오면 피드가 새로 읽혔다(1분 규칙). 댓글창·팝업이 떠 있는 동안에는 다시 읽지 않는다.
- ✅ [대화 요청 수락] 팝업은 채팅·글 쓰는 중에도 띄우는 것으로 확정 — 코드는 그대로.
- 확인: analyze 0 · 앱 시험 145(새 `comment_photo_only_test` 2) · 8081에서 `verify_comment_photo_only` 12/12(새) · `verify_post_comment_own` 5/5 · `verify_comment_once` 17/17 · `verify_word` 23/23 · 에뮬(한국어)에서 사진만 등록 → 목록 → 크게 보기 → 닫아도 같은 카드. 일본어는 안 봤다(글이 없는 변경). 드라이브 빌드에는 안 올렸다.

### 2026-12-24 [대화방] — 수정사항 12-24: 같은 나라 [원문] 미노출 · 사진 없는 사람 얼굴 그림

- **`[원문]`**(`received_request_screen.dart`): 상대와 같은 나라면 안 보인다(10-04 "흐리게"를 뒤집음, 기획 답 *"미노출로 해줘"*). 자리는 비워 둬 한마디·버튼 위치는 그대로다.
- **얼굴 그림**: `TalkCell`에 `gender`(필수)를 두고 사진이 없거나 못 받으면 `NoPhotoPanel` — 대화 목록 · 대화 받은 신청 · **친구 받은 신청**(`friends_screen.dart` 한 줄)이 함께 바뀜. [받은 신청] 상세도 같다.
  바탕은 흰 글자가 읽히게 `surfaceHigh`(친구 요청 상세와 같은 값), 셀에서는 얼굴을 이름 줄 위쪽에 올려 국기·나이와 안 겹친다.
- ✅ analyze 0 · 시험 143 · 에뮬(한국어, 로컬 서버) — 대화 목록 · 받은 신청 · 상세 둘(한국 상대는 [원문] 없음, 일본 상대는 있음) · 친구 받은 신청, 남·여 그림. 일본어는 안 봤다(글이 없는 변경).
- 서버 변경 없음(성별은 채팅창·친구 세션이 이미 내려 줌, V39 배포됨). `demo-` 데이터는 되돌림. 드라이브 빌드에는 안 올렸다.
- 남은 것: 받은 신청 신고·차단은 시안이 오면.

### 2026-12-24 [친구] — `수정사항/20261224` 친구 몫: [원문보기] 미노출 · 주메뉴 [친구] N마크 · 얼굴 그림

- **`[원문보기]`**: 친구 요청 상세 · 친구 포스트 정보에서 **같은 나라면 아예 안 보인다**(10-04의 "흐리게 자리만"을 뒤집음).
- **주메뉴 [친구] N마크**: `lib/app/friend_request_mark.dart` — 열어 보지 않은 친구 신청이 있으면 켜지고 [친구] 탭에 들어가면 꺼진다.
  본 신청은 기기에 적어 둬 앱을 다시 켜도 안 켜진다([대화방] N과 같은 방식). 자리 시안이 없어 **[대화방]과 같은 간격**으로 뒀다(외곽선 기준 750, 18).
- **사진 없는 사람**: 친구 목록 원 → `PersonFace`, 두 상세의 사진 칸 → `NoPhotoPanel`(바탕은 어두운 `surfaceHigh` — 밝으면 흰 뒤로가기 화살표가 안 보인다).
- 서버 `GET /friends/requests`에 `partnerGender`를 더했다(마이그레이션 없음).
  🚧 **[친구] › [받은 신청] 셀**은 대화방 공용 `TalkCell`이라 아직 빈 칸이다 — `/talk`이 셀을 바꿀 때 성별만 넘기면 된다(09 §0 대화방 줄).
- 🔗 **공용·남의 파일**: `main_bottom_nav.dart` · `main_shell.dart` · `chat_request_mark.dart`(저장 이름을 받게) · `request_popup.dart`(친구 화면 둘만 씀) ·
  `moderation_provider.dart`(신고·차단 뒤 받은 친구 신청도 다시 읽기 — 안 그러면 N이 남는다).
- ✅ analyze 0 · 앱 시험 141(새 `friend_request_mark_test` 4) · `verify_friend` 26/26(8081) · 에뮬(한국어)에서 N 켜짐·꺼짐·재실행·실시간, 두 상세, 목록 확인.
  신고·차단 뒤 N이 꺼지는 것은 앱에서 눌러 보지 않았다.

### 2026-12-24 [채팅창] — `수정사항/20261224` 채팅창 몫: 사진 보내기 · 얼굴 그림 · 카카오톡식 비율

- **사진 보내기**(V39 · 소켓 `type=IMAGE`): 입력줄 왼쪽 [사진] → 앨범/카메라 → 입력줄 위에 작은 사진 → [보내기]. **글 없이 사진만**, 글만, 둘 다(사진 → 글, 메시지 두 개) 된다. 말풍선 틀 없이 둥근 사진(최대 600×780), 누르면 크게. 실패하면 사진이 남아 다시 누르면 된다.
- 🔎 판단: 사진 버튼은 `참고화면.png`의 왼쪽 자리에 두고 [GIF]는 칸 안 오른쪽 끝으로 옮겼다(10-25 "GIF는 되살린다" 결정을 지키려고). 줄의 높이·칸 그림은 그대로.
- 목록 미리보기는 그대로 **마지막 글**(기획서 6-1 "이미지 및 음성 대화는 제외").
- **사진 없는 상대** 머리·메시지 얼굴 → `PersonFace`. 대화 목록 응답에 `partnerGender`를 더했다(서버·`ChatRoomSummary` — `/talk`도 이 값을 쓰면 된다).
- 서버가 전송을 거절하면(닫힌 방 · 음성 횟수 소진 …) 5~10초 기다려 "보내지 못했어요"라고 하던 것을 **바로 그 이유**로 말한다.
- ✅ **카카오톡식 비율**(비교 그림을 보고 사용자가 "제안대로"). 1080 기준: 글 40 → 46 · 줄 1.525 → 1.35 · 시간 32 → 30(말풍선에 붙임 32 → 14, 아랫변 23 → 4) · 말풍선 안쪽 여백 위아래 28/30 → 19/21, 좌우 47/40 → 40/30 · 줄 사이 58 → 30 · **같은 사람이 같은 분에 이어 보내면 사이 10, 얼굴은 첫 줄에만, 시간은 마지막 줄에만**. 카카오톡 수치는 공식 자료가 아니라 어림이다. 머리·안내 줄·입력줄·음성 말풍선 속은 시안 그대로. 🚨 **드라이브 빌드는 모든 세션이 일을 끝낸 뒤에**(사용자 12-24).
- 확인: `verify_chat_image.py` 13/13(8081 · 시험용 DB) · analyze 0 · 앱 시험 137(새 `chat_photo_test` 3) · 에뮬에서 사진만/사진+글/크게 보기/한·일 · [프로필 보기] 새 로고 한·일, 같은 나라 [원문보기] 없음, 큰 사진 없으면 얼굴 그림 ✅. 안 본 것: 카메라 촬영 · 실기기 · 두 폰 사이.
- ⚠️ 옛 빌드 앱은 사진을 **빈 말풍선**으로 보인다 — 새 빌드가 필요하다. 지워진 메시지의 사진 파일은 음성처럼 스토리지에 남는다(정리 배치 없음).

### 2026-12-24 [프로필] — `수정사항/20261224` 프로필 몫: 생년월일 · 거주 국가 · 자기소개 · 동그란 사진

- **생년월일**: 2000/01/01 없이 **빈칸 + 자판 열림**으로 시작(11-28 결정을 뒤집음). 숫자 칸을 누르면 쓴 숫자가 **다 지워진다**(여덟 자를 채웠든 쓰는 중이든).
- **거주 국가**도 「선택해 주세요」로 시작(앱 언어의 나라로 채우던 것 제거 — 10의 MSG5 결정을 뒤집음). 나라 없이 지역·세부를 누르면 *"거주 국가를 선택해 주세요."* 팝업(예전엔 아무 반응이 없을 자리).
- **자기소개**(가입 · 프로필 편집 둘 다): 안내 글 크기 42 → 쓰는 글과 같은 **42×1.3** · 예시 질문 넷 삭제. 🔎 판단: 안내의 **"(최대 300자)"도 뺐다** — 키운 크기로는 한 줄에 안 들어가 도로 줄어들고, 남은 글자 수가 오른쪽 아래에 있다.
- 🔴 **동그란 사진**: 고친 앱 + 로컬 서버 + 에뮬에서 새 계정으로 처음부터 해 봄 — [프로필]에서 올리면 바로 보이고 **앱을 다시 켜도 남는다**. 60분 문제(그 외가 고침)가 유력한 원인이나 기획자 폰에서 본 것과 같은지는 새 빌드로 확인해야 한다. ⚠️ **남은 것**: 가입 STEP 7에서 올린 사진은 **큰 사진에만** 들어가 동그라미는 기본 얼굴 그림이다(재현함). 기획서 8-1은 "얼굴 사진 미등록 시 성별 기본 이미지"라 지금이 기획서대로 — ✅ 사용자 결정(12-24) **"지금대로 두기"** — 가입 사진은 큰 사진에만, 동그라미는 [프로필]에서 따로 올린다.
- **함께 맞춘 공용 화면**(`profile_preview_view.dart`, 기획 답 두 건 — 어느 줄에도 없던 자리): [프로필 보기]의 `[원문보기]`는 **같은 나라면 안 보인다**(10-05 "흐리게"를 뒤집음, `showViewOriginal`) · 큰 사진이 없으면 회색 사람 아이콘 대신 `NoPhotoPanel`(성별 얼굴 그림). `profile_view_screen.dart`는 그 값 넘기는 줄만.
- 확인: analyze 0 · 앱 시험 134(새 `onboarding_steps_test` 3) · 에뮬(한국어)에서 가입 STEP 1~7 끝까지 · 한·일 그림. 안 본 것: 남의 [프로필 보기] 에뮬 · 프로필의 [자기소개 편집] · 실기기. **드라이브 빌드엔 없다 — 다음 빌드부터.**
- 에뮬: AWS 기본 빌드로 되돌림. 있던 로그인(로컬 서버의 Nari)은 서버가 달라 로그인 화면이 됐다. 로컬 DB에 시험 계정 하나(`ㄹ184038`)가 남아 있다.

### 2026-12-24 [그 외] — 신고 · 대화/친구 신청 · 신청 수락 팝업도 아래 시트로 (사용자 "모두 바꿔줘")

- **공용 `showPopupSheet` · `PopupCanvas`**(`popup_parts.dart`): 확인 팝업까지 한 틀. 폭 전체 흰 판 · 바깥 누름/끌어내림 = `null`(신청 거절이 아니다). 화면이 낮으면 통째로 줄고 스크롤은 없다.
- **신청 팝업 넷(`PersonPopup`)**: 얼굴·글·칸의 크기와 가로 자리는 시안 그대로, 세로는 버튼 사이만 좁힘. **자판이 올라와도 검은 버튼까지 보인다**(흰 버튼은 자판 뒤).
- **신고**: 제목·글을 버튼 왼쪽 끝에 맞춤(확인 팝업과 같게), 줄 간격 178 → 160.
- **대화 신청 발송 확인**: 따로 그리던 카드를 없애고 `ConfirmDialog.alert` 한 줄로. 카드 `PopupFrame`은 삭제, 그림 `frame_popup.png`는 파일만 남고 쓰는 곳이 없다.
- 확인: `dart analyze` 0 · 앱 시험 131개 · 에뮬레이터(로컬 서버, 일본어)에서 받은 대화 신청 · 친구 신청(자판 포함) · 신고 · 끌어내려 닫기. ⚠️ 실기기와 발송 확인 팝업의 에뮬레이터 화면은 안 봤다.

### 2026-12-24 [그 외] — 수정사항 12-24의 그 외 몫: 사진 60분 문제 · 사진 속도 · 공용 팝업 시트 · 얼굴 그림 조각

- 🔴→✅ **60분 뒤 처음 보는 사진이 안 뜨던 것**: `authHeadersProvider`(처음 읽은 토큰을 끝까지 씀)를 없애고, 모든 서버 사진을 **`ServerImageLoader`**(`core/network/server_image.dart`)로 받는다 — REST와 같은 길이라 토큰이 저절로 갱신된다. 화면은 `AuthedImage`만 쓴다. **`Image.network`로 서버 사진을 직접 부르지 말 것.**
- 🔴→✅ **토큰 갱신을 한 번에 하나만**(`DioClient._refreshing`): 사진 여러 장이 함께 401을 받으면 저마다 갱신해 로그아웃될 수 있었다. 다시 보낼 때 `responseType`도 넘긴다(음성·사진 바이트).
- ✅ **폰에 저장**: 받은 사진을 앱 캐시 폴더 `server_images`에 7일 · 200MB까지. 사진을 바꾸면 이름(UUID)이 바뀌어 옛 사진이 안 남는다. 📌 이름이 고정된 임시 유저 사진(`seed/…`)만은 같은 이름으로 갈면 7일까지 옛 것이 보인다.
- ✅ **올리는 용량**: 편집 결과를 PNG → **JPEG 88**(`core/util/jpeg.dart`, `image` 꾸러미, 다른 isolate) — 같은 1080×1621 사진 1.9MB → 0.26MB. 댓글·한마디 답글 사진은 긴 변 1600까지. 이미 올라가 있는 PNG는 그대로다.
- ✅ 내 포스트 사진을 못 받았을 때 「오늘의 포스트를 시작하려면…」 그림(사진이 없는 것처럼 보임) 대신 빈 바탕.
- 🔁 **공용 팝업 `ConfirmDialog`가 아래에서 올라오는 시트**(수정사항 12-24): 폭 전체 흰 판 · 바깥 누름/끌어내림으로 닫힘 · 높이는 글 길이 · 글은 버튼 왼쪽 끝에 맞춤. 부르는 쪽은 그대로. 🔎 **신고 · 대화/친구 신청 · 신청 수락 팝업은 예전 카드 그대로**(문서가 "확인 혹은 네 아니오 팝업"이라 했다). → 같은 날 사용자 결정으로 모두 시트로 바꿈(바로 위 기록).
- 🆕 **`shared/widgets/person_face.dart`**: `PersonFace`(동그라미) · `NoPhotoPanel`(네모난 큰 자리) · `NoPhotoFace` — 사진 없는 사람은 모두 이것(기획 답). 신청 팝업은 갈아 끼웠고 나머지 화면은 각 세션 몫(09 §0).
- 확인: analyze 0 · 시험 130(새 `server_image_test` 7, 팝업 시험 갈아 씀) · 에뮬+로컬 서버(토큰 60초로 줄임): 만료 뒤 처음 보는 가든 사진이 뜸 · 캐시 파일 생김 · 동그란/큰 프로필 사진 올리면 바로 보임 · 종료·차단 팝업·끌어내려 닫기. 실기기·AWS 서버로는 아직. **드라이브 빌드엔 없다 — 다음 빌드부터.**

### 2026-12-24 [그 외] — 드라이브 새 문서·리소스 확인 · `수정사항/20261224` 세션별로 나눔

- **새 문서 하나**: `수정사항/20261224`(15:20). 🚨 그 안의 **`<기획사항>` 칸은 기획자용 — 읽지도 반영하지도 않는다**(사용자 12-24). 나머지만 `tools/spec/text/fix_20261224.txt`에 옮겼다. `20261212`는 저장본과 같음 · 기획서는 261215 그대로.
- **리소스**: 대조 528장 같음 · 새로 들일 그림 0(뜨는 둘은 이미 있는 프라임 그림의 사본) · 12-24 10:47의 [미리보기] 로고 둘은 이미 들어 있음.

| 칸 | 내용 | 세션 |
|---|---|---|
| 최적화 | 사진 올리기·불러오기 속도, 갱신 구조 정리 | 그 외 · `/server` |
| 공용팝업 | [확인]·[네/아니요]를 거주지 고르기처럼 아래 시트로 | 그 외 |
| 프로필 생성 | 생년월일 빈칸 시작 · 누르면 지움 / 거주 국가 「선택해 주세요」 / 자기소개 안내 글자·예시 삭제 | `/profile` |
| 상점 | 포스트 앨범 사용 중 [나가기] → [확인] | `/shop` |
| 프로필 | 🔴 동그란 사진 적용 안 됨 | `/profile`(+ 그 외) |
| 대화 및 댓글 | 사진만으로도 등록 | `/garden`(서버 먼저) → `/word` · `/chat` |
| 대화방 | 채팅에 사진 · 카카오톡 같은 비율 | `/chat` |
| 기획확인 안 | 물음 11개의 답 — 10의 표 | 여러 세션 |

- 🔎 **사진이 느린 까닭(잰 것)**: 둘 다다. ㉮ **용량** — 편집 결과를 PNG로 올려 평균 1.3MB(가장 큰 것 3.1MB), 임시 유저 JPEG는 0.08MB. ㉯ **거리** — 이 PC에서 시드니 서버까지 첫 연결 0.75~0.96초(연결만 0.24~0.49초), 3MB 받기 약 2초. 게다가 **폰에 저장하지 않아** 앱을 켤 때마다 다시 받는다(`Image.network` · 서버 `Cache-Control` 없음).
- 🔴 **찾은 것 — 60분이 지나면 새 사진이 안 뜰 수 있다**(코드로 확인, 앱에서 재현은 안 함): `/files`는 로그인 증명이 없으면 401인데 `authHeadersProvider`는 처음 읽은 것을 끝까지 쓰고, 증명은 60분이면 끝난다. 그 뒤 처음 보는 사진은 기본 그림으로 나온다. "버그인지 알기 힘들다"의 유력한 까닭.

### 2026-12-24 [그 외] — 받은 좋아요·댓글 수를 탭 열 때 다시 읽기(내 포스트 · 한마디 상세)

사용자가 *"누군가 내 사진에 좋아요나 댓글을 달았는데 나는 그걸 어느 타이밍때 알 수 있을까?"* → 소켓·푸시와 견준 뒤 **"탭 열 때만"**.
- 🔴→✅ **내 포스트**는 앱을 다시 켜거나 댓글 창을 닫을 때만 숫자가 바뀌었다(탭 재진입 X · 9-19에 스크롤을 막아 당겨서 새로고침도 X). 가든과 같은 `Freshness`(1분) + `RefreshOnVisible`을 붙였다 — 탭 재진입 · 앱 복귀. 읽는 사이 사진을 등록·삭제했으면 늦게 온 옛 응답은 버린다.
- **한마디 답글 상세**(`dailyAnswerProvider`)는 한 번 읽으면 앱을 끌 때까지 남았다 → `autoDispose`, 들어올 때마다 새로.
- 확인: analyze 0 · 앱 시험 122(새 `my_post_refresh_test` 3) · 에뮬+로컬 서버: 1분 안 재진입은 그대로, 1분 뒤 재진입·앱 복귀는 바뀜, 상세 재진입 0 → 2(시험 데이터 지움). **드라이브 빌드 `20261224-1`에는 없다 — 다음 빌드부터.**
- 📌 실시간(소켓)은 안 하기로 함. 하게 되면 이미 붙어 있는 소켓에 이벤트만 더하면 되고 서버 요금은 안 는다. 기획서엔 좋아요·댓글 알림 이야기가 없다.

### 2026-12-24 [그 외] — 임시 유저 빈 프로필 칸 채움 · 가든 카드에 관심사가 안 보이는 까닭

사용자 *"관심사도 랜덤으로 1개에서 3개 채워넣어주고 자기소개나 뭐 채울 수 있는것 등은 채워줘"*.
- AWS에서 비어 있던 것: 관심사 15명 · 자기소개 17명 · 활동 지역 11명 · 마지막 접속 14명 → **52명 모두 0**. 빈 칸만 채웠고 포스트·댓글·대화 수는 앞뒤가 같다.
- 표는 `seed_users.py`의 `FILL`(관심사는 무작위로 뽑아 박고, 자기소개를 거기에 맞춰 씀) → `fill_sql()`이 빈 칸에만 넣는다. 새로 만들 때 · 매일 18:02 채우기 · `seed_demo.py --me` 모두 거친다.
- 📌 이제 임시 유저로는 "관심사·소개·지역 없는 사람", "접속 기록 없음"을 못 본다.
- ❓ **가든 카드·친구 포스트의 관심사 칩은 `영화`(INT006)만 보인다** — 데이터가 아니라 10-04 기획 결정("그림 없는 건 감춘다") 때문이다(`GardenArt.interestArt`, 39종 중 그림 한 장). [프로필 보기]에는 다 나온다. 코드로 그릴지 사용자에게 물음.

### 2026-12-24 [그 외] — 임시 유저 52명 모두 프로필 사진 두 장 · 드라이브 빌드 `20261224-1.apk`

사용자 *"프로필 사진 두개도 저것들과 같게 해줄 수 있어? 그렇게 해놓고 이번 스펙으로 빌드해줘"*.
- 가든 40명은 이미 얼굴·큰 사진이 포스트와 같은 사람이었다. 빈 것은 **대화방·친구 데모 12명** — 열 명은 큰 사진(`main_photo_key`)이 없었고, 민서(`demo-u4`)·채원(`demo-f4`)은 둘 다 없었다 → 같은 사람 사진으로 채움(새 사진 14장, 모두 263장).
- AWS는 **사진 키만** 바꿨다(오늘 포스트·대화는 그대로). 키 104개와 서버 파일 대조 빠짐 0 · 원본(`~/moonlight/demo/people`)도 새로 올림. 로컬 에뮬에서 민서로 대화방 칸·채팅창·[프로필 보기] 확인(시험 방은 지움).
- 📌 이제 임시 유저 중에 **사진 없는 사람이 없다** — 사진 없는 모습(10 가. ④)을 보려면 사진을 건너뛰고 가입한다.
- 빌드: 코드는 12-24 `89fc8d5`까지. 드라이브 파일이 만든 것과 바이트까지 같고, 에뮬에서 타이틀까지 켜짐. **로그인 뒤와 실기기는 이 파일로 안 봤다.**

### 2026-12-24 [그 외] — 12-23 수정사항 뒤 전체 확인 · 🔴 임시 가든 사진이 저녁마다 지워질 뻔한 것 고침

사용자 *"다 수정했는데 다시 한번 전체적으로 문서와 리소스와 프로젝트를 살펴봐줘"*.
- **수정사항 12-12 ~ 12-23 전부 들어감**(남은 것은 기획 답을 기다리는 "빈 칸 안내 문구"뿐). 드라이브는 12-24 10:50 뒤로 새 것 없음 · 기획서 그대로 `261215`.
- 자동: analyze 0 · 앱 시험 119 · ARB 502 짝 맞음 · 대조 도구 🔴 0 · 🟠 0 · AWS 정상(컨테이너 넷 · jar 12-18 = 마지막 서버 커밋).
- 에뮬(로컬 서버, 시험 데이터는 지움): 이유 안 고르고 신고 → 안내 · 신고·차단 실제 전송 → **채팅창이 닫히고 목록 위에 안내** · 앨범 등록 → 안내 [확인] 뒤 닫힘 · 타이틀 [로그인 선택] 새 판 · 프로필 `…` 없음 · 미리보기 새 로고.
- 🔴→✅ **임시 가든 매일 채우기의 버그**(오전에 만든 것, 첫 실행 전): 18:00 정리는 지난 포스트의 **사진 파일까지** 지우는데(`SchedulerService.cleanupPreviousSessions`) 18:02 작업은 DB만 채웠다 → 저녁부터 사진이 전부 깨질 상황. 원본 한 벌을 서버 `~/moonlight/demo/people`(업로드 폴더 밖)에 두고 채우기 전에 되돌린다. 서버에서 두 장을 지우고 cron과 같은 환경으로 돌려 249장으로 돌아옴을 확인 — **실제 18:02 첫 실행은 아직**.
  · 같은 까닭으로, 앱에서 `seed/people` 사진이 붙은 포스트를 지우면 견본 파일이 사라진다(로컬은 `people_photos.py`가 다시 받는다).
- 남은 다듬기: 한마디 답글 목록·상세의 상태바 시계가 미색 위에 흰 글자(`/word`, 09에 기록돼 있음) · 실기기 확인.

### 2026-12-24 [프로필] — 프로필 머리의 `…`(로그아웃) 제거

사용자 *"프로필창에 우측 상단에 점세개로 누르면 로그아웃 나오는 버튼 … 제거해줘"* — 2026-11-15 "그 위치에 그대로"를 덮는다. `profile_screen.dart`의 메뉴와 ARB `profileLogout`(한·일)을 뺐다.
- 🚨 **이제 앱 안에 로그아웃할 길이 없다** — 계정을 바꾸려면 앱 데이터를 지우거나 다시 설치한다. 로그아웃 기능(`SessionController.signOut`)은 남겨 두었다(지금 부르는 곳 없음) — 자리가 정해지면 부르기만 하면 된다.
- 확인: analyze 깨끗 · 테스트 119/119 · 에뮬에서 `…`가 없고 그 자리를 눌러도 반응 없음.

### 2026-12-24 [프로필] — 흰 바탕 로고 일본어 새 판 + 시안 자리(수정사항 12-23)

*"미리보기 기본, 상세 화면 수정 (타이틀 아이콘 변경)"*. `8. 프로필_미리보기 화면`(12-24 10:47)에 일본어 새 로고(보라 「月あかりトーク」 + 달 말풍선 521×94)와 좌표 시안이 왔다.
- 그림: `preview/ja/title_appmains.png` 교체, `localizedAssets` 규격 365×113 → 521×94. 한국어는 이미 넣은 것과 같은 파일.
- 자리: 시안대로 **한 394,140 · 일 293,140**(`ProfilePreviewView.logoLeft/logoTop`). 화면 가운데가 아니다(가운데면 한 354 · 일 279) — 한국어를 가운데에 두었던 앞 작업도 함께 고침.
- 남의 [프로필 보기]도 같은 위젯이라 따라온다. 대조 도구 `OUTDATED`에 일본어 옛 로고도 추가(`채팅창_프로필 보기` 폴더에 옛 그림 둘이 남아 있다).
- 확인: analyze 깨끗 · 테스트 119/119(`test/profile_preview_logo_test.dart` 둘 새로) · 대조 🔴 0 · 에뮬(AWS 빌드)에서 [미리보기] 기본 한·일. 안 본 것: 남의 [프로필 보기] · 실기기. 드라이브 빌드에는 안 올렸다.

### 2026-12-24 [대화방] — [받은 신청] 상세 로고 제거(수정사항 12-23)

- *"받은신청 상세 화면 수정 (타이틀 아이콘 제거)"* → `received_request_screen.dart` 머리 줄에서 로고를 뺐다. 새 시안(12-24 10:39)에서 바뀐 것은 로고뿐 — 나머지 자리는 그대로. `RequestDetailArt.logo*` · 대조 도구 `SHARED` 한 줄도 지움. 로고 그림은 미리보기·프로필 보기가 계속 쓴다.
- 시험: 프로필 세션이 넣은 "일본어 로고 옛 자리"를 "일본어 — 로고 없음 · [프로필] 714"로 바꿈.
- ✅ 에뮬 **일본어**(로컬 서버)에서 [받은 신청] 상세 → [프로필] 다녀오기, 빈 목록 넷까지 봄 — 밀린 일본어 확인 끝. 빈 목록은 「…ありませ/ん。」·「…しょ/う。」처럼 끝 글자만 넘어가는 곳이 둘(친구 화면).
- 남의 화면에서 본 것: 일본어 [프로필 보기]는 아직 옛 로고(새 판 도착, 프로필 몫).
- 에뮬은 AWS 빌드 · 한국어 · 원래 로그인으로 되돌림. 드라이브 빌드에는 안 올렸다.

### 2026-12-24 [대화방] — 빈 목록 안내 글 키움(수정사항 12-21 `<대화방> <친구>`)

- *"데이터가 없을 시 출력되는 가이드 문구의 폰트를 30프로 증가, 줄 간격 20프로 확대, 좌우 여백을 70픽셀"* → 공용 `CellEmpty`(`talk_cell.dart`) 한 곳: 글자 14 → **18.2** · 줄 1.5 → **1.8** · 좌우 **70px**(시안 픽셀). 글 내용은 그대로.
- 글이 커져 "친구 요 / 청을"처럼 끊겨서 `keepKoreanWords`를 씌웠다(한국어만).
- 🔗 함께 바뀐 곳: 대화 목록 · 받은 신청 · 친구 목록 · 받은 친구 신청 · 친구 목록 불러오기 실패.
- ✅ analyze 0 · 시험 113(`test/cell_empty_test.dart` 10개 새로 — 다섯 글 × 한·일) · 에뮬(한국어, AWS)에서 빈 화면 넷. ⚠️ 일본어는 시험 그림으로만 — 「…ありませ/ん。」처럼 끝 한두 글자만 다음 줄로 가는 곳이 둘 있다(받은 친구 신청 · 친구 목록).
- 빈 [친구 목록]만 글이 45px 높던 것(예전부터)도 맞췄다(사용자 "맞춰줘") — `friends_screen.dart`, 빈 목록·불러오기 실패일 때만 여백 45. 에뮬에서 재니 대화 목록·친구 목록·받은 친구 신청 첫 글자가 모두 y=863. 불러오기 실패 화면은 직접 띄워 보지 않았다.
- 드라이브 빌드에는 안 올렸다.

### 2026-12-24 [프로필] — 흰 바탕 로고 새 판: 한국어 먼저(사용자 결정)

사용자 *"일본어 버전이 없더라도 일단 한국어부터 적용"*. `받은 신청/title_appmains_kr.png`(12-24, 보라 글자 + 달 말풍선 371×95)를 공용 한 벌 `scene_profile/preview/title_appmains.png`에 넣었다 → 내 [미리보기] · 남의 [프로필 보기] · 대화방 [받은 신청] 상세가 함께 바뀜. **일본어는 옛 로고 그대로.**
- 자리: [받은 신청] 상세 한국어 204,140(12-24 좌표 시안) · 일본어 옛 자리 217,134(`RequestDetailArt.logoAt(ja)` — 대화방 파일, 로고 줄만). [미리보기]·[프로필 보기]는 새 시안이 없어 **옛 로고 칸(133~246) 한가운데**(한 142 · 일 133).
- 대조 도구에 `OUTDATED`(옛 판 md5) — `프로필_미리보기`·`채팅창_프로필 보기` 폴더에 남은 옛 로고를 🔴로 띄워 되돌리는 일을 막는다. 새 그림이 오면 다시 알려 준다.
- 확인: analyze · 테스트 114/114(일본어 옛 자리 테스트 하나 추가) · 대조 🔴 0 · 🟠 0 · 네 경우(두 화면 × 한·일)를 그려 봄 · 에뮬 [미리보기].

### 2026-12-24 [프로필] — 타이틀 화면 새 판(수정사항 12-23, 자동 로그인 화면 포함)

그래픽 소스 `로그인 화면/타이틀 화면`(12-23 15:45). 배경 = 하늘색 → 보라 그러데이션(그림 없음) · 로고 = 달 말풍선 + 글자(한 444×421 · 일 674×402). 버튼 그림은 그대로.
- **자리**(`title_art.dart`): 로고 한 315 · 일 202 — [로그인 선택] 746 · [자동 로그인] 989(이제 한·일 같다) · 버튼 148 × 1664·1851·2046. 한·일 × 두 상태를 1080×2640으로 그려 참고화면과 재니 모두 1px 안.
- **안내 글**: 시안이 더 크고 그림자가 없다 → 참고화면 글 너비(한 617 · 일 611)에 맞춰 **42 → 한 51 · 일 41**, 굵기 500 → 400, 그림자 뺌. 시안 2431은 글자가 보이는 윗변이라 글 상자 윗변은 한 2420 · 일 2435.
- **상태바 글자를 어둡게**(시안에 없는 판단) — 배경 위쪽이 밝은 하늘색이라 흰 시계가 묻힌다. 아래 제스처 막대는 밝은 채로. 타이틀을 벗어나면 앱 기본(밝은 글자)으로 돌아온다.
- **짧은 화면(16:9)**: 버튼이 예전보다 480쯤 내려와, 시스템 바 위로 끌어올린 안내 글이 Google 버튼과 겹친다 → 겹치는 만큼만 버튼 셋을 함께 올림(1080×1920에서 확인). 2424·2640은 시안 그대로.
- **확인**: analyze 깨끗 · 테스트 103/103 · 대조 도구 🔴 3 → 0 · 에뮬(AWS 빌드)에서 [자동 로그인] → 메인. [로그인 선택]은 에뮬이 로그인돼 있어 위젯을 그려서만 봄(한·일 × 세 높이). 실기기는 아직.
- 📌 새로 온 그림(그 외 기록 뒤, 12-24 09:53): `대화방 화면/받은 신청/title_appmains_kr.png`가 **보라색 새 로고**(글자 + 달 말풍선, 283×113 → 371×95). 저장소에서는 내 [미리보기]·남의 [프로필 보기]·[받은 신청] 상세가 한 장을 같이 쓰는데, `프로필_미리보기`·`채팅창_프로필 보기` 폴더와 일본어판은 아직 옛 로고라 **안 바꿨다** — 10에 확인 항목으로.

### 2026-12-24 [그 외] — 안내 메시지를 전부 [확인] 팝업으로(토스트 없앰)

`수정사항` 12-23 `<시스템 메세지>` *"팝업창의 확인 메세지 양식 적용"* → 사용자 *"모두 바꾸기"*. 2026-11-28 "알림은 토스트"를 덮는다(공통 규칙 §5 고침).
- **`ConfirmDialog.notice(context, 문구)`** 새로 — 짧은 카드(942×602) · [확인] 하나. 한 번에 하나만 뜨고, 떠 있는 동안 또 부르면 글만 바뀐다(글자 수를 넘긴 채 계속 치면 글자마다 불린다). 짧은 카드도 낱말 중간에서 줄이 안 끊긴다.
- 스낵바 **29곳(25개 파일) 전부** 바꿈 — 다른 세션 화면도 사용자 승인으로 여기서 한 번에. 문구는 그대로. 댓글·신고 창 안에 따로 두던 스낵바 틀은 뺐다.
- 🚨 **함정**: 토스트와 달리 화면 위의 창이라 띄우고 바로 `Navigator.pop()`하면 **안내가 닫히고 화면이 남는다**. 그 자리 셋 — 채팅창 신고·차단(`_leaveWith`: 닫고 나서 목록 위에) · 앨범 등록(`await`한 뒤 닫음).
- 확인: analyze 깨끗 · 테스트 117/117(안내 셋 새로) · 문구 106개 × 한·일을 카드에 넣어 넘침 없음(가장 긴 것만 글이 줄어듦) · 에뮬 댓글 50자 넘김 → 팝업 하나 → [확인] → 쓰던 글·자판 그대로. **에뮬에서 안 본 것**: 채팅창 신고·차단 · 앨범 등록(이 계정에 대화방·사진이 없음, 앞엣것은 같은 방식을 테스트로만) · 실기기.

### 2026-12-24 [그 외] — 임시 가든 매일 자동 채움(18:02) · 드라이브 두 번째 확인

- **자동 채움**(사용자 *"매일 자동으로 채워지게 해줘"*): 정리 배치가 18:00:01이라 **18:02**에 서버 crontab이 `~/moonlight/demo/seed_daily.py`를 돌린다
  (포스트 40 · 한마디 14, DB가 잠깐 내려가 있으면 1분 간격 10번까지). 로그 `~/moonlight/demo/daily.log`. cron과 같은 빈 환경에서 한 번 돌려 확인 — **실제 18:02 첫 실행은 아직 못 봄**.
  · 켜기/끄기: `python deploy/seed_demo.py 54.153.129.174 --daily-on` / `--daily-off`. `tools/demo/seed_*.py`·`people_photos.*`를 고치면 `--daily-on`을 다시.
  · 🚨 가짜 유저라 `server-setup.sh`·`deploy.sh`에는 넣지 않았다 — **정식 서버에는 켜지 말 것**.
  · 글 시각은 영업일 시작(18:00)보다 앞서지 않게 좁힌다 — 막 열린 질문에 "3시간 전" 답이 붙지 않게.
- **드라이브**(오전 확인 뒤 12-24 10:39~10:50에 바뀐 것, 글은 `tools/spec/text/fix_20261212_1224.txt`로 이름 바꿔 저장): 기획서 새 판 없음(그대로 `261215`). `수정사항` 12-23에 세 줄 추가 —
  · `<대화방>` 받은 신청 상세에서 로고 제거 → `/talk` · `<프로필>` 미리보기 기본·상세 로고 변경(일본어 새 그림 521×94 도착) → `/profile`(`/chat`은 따라옴) ·
  · `<시스템 메세지>` *"팝업창의 확인 메세지 양식 적용"* → 그 외. 지금 토스트 29곳을 [확인] 팝업으로 바꾸라는 뜻으로 읽힌다 — 2026-11-28 "알림은 토스트"를 덮는 일이라 **범위를 사용자에게 물음**.

### 2026-12-24 [그 외] — 임시 유저 사진을 실사로 · 포스트 1~9장 · 가든 다시 채움

사용자 *"사진을 다양한 갯수로" · "실제 존재하는 사람과 같은 사진으로" · "가든의 임시데이터를 다시 올려줘 기획자가 볼 수 있게"*.
- **사진**: 실루엣 그림 → **AI가 만든 가상 인물 실사** 249장(50명 — 가든 40 · 대화방·친구 데모 10). 실존 인물 사진은 초상권 때문에 안 쓴다.
  출처 Hugging Face `willalexm/synthetic-identity-faces`(CC BY 4.0, 내려받기 사용자 승인). 같은 사람이 얼굴·프로필·포스트에 이어진다.
  새 도구 `tools/demo/people_photos.py` + 배정표 `.json`(저장소엔 사진을 안 넣는다). 옛 `make_seed_photos.py`는 지웠다.
- **장수**: 40명이 1장(5명)~9장(2명)으로 다 다르다. 3장 이상 27명에게 **앨범 패스**를 줬다 — 무료 회원은 남에게 2장까지만 보여서.
- **가든**: AWS에 영업일 12-23 포스트 40 · 한마디 답 14. 에뮬(루벤스 계정)에서 카드·장수 표시·테두리 확인. DB 키와 서버 파일 대조 빠짐 0.
- 📌 **보는 사람도 그날 사진을 올려야(또는 앨범 패스) 상대의 둘째 장부터 보인다** — 원래 규칙이다. 버그로 오해하지 말 것.
- 🚨 매일 18:00에 지워진다 → 같은 날 오후 **자동 채움**을 걸었다(위 항목). 로컬 DB에는 아직 안 넣었다(꺼져 있었음).

### 2026-12-24 [그 외] — 드라이브 확인: 수정사항 12-21 · 12-23 · 타이틀 화면 새 판

사용자 *"드라이브에 새로운 혹은 수정된 문서나 리소스가 있는지"* — 12-18 01시 뒤로 바뀐 파일 14개(12-23 15:45 한 번에).
- **기획서**: 새 판 없음 — 최신은 그대로 `261215`.
- **수정사항**(같은 구글 문서에 이어 씀, 글은 `tools/spec/text/fix_20261212_1223.txt`로 이름 바꿔 저장):
  - 12-21 `<대화방> <친구>` 빈 목록 안내 글 — 글자 30%↑ · 줄 간격 20%↑ · 좌우 여백 70px → `/talk`(공용 `CellEmpty`) · `/friend`는 따라옴.
  - 12-23 `<타이틀 화면>` 타이틀 화면 수정(자동 로그인 포함) → `/profile`.
- **그래픽** `로그인 화면/타이틀 화면`: 배경 그러데이션 · 로고 한·일 새 그림(크기 바뀜) · 버튼 6장은 바이트까지 그대로 · 좌표 시안 둘 + 참고화면 둘(한글 이름 = 시안이라 안 들임). 자리가 전부 바뀌었다(09 `/profile` 줄에 숫자). 대조 도구: 같음 525 · 🔴 3 · 새 그림 3(전부 있는 그림의 사본).
- 📌 드라이브 `빌드` 폴더에는 지금 `20261218-2.apk` 하나뿐 — 앞의 셋은 누가 지웠다(우리 스크립트는 6개째일 때만 지운다).

### 2026-12-18 [그 외] — 드라이브 빌드 `20261218-2.apk` · 기기별 목 계정이 빠져 있던 것 고침

- 사용자 *"빌드해서 파일 드라이브 빌드폴더에 올려줘"* → 12-17 수정사항 전부 + 상태바 수정까지 든 릴리스(103.3MB, 커밋 `f0f9f43` 앱 코드). 폴더에 지금 4개.
- 🔴 **`publish_build.py`가 `MOCK_LOGIN_PER_DEVICE`를 안 넣고 있었다** — 12-12 사용자 결정(기기별 목 계정)인데 드라이브 빌드 셋(`20261212-1`·`-2`·`20261218-1`)이 다 빠졌다. 같은 버튼을 누른 폰끼리 한 계정이라 한 계정 한 기기 규칙(V37)에 **서로 튕긴다**. 스크립트에 넣고 `-2`로 다시 올림. `20261218-1`은 지우지 않았다(삭제는 6개째일 때만).
- ⚠️ 업데이트 설치는 로그인이 이어지지만, **로그아웃 뒤 다시 로그인하면 새 기기별 계정**이라 가입부터 한다(옛 공용 계정은 서버에 남아 있다).
- 확인: analyze 0 · 시험 103 · 드라이브 파일 = 빌드 결과(바이트) · AWS 주소와 기기 번호 코드가 들어 있음 · 에뮬에 덮어 설치 → 로그인 유지.

### 2026-12-18 [그 외] — 상태바 글자색 기본값: 흰 화면을 닫아도 시계가 검게 남지 않는다

- 원인: 주메뉴 화면(셸)은 상태바 색을 스스로 정하지 않아, 채팅창·Prime 같은 흰 화면이 바꾼 검은 글자가 닫은 뒤에도 남았다.
- `app.dart` 뿌리에 `AnnotatedRegion(DalbittokApp.systemBars)`(밝은 글자 · 투명 바) — `main.dart`가 첫 프레임 전에 쓰는 값과 같은 상수. 안쪽 화면의 것이 이기므로 흰 화면은 그대로다.
- 규칙: **흰·미색 화면은 `AnnotatedRegion(SystemUiOverlayStyle.dark)`만 두면 끝.** `dispose`에서 되돌리지 말 것 — 남아 있는 두 곳(받은 신청 상세 · 프로필 미리보기)은 해가 없어 그대로 뒀다(각 세션이 손댈 때 지우면 된다).
- 확인: 시험 103개(`test/status_bar_test.dart` 새로 — 고치기 전 코드로는 실패함을 확인) · analyze 0 · 에뮬: 채팅창 · Prime 열고 닫기.

### 2026-12-18 [그 외] — 전 세션 작업 뒤 전체 확인 · 기획 확인 목록 한 장으로

사용자: *"모든 세션 한번씩 작업 다 했는데 여기서 다시 전체적으로 확인해줘. 기획확인이 필요한 부분들은 정리해줘."*

- **수정사항 12-17 열네 항목 · 기획서 261215 바뀐 문장 = 다 들어가 있다.** 빠진 것은 [보낸 신청] 목록(없애기로 확정했던 것)과 푸시(코드는 있고 꺼 둠)뿐.
- 자동: analyze 0 · 앱 시험 102 · 서버 시험 통과 · 로컬 8080 검증 스크립트 12종 통과(푸시용 하나는 안 돌림) · ARB 한·일 503키 짝 맞음 · 대조 도구 다름 0(남은 새 그림 셋은 있는 그림의 사본) · AWS jar 00:31 = 마지막 서버 커밋 뒤. 드라이브 12-17 13시 뒤 새 파일 없음.
- 에뮬(로컬 8080, 시험 계정 둘 — 끝나고 지움): 대화 요청 팝업 실제 신청으로(둘이 오면 차례로 · 빈 한마디 · 남녀 얼굴) → N마크 켜짐/꺼짐 → 상세 → 수락 → 채팅창 → 프로필 보기·신고·차단·친구 신청·나가기 팝업 · 친구 수락 팝업 · **신고·차단을 서버로 실제 전송(저장됨, 대화 종료)** · 가든 대화 신청 → 발송 확인 · 한마디 질문 줄바꿈·사진 편집·[사진 등록] 팝업 · 한 계정 한 기기 안내.
- 🔴 **확인된 버그 하나**: 채팅창에서 주메뉴 화면으로 돌아오면 **상태바 시계가 검게 남는다**(가든까지 이어짐) — 그 외 몫 → ✅ 바로 고침(위 기록).
- 안 본 것: 실기기 · 일본어 화면(에뮬은 한국어로만) · 진짜 푸시 알림.
- 기획 확인은 **10 문서 맨 위 "⭐ 지금 물어볼 것"** 한 장으로 모았다.

### 2026-12-18 [서버 연동] — 대화 요청 **푸시**(기획서 261215 4-3) 앱·서버 코드 · V38 — 열쇠만 넣으면 켜진다

사용자: *"세션 작업목록 보고 작업 진행해줘"* — 09 서버 연동 줄의 미반영(그 외 기록 12-17).

- **방법**: 서버 → 구글 **FCM HTTP v1** 직접 호출. 무료이고 iOS도 같은 길이라 기획서 조건(*"무료 API · 추가 비용 발생 시 미적용"*)에 맞는다. AWS SNS는 안 쓴다. firebase-admin SDK도 안 들였다(요청 두 개뿐).
- **언제 보내나**: 앱은 화면을 내려도 소켓을 붙들고 있어서 서버가 "쓰는 중"으로 봤다 → 앱이 소켓 **`APP_STATE{active}`**로 알린다. 소켓이 없거나 · 내려가 있거나 · 프레즌스가 60초 끊겼으면 푸시, 떠 있으면 지금처럼 팝업만. *"사용중 확인 조건 논의 필요"*(기획서)의 지금 답 = **앱이 화면에 떠 있음**.
- **V38** `push_tokens` 계정당 한 줄 — 다른 기기 로그인·같은 폰 계정 교체 때 옛 쪽으로 새지 않는다. 앱이 지워져 죽은 토큰은 FCM이 `UNREGISTERED`를 주면 지운다. 로그아웃은 기기 쪽 토큰을 버린다(로그아웃 뒤엔 서버를 부를 권한이 없어서).
- **누르면**: `ChatRequestPopupHost`가 `pushedChatRequestProvider`의 신청을 팝업으로(꺼져 있던 앱·내려가 있던 앱 모두) + 받은 신청을 다시 읽어 N마크.
- **열쇠 없는 빌드·서버는 푸시만 꺼진다** — `google-services.json`이 있을 때만 gradle 플러그인이 걸리고, 서버는 키 파일이 없으면 로그 한 줄.
- 안드로이드: 알림 채널 `chat_request`(중요도 높음, MainActivity) · 상태바 아이콘 `ic_stat_push`(**임시** 흰 초승달) · 알림 허락은 로그인해 메인에 들어올 때 묻는다(13+, 푸시가 켜진 빌드만).
- 확인: 서버 시험(가짜 FCM) `verify_push_chat_request.py` **17/17** · `FcmClientTest` 3 · 앱 시험 **102/102** · analyze 깨끗 · 디버그·릴리스 APK 빌드 됨 · 설정 파일이 있을 때 gradle 처리도 됨(가짜 파일로 보고 지움) · **에뮬**(8081 + 시험용 DB, 끝나고 지움): 떠 있음 0건 · 내려감 1건 · 다시 올림 0건 · 꺼짐 1건, 팝업·N마크 나옴.
  ⚠️ **진짜 FCM으로 폰에 알림이 뜨는 것은 못 봤다**(열쇠 없음) — 실제 알림 모양·눌러서 들어오기는 열쇠를 넣은 뒤 폰으로 확인할 것.
- 공용 파일: `pubspec.yaml`(firebase_core · firebase_messaging → **완전 재빌드**) · `android/` 설정 · `application.yml` · `app.dart` · `chat_request_popup.dart` · `packet.dart` · 서버 `ChatService`(대화방·채팅창과 공유, 보내는 줄만).
- ⏸ **Firebase 프로젝트는 보류**(사용자 12-18: *"파이어베이스는 일단 놔둬"*) — 푸시는 꺼진 채 둔다. 코드는 그대로 두어도 영향 없음.
- **AWS 배포함**(12-18 00:31, V38 적용) — `/me/push-token` 등록·해제 200, 토큰 없이 401. 로그에 "FCM 키가 없어 푸시를 끈다"(정상).
- 같이 확인: AWS 18시 배치 12-13~17 매일 18:00:01에 돌았다 · DB 백업 매일 04:30 · 디스크 11% · 배포본 = 최신 커밋.

### 2026-12-18 [프로필] — 가입 STEP 1 성별 버튼 그림 넷 교체(수정사항 12-17 `<로그인>`)

그래픽 소스 `로그인 화면/1. 성별 선택 화면`의 `button_male·female_select·unselect.png`(12-15) — 실루엣 → **얼굴 선그림**. 415×458 · 테두리 그대로라 파일만 바꿨다(코드·좌표 변경 없음).
- 기획서 261215는 로그인·프로필 장이 261207(12-12판)과 같다 — 본문 diff로 다시 확인. 대조 도구 🔴 4 → 0.
- 🔗 `PersonPopup`(대화·친구 팝업)의 **사진 없는 남자 얼굴**이 `button_male_unselect.png`를 빌려 써서 함께 바뀐다 — 동그라미로 잘라 합성해 보니 잘리는 곳 없고, 여자 얼굴(`frame_face_area`)과 같은 그림체가 됐다. 선 색만 회색 ↔ 검정으로 다르다.
- **확인**: 에뮬(로컬 8080 시험 빌드, 새 목 계정) 타이틀 → 약관 → STEP 1에서 고르기 전 · 남 · 여 세 상태. 팝업은 합성으로만 봄. 뒤에 AWS 빌드로 다시 깖.

### 2026-12-17 [달빛 한마디] — 기획서 261215 9-1: 등록 사진 [사진 편집] · 질문 낱말 단위 줄바꿈

- **[내 한마디 등록] 사진에 편집 기능**(기획서 261215 9-1 · 수정사항 12-17) — `daily_write_sheet.dart` `_pickImage`: 고르는 창을 프로필·포스트와 같은 `PhotoPickSheet`(제목 "한마디 사진 등록")로 → `PhotoCropScreen.open(confirmLeave: true)` → [완료]면 잘라 낸 PNG를 올린다(`image/png`). 저장 안 하고 나가면 [사진 등록] 팝업 — [네] 등록 · [아니요] 그대로. 공용 편집 화면·팝업은 고치지 않았다.
- 댓글 사진([답글 상세])은 기획서에 편집이 없어 그대로(`PhotoSourceSheet` → 바로 첨부).
- **질문이 낱말 중간에서 끊기지 않는다** — 타이틀·등록 시트·목록 머리의 질문에 `keepKoreanWords`. V14 질문 14개(한 7·일 7)를 앱 글꼴로 재니 타이틀·시트 모두 두 줄 이내.
- 🔴 고치다 나온 것: 흰 편집 화면(상태바 검은 글자)에서 돌아오면 어두운 타이틀·가든까지 **상태바 글자가 검게 남았다** → 타이틀을 `AnnotatedRegion(light)`로 감쌈. ⚠️ [답글 목록]·[답글 상세]는 미색 바탕인데 상태바 글자가 희다(전부터) — 셸에 기본값이 없어 어둡게 바꾸면 가든으로 샌다. 앱 뿌리에 기본 `light`를 두면 한 번에 풀린다(그 외 몫, 제안).
- ✅ **편집 틀은 2:3 그대로**(사용자 결정 2026-12-18). 편집 틀은 2:3인데 보이는 칸은 가로로 넓거나 네모라(등록 칸 486×430 · 목록 312×286 · 상세 1045×1111) **맞춘 사진의 위아래가 잘려 보인다**. 사진을 누르면 전체가 나온다. 알고 정한 것이니 칸 비율에 맞추려 고치지 말 것.
- 확인: `flutter analyze`·`flutter test` 통과 · 에뮬 + **로컬 서버**에서 앨범 → 편집 → 뒤로 → [아니요](안 붙음) / [완료](붙음) → 등록 → 목록에 사진. 시험 답은 지웠다. 카메라 촬영·폰은 안 봤다. 서버 코드 변경 없음.

### 2026-12-17 [대화방] — 기획서 261215 6-2: [받은 신청] 상세를 흰 전체 화면으로

- **화면**(`received_request_screen.dart`, 좌표 `RequestDetailArt`): `<` · 로고 · [프로필] / 사진(이름·나이·나라가 왼쪽 위, `1/9` 오른쪽 위) / **[원문]** · 한마디 / ✕ · 💬. 시안과 겹쳐 재서 버튼 ±1px, 글자 위치 ±2px.
  동작은 그대로 — 번역문이 기본, [원문]으로 바꿔 봄 · 사진 탭/밀기 · 잠긴 장 안내 · 스크롤 없음.
- 낮은 화면은 ① 맨 아래 여백 ② 한마디 아래 빈 자리 ③ 사진 순으로 줄인다. 줄바꿈을 잔뜩 넣은 글은 글자를 줄여 다 담는다.
- **한마디가 비면 [원문]도 없다**(261215부터 빈 신청이 올 수 있음). 같은 나라면 [원문]은 흐리게 — 기획서는 "미노출"이지만 사용자 결정(10-04)을 지켰다.
- **그림**: 새 ✕·💬·[원문]·[프로필](한·일). `<`·로고는 프로필 미리보기 것(SHARED). `frame_chat_photoarea`는 사진 자리 표시(분홍 네모)라 안 들임(SKIP).
  🔗 같은 이름으로 새 그림이 온 셋은 **친구 팝업·프로필 [원문보기]가 옛것을 쓰고 있어** 옛 그림을 `scene_friend/application_received/`로 옮겨 갈랐다 — 친구·프로필 모양은 그대로.
- 상태바: 흰 바탕이라 글자를 어둡게, 목록으로 돌아가면 밝게. [프로필 보기]가 닫히며 밝게 되돌리는 것도 이 화면에서 다시 잡는다.
- ✅ analyze 0 · 시험 98개 통과(`test/received_request_detail_test.dart` 10개 새로 — 낮은 화면 셋 × 한·일) · 대조 도구 대화방 쪽 다름·새 그림 0 · 에뮬(한국어, 로컬 서버)에서 열기 → 잠긴 장 → [새 사진 등록하기] → 프로필 다녀오기 → 거절 → 수락(채팅창) · 친구 요청 팝업은 예전 그대로.
  ⚠️ 일본어는 시험 그림으로만 봤다. 일본어 로고는 흰 글자라 흰 바탕에서 안 보인다(10 §0-4 5번과 같은 그림).
- 서버 변경 없음. 에뮬은 AWS 빌드로 되돌려 놨다. **드라이브 `빌드`에는 안 올렸다** — 사용자 결정으로 보류(12-17).
- 남은 문제(기록만): 일본어 로고 → 10 §0-4 5번 · 흰 화면을 닫고 돌아오면 상태바 시계가 검게 남음 → 09 §0 "그 외" 줄.

### 2026-12-17 [친구] — 기획서 261215 5-1: [친구 신청] · [친구 수락] 팝업 새 모양

- **두 팝업**: `friend_request_dialog.dart`를 공용 `PersonPopup.compose`·`incoming`으로 바꿈. 부르는 쪽 모양은 그대로라
  채팅창 [⋯] › [친구 신청]과 [프로필 보기] › [친구 신청]이 함께 새 모양이 된다.
- 신청은 **한마디를 비워도 보낸다**(시안 "(선택)"). 수락은 [친구 수락]/[거절]이고, **바깥·뒤로 가기로 닫으면 거절이 아니다** —
  신청은 [받은 신청]에 그대로 남는다. 시안의 "메세지"는 "메시지"로 적었다(대화 신청 팝업과 같게).
- **서버 `FriendService`**: 소켓 알림(`FRIEND_REQ_INCOMING`·`FRIEND_STATE`·`ROOM_STATE`)을 **커밋 뒤에** 보낸다.
  저장 전에 보내면 받는 앱이 바로 읽을 때 한마디가 빈칸일 수 있다(`ChatService`와 같은 규칙). 마이그레이션 없음.
- 🔗 **채팅창 파일을 고쳤다**(`chat_screen.dart`, 두 줄): 신청이 오면 상대 정보를 새로 읽고(옛 정보면 한마디가 빈칸),
  수락한 뒤에도 새로 읽는다(프로필을 열어 둔 채 수락하면 [친구 신청] 버튼이 남던 것).
- ✅ analyze 0 · 테스트 88 통과(`test/friend_request_popup_test.dart` 새로) · 로컬 서버 `verify_friend` 26/26 ·
  `verify_talk_room` 23/23 · 알림 직후 읽기 20/20 · 에뮬(한국어)에서 보내기·바깥 닫기·수락을 로컬 서버로 확인.
  일본어는 테스트 화면으로만 봤고, [거절]은 앱에서 눌러 보지 않았다.

### 2026-12-17 [채팅창] — 기획서 261215 5장: [프로필 보기] 긴 버튼 · 신고 · 차단 · 대화방 나가기 팝업
- **신고 팝업**: 흰 카드 942×2237(`PopupFrame`) · 제목 "신고 이유" · 이유 **여섯**(시안 순서) · [신고하기]/[취소]. "기타 + 상세 입력"은 없어졌다.
  안 고르고 누르면 팝업 안 토스트로 "신고 이유를 선택해 주세요". 서버는 사유를 문자열로 받아 **서버 변경 없음** — 새 코드는 01 §1.7.
  시안(2640)보다 낮은 화면은 아래 여백(186)부터 줄이고 모자라면 카드를 통째로 줄인다.
- **차단 · 나가기 팝업**: 공용 `ConfirmDialog`에 **두 문단 모양**(제목 + 본문에 `\n\n` → 카드 942×1169, 왼쪽 맞춤)을 더했다. 지금 이 모양을 쓰는 곳은 이 둘뿐.
  시안의 "더이상"은 띄어 "더 이상"으로 적었다. 나가기의 줄바꿈("대화목록 / 에서")은 시안 그대로.
- **[프로필 보기]**: 그림 글자 버튼 둘 → `button_longframe` + 폰트 글자. 규칙(`profileViewActionOf`)은 그대로 — 대화 중이면 [친구 신청], 아니면 [대화 신청].
  ✅ 시안은 "대화하기"지만 기획서 글대로 **[대화 신청]**으로 정했다(사용자 2026-12-17) — 누르면 바로 대화가 열리는 게 아니라 신청을 보내기 때문.
- 🔗 **함께 바뀌는 화면**: 신고·차단 팝업은 친구 관리 · 포스트 정보도, [프로필 보기]는 여는 곳 모두(받은 신청 · 친구 · 댓글 · 한마디).
- 대조 도구: `채팅창` 하위 폴더 둘을 `KOREAN_DIRS`에 — 채팅창 쪽 다름·새 그림 0.
- ✅ analyze 0 · 테스트 84 통과(`test/report_dialog_test.dart` 새로) · 에뮬 1080×2424에서 ko·ja 모양 확인(위젯만 띄우는 임시 진입점).
  🚧 실제 서버로 신고·차단을 보내 보지는 않았다(공용 테스트 데이터라서 — 전송은 가짜로 테스트). 실기기 확인도 아직.

### 2026-12-17 [가든] — 기획서 261215 4-3: 대화 신청 팝업 셋 · 하루 무료 3회

- **[대화 신청]** `PersonPopup.compose`로. 시안이 "(선택)"이라 **한마디를 비워도 보낸다**(서버 `@NotBlank` 뺌, 빈 글자로 저장). 시안 글 "메세지"는 "메시지"로 바로잡음. 남은 무료 횟수는 새 시안에 없어 **화면에서 뺐다**.
- **[발송 확인]** 12-07의 토스트를 팝업으로(261215가 시안까지 줌, 카드 높이 695).
- **[대화 요청 수락]** `lib/app/chat_request_popup.dart` — `CHAT_REQ_INCOMING` → 받은 신청 목록에서 그 id를 찾아 띄움. [대화 수락] = 바로 채팅창 · [나가기]·바깥 = 창만 닫음(거절 아님).
  - "사용 중" 조건은 기획서에 *논의 필요* → 우선 **앱이 화면에 떠 있으면 어디서든**(채팅창 포함). 다른 팝업·시트를 쓰는 중이면 닫힌 뒤(`lib/app/open_popups.dart`가 셈), 여럿이면 마지막 하나만.
- **하루 무료 3회**(yml · `ChatService` 기본값). 다 썼으면 팝업을 열기 전에 [MSG NUM2] 토스트. 횟수는 누를 때마다 새로 묻는다(들고 있으면 18시에 다시 채워진 걸 모른다).
- 신청 흐름이 세 벌이던 것을 `runChatRequestFlow` 하나로([포스트 정보]·[프로필 보기]도).
- 서버: `CHAT_REQ_INCOMING`을 **커밋 뒤에** 보냄 — 전에는 받자마자 목록을 읽으면 아직 없을 수 있었다. 받은 신청에 `partnerGender`·`partnerRegion` 추가. 마이그레이션 없음.
- 🐞 공용 `person_popup.dart` 고침: 글자 크기를 잴 때 앱 글꼴·자간을 빼고 재서 "수락하시겠어…"로 잘렸다(에뮬에서 발견 → 시험 추가).
- 확인: analyze 0 · 앱 시험 76개(새 8) · 서버 시험 통과 · 로컬 8081에서 `verify_chat_request_free` 20/20 · `verify_talk_room` 23/23 · `verify_moderation` 22/22 · 에뮬(한·일): 빈 한마디 보내기 → 발송 확인 → 기다리던 요청 팝업 → 수락 → 채팅창, 채팅 중 팝업, 소진 토스트.
- ⚠️ 에뮬에서 안 본 것: [프로필 보기]·[포스트 정보]·댓글 `⋯`에서 시작하는 신청(같은 함수를 부른다). 📌 [포스트 정보]를 여는 `showPostInfo`는 지금 부르는 곳이 없다.

### 2026-12-17 [그 외] — 얼굴+메시지 팝업 공용 틀(`PersonPopup`) · 주메뉴 [대화방] N마크

사용자 "먼저 만들기" — 여러 세션이 같이 쓸 것부터.

- **`shared/widgets/popup_parts.dart`**: `ConfirmDialog` 안에 있던 카드·버튼을 꺼냄 — `PopupFrame(height)`(어떤 높이든, 모서리 안 찌그러짐) · `PopupButton.black/.white` · `PopupColors`. `ConfirmDialog` 모양·동작은 그대로(기존 시험 10개 통과).
- **`shared/widgets/person_popup.dart`**: 친구 신청·수락 · 대화 신청·요청 수락 네 시안의 공용 틀(942×1892). `compose` → 쓴 글/`null`, `incoming` → `true`/`false`/**바깥은 `null`**. 시안과 겹쳐 재서 버튼·칸·글 세로 자리 ±4px. 가로는 다른 팝업처럼 화면 가운데(시안은 10px 오른쪽).
- 판단: `100` = **남은** 글자 수 · 긴 받은 글은 글자를 줄여 칸에 다 담음(스크롤 없음) · 쓰는 칸은 두 줄 보이고 칸 안에서만 올라감 · 자판이 올라오면 검은 버튼이 보일 만큼 카드를 올림 · 사진 없는 남자는 STEP 1 남자 버튼 그림을 동그랗게.
- **`core/util/korean_wrap.dart`** `keepKoreanWords`: 한글이 낱말 중간에서 줄바꿈되지 않게(한마디 「노 / 래가」와 같은 문제).
- **N마크** `app/chat_request_mark.dart`: 받은 신청 중 대화방에서 안 본 것이 있으면 켜짐 → 대화방 탭에 들어가면 꺼짐. 본 신청 id는 기기에 저장(껐다 켜도 안 되살아남), 앱이 꺼진 사이 온 신청은 다음에 켤 때 켜짐. 셀의 N(`viewed`, 열어 봐야 꺼짐)과는 따로.
- 대조 도구: 새 팝업 폴더 여덟 + 겹치는 그림 셋 짝 추가 → 새 그림 56 → 36.
- 확인: analyze 0 · 시험 **68개** 통과(새 11) · 에뮬(AWS)에서 켜지고 대화방 탭까지 오류 없음. ⚠️ **팝업은 아직 어느 화면에도 안 붙였다**(`/garden`·`/friend` 몫) · N마크는 실제 신청으로는 아직 안 봄.
- 시안 겹쳐 보기: `POPUP_SHOT=<폴더> POPUP_FONT=<NotoSansKR.ttf> flutter test --update-goldens test/person_popup_test.dart`.

### 2026-12-17 [그 외] — 드라이브 확인: 기획서 **261215** · 수정사항 12-17 · 그래픽(12-15~17) → 세션별 기록(코드 변경 없음)

- **기획서** `달빛톡 기획서_261215.docx`(12-17 12:46). 261207(12-12판)과 본문 비교: **4-3 대화 신청**(무료 2→3회 · 발송 확인 팝업 · 수신 알림 팝업 · 대화방 N마크 · 푸시) · **6-2 받은 신청**([원문보기] → [원문], 거절 1일 문구가 4-3에서 옮겨 옴) · **9-1 한마디 사진 편집**. 그림 교체 넷(4-3 · 5 · 5-1 · 6-2 근처).
- **수정사항**: 새 파일이 아니라 **`20261212` 문서 아래에 "2026년 12월 17일"이 덧붙었다** — 같은 이름도 다시 내려받아 비교할 것. 12-12 항목은 그대로.
- **그래픽**: 대조 도구 같음 469 · 다름 7(성별 버튼 넷 · 받은 신청 수락/거절/원문) · 공용 그림 다름 0 · 새 그림 56(대부분 이미 있는 그림의 사본). `팝업창`에 새 폴더 여덟, `채팅창`이 두 폴더로 나뉨.
- 진짜 새 그림: `button_longframe` · `button_chatprofile_kr/jp` · `button_view trans_jp` · `frame_chat_photoarea` · `frame_face_area` · `button_friend_message`(뒤 둘은 네 팝업 폴더에 같은 파일).
- ❓ 기획 확인 셋: ① 채팅창 프로필 보기 버튼 — 시안 [대화하기] ↔ 기획서 글 [친구 신청] ② 수신 팝업을 띄우는 "앱 사용 중" 조건(기획서에 *논의 필요*) ③ 기획서에 [보낸 신청] 목록이 남아 있다 — 탭은 없애기로 확정했었다(12 A4).
- 09 §0 열 줄 중 포스트·상점을 뺀 여덟 줄(그 외 포함)에 미반영으로 기록.

### 2026-12-12 [달빛 한마디] — 수정사항 20261212 한마디 몫: 글자 키우기 셋 · 질문 언어를 화면 언어 규칙에 맞춤

수정사항 문서(`tools/spec/text/fix_20261212.txt`) `<달빛 한마디>` 세 줄. 사용자 "세션의 작업목록을 보고 작업 진행해줘".

- **읽은 방식**: "시작하자마자 나오는 오늘의 질문" = 타이틀 카드의 질문 · "그 다음 뎁스" = [참여하기]로 올라오는 **[내 한마디 등록] 시트** · "그 안에 유저가 입력하는 답변" = 그 시트의 글칸. [답글 목록]·[답글 상세]는 손대지 않았다(다르게 읽은 거면 기획 확인).
- 타이틀 질문 **46 → 60**(30%↑) — 세 줄도 점선 칸(230)에 들게 줄 간격 1.4 → 1.25(`daily_intro_screen.dart`).
- 등록 시트 질문 **46 → 60**(줄 간격 1.35 → 1.3) · 글자 수 `0 / 200` **30 → 39** — 시트에서 폰트로 그리는 글은 이 둘뿐(나머지는 그림에 구워짐)(`daily_write_sheet.dart`).
- 등록 시트 답변 글 **38 → 53**(40%↑), 안내 글(hint)도 같은 크기.
- 09 줄의 옛 미반영(프로필 세션 기록 11-21): 질문 언어 `daily_api.dart`가 *"일본어 아니면 한국어"* 였다 → 화면 언어(`app.dart`)와 같게 **"한국어 아니면 일본어"**. 한·일 기기는 그대로, 영어 등 기기만 질문이 일본어로.
- 확인: `flutter analyze` 문제 없음 · 에뮬(Pixel_10, **AWS 서버** 빌드)에서 타이틀 질문 두 줄(카드 안) · 등록 시트 질문 두 줄(잠금 안내와 안 겹침) · 글칸 글자 큼. 시트는 ✕로 닫아 **등록하지 않았다**(AWS는 함께 쓰는 데이터). ⚠️ 질문이 세 줄이면 등록 시트에서 잠금 안내에 닿을 수 있다(전에도 그랬다) — 지금 질문들은 두 줄. 한국어 줄바꿈이 낱말 가운데서 끊긴다(`노/래가`) — Flutter 기본, 전과 같다.

### 2026-12-12 [그 외] — 수정사항 20261212 반영본 빌드 `20261212-2.apk`(드라이브 `빌드`)

사용자 "끝나면 빌드" — 한마디 세션 커밋(0dd1905)까지 받은 뒤.

- 들어간 것: 그 외 90b7638(백키 종료 팝업 · 프로필 탭 주메뉴 숨김) · 프로필 34da1d5 · 포스트 b67007d · 한마디 0dd1905. 서버 변경 없음 → AWS 재배포 불필요.
- `flutter analyze` 문제 없음 · `flutter test` 57개 통과 → `publish_build.py` → **`20261212-2.apk`(103.0MB)**, 드라이브와 바이트 같음 · 안에 AWS 주소. 폴더 지금 2개.
- 그 릴리스를 에뮬(AWS)에 깔아 확인: 포스트 · 가든 백키 팝업 · 프로필 · 한마디 타이틀 질문 60(커짐).
- ⚠️ 한마디 타이틀 질문이 커지면서 **낱말 중간에서 줄이 바뀐다**(「요즘 자꾸 듣게 되는 노 / 래가 있나요?」) — 09 한마디 줄에 기록.

### 2026-12-12 [그 외] — 수정사항 20261212 그 외 몫: 백키 종료 확인 팝업 · 프로필 탭 주메뉴 숨김

수정사항 문서(`tools/spec/text/fix_20261212.txt`) 그 외 몫 둘. 사용자 "네, 진행해 줘".

- **백키 = 종료 확인**: 주메뉴 화면(포스트·가든·대화방·친구)에서 백키 → `ConfirmDialog.show` *"종료하시겠습니까?"*(일 「終了しますか？」, ARB `appExitConfirm`) → [네]면 `SystemNavigator.pop()`, [아니요]·바깥 누름이면 그대로. `MainShell`을 `PopScope(canPop: false)`로 감쌌다. 위에 다른 화면·팝업이 떠 있으면 그쪽이 먼저 닫히므로 이 팝업은 주메뉴 화면에서만 뜬다. 팝업이 떠 있는 동안 백키가 또 들어와도 겹치지 않게 막음.
- **프로필 탭 = 주메뉴가 사라지는 깊이**: 프로필 탭이면 `bottomNavigationBar`를 없애고 몸통 `SafeArea`가 아래 여백을 맡는다. 백키 → **바로 전 주메뉴 탭**.
- **돌아갈 탭** `previousTabProvider`(main_shell.dart): 셸이 탭이 프로필로 바뀔 때 직전 탭을 적어 둔다(기본 포스트). 프로필 화면의 `<`(`_back()` — 지금은 늘 포스트)는 **프로필 세션 몫**이라 고치지 않았다 → 09 프로필 줄에 쓰는 법을 적음.
- 판단: [네]/[아니요] 두 버튼 기본 양식(문서 "확인 혹은 네" — 공용 팝업 기본 버튼 이름 [네]). 문구 끝 물음표 그대로.
- 확인: `flutter analyze` 문제 없음 · `flutter test` 57개 통과. ⚠️ 커밋 때는 기기가 없었다 → 같은 날 밤 에뮬(AWS 서버)에서 확인: 가든 백키 → 팝업 · [아니요]면 그대로 · 프로필 탭 주메뉴 없음 · 백키 → 가든 · `<`(프로필 세션 34da1d5) → 친구 · 포스트 빈 칸(b67007d) 2/9. ⏳ 한마디 몫 글자 키우기는 아직 커밋 없음.

### 2026-12-12 [그 외] — 빌드는 드라이브 `빌드` 폴더로(최대 5개) · 기획 ↔ 빌드 ↔ 수정사항 순서 기록

사용자: *"빌드하고 나면 빌드 폴더에 올려 구글 드라이브에 자동으로 들어가게. 최대 5개 — 6개가 되는 순간 가장 오래된 것 하나를 지워."* · *"수정사항은, 기획·리소스 폴더를 보고 빌드를 만들면 기획자가 그 빌드를 보고 수정사항을 쓰고, 다시 수정하고 빌드하는 것."*

- `tools/build/publish_build.py`: 빌드(`--release --dart-define=USE_MOCK_LOGIN=true`, 주소는 기본 AWS) → `YYYYMMDD-N.apk`(한국 날짜, 그날 N번째)로 `.part`에 복사 후 이름 바꿈 → 이름순으로 5개 넘는 만큼 오래된 것 삭제. 바로 앞 빌드와 같으면 안 올림. `--no-build` · `--dry-run` · `MOONLIGHT_BUILD_DIR`.
- 시험: 드라이브 폴더에 `--dry-run` → "20261212-1과 같다 — 올리지 않음"(13:15 빌드 그대로라 맞다). 가짜 폴더(5개 + 다른 파일 하나)로 실제 실행 → `-2` 올리고 가장 오래된 `20261209-1` 지움 · 다른 파일은 그대로 · 같은 APK 다시 → 안 올림.
- 공통 규칙 §3에 일하는 순서, §5에 빌드 올리기 · tools/README · 09 그 외 줄.

### 2026-12-12 [그 외] — 드라이브 새 폴더 `빌드` · `수정사항` 확인 → 수정 요청 여섯 가지를 각 세션 줄에

- `빌드/20261212-1.apk` = 13:15에 만든 AWS 빌드와 바이트까지 같다(사용자가 올림).
- `수정사항/20261212`(구글 문서) — PC 드라이브에선 `.gdoc` 링크 파일이라 못 읽어 브라우저로 폴더를 열어 문서 ID를 얻고 txt로 받았다(`tools/spec/text/fix_20261212.txt`).
- 내용: 첫 가입·프로필 자기소개 입력 글자 30%↑ · 포스트 메인 빈 칸에서 바로 사진 넣기 + 빈 칸 안내 문구(기획 확인 필요) · 앨범 길게 눌러 옮기기(이미 있음) · 달빛 한마디 질문 30%↑·다음 깊이 30%↑·답변 40%↑ · **프로필 화면은 주메뉴 없이 전체 화면, 백키 = 전에 있던 탭** · 미리보기 자기소개 20%↑·줄 간격 10%↑ · **주메뉴 화면 백키 = "종료하시겠습니까?" 확인 팝업**.
- 지금 코드: 셸(`main_shell.dart`)은 다섯 탭을 `IndexedStack` + 주메뉴로 두고 백키 처리가 없다 → 주메뉴 화면에서 백키 = 곧바로 앱 종료. 프로필 `<`는 늘 포스트 탭.
- 기록: 09 프로필 · 포스트 · 한마디 · 그 외 줄. 공통 규칙 §3에 두 폴더와 구글 문서 읽는 법.

### 2026-12-12 [그 외] — 타이틀 배경 세 번째 판(13:03) 확인 → 프로필 줄에 기록

- 드라이브 12-12 11:00 뒤로 바뀐 건 `로그인 화면/타이틀 화면/back_main_login.png` 하나(13:03, 2,693,656바이트). 버튼·로고·시안 파일은 그대로.
- 앞 두 판과 달리 **구도 변경**: 대각선 띠 없음 · 위아래 장면이 보랏빛 그라데이션으로 이어짐 · 남자 옷이 재킷, 더 크고 위쪽. 저장소 판과 픽셀 53%가 크게 다르다.
- 옛 좌표로 로고·버튼 합성: 버튼은 이음 부분에 맞다. 로고 일부가 남자의 밝은 스웨터 위 — 대비가 약해질 수 있어 실제 화면 확인 필요. 09 프로필 줄에 미반영으로.

### 2026-12-12 [그 외] — 세션 작업 전체 확인(한 계정 한 기기 · 무료도 9장 · 타이틀 배경 12-12 판)

- 커밋 넷(88f94e1 V37 · 7d6fb46 서버 · af522d1 앱 · 8b30e0b 포스트) — 12-12 기록 세 가지가 모두 반영됐다. 앱 분석 깨끗 · 시험 57 통과 · 서버 시험 통과 · 그래픽 대조 바뀐 것 0 · 드라이브는 11:00 뒤로 바뀐 것 없음.
- **AWS 배포 확인**: 서버의 `app.jar`(12:38)가 이 PC에서 빌드한 jar와 sha256까지 같다 = 마지막 서버 커밋(8b30e0b 12:37) 포함 · Flyway `Current version 37` · 컨테이너 넷 Up.
- 📌 로컬 8080·8081 동시 시험 때 한 계정 한 기기 판정이 엇갈릴 수 있다(세션을 서버 메모리에 둠) → 09 서버 연동 줄. 앨범 패스 혜택 문구가 "9장 업로드"라 무료와 겹치는 건 포스트 세션이 상점 줄에 이미 적었다.

### 2026-12-12 [포스트] — 수정사항 20261212: 포스트 메인 카드의 **빈 칸에서 바로 사진 넣기**

사용자: *"세션 작업목록에 뭔가 추가되었을거야. 읽고 작업해줘."* — 09 포스트 줄의 `수정사항/20261212`(원문 `tools/spec/text/fix_20261212.txt` <포스트> 네 줄).

- ① 앨범 관리창 = 9칸을 한꺼번에 고치는 창 → 지금과 같다(12-10) · ④ 앨범에서 길게 눌러 자리 옮기기 → 12-10에 있음(에뮬에서 끌어 옮기기 확인함)
- ② **메인 카드에서 등록한 사진 뒤에 빈 칸 하나**(`home_screen.dart` `_PostPhotoCardState`): 좌우 탭으로 넘기다 마지막 사진 다음에 「n+1/9」 빈 칸 → 누르면 [사진 선택] → [사진 편집] → [완료] = 그 칸에 등록, 카드는 그 칸(새 사진)에 머문다. 빈 칸에서 왼쪽 30%는 앞 사진으로. 빈 칸에는 TOP·X·잠금이 안 붙고 장수만 보인다. 9장이 차면 빈 칸이 없다.
  - 빈 칸을 **하나만** 보이는 까닭: 새 사진은 맨 뒤에 붙으므로 빈 칸을 여럿 보이면 고른 칸과 들어가는 칸이 달라진다.
  - 사진이 없을 때도 카드 어디를 눌러도 바로 사진 넣기(예전엔 [촬영]만).
- ③ 빈 칸의 흰 안내 문구 → **기획 확인 대기**(문서에 "기획 확인 필요"). 지금은 빈 상태 그림(`PostArt.emptyBackground`)에 든 문구 「오늘의 포스트를 시작하려면 사진을 등록해 주세요」가 그대로 보인다 — 둘째 칸부터는 "시작하려면"이 어색하다.
- 확인(로컬 8081 시험 빌드 → 끝나고 AWS 빌드로 다시 깖): 2장 계정 1/9 → 2/9 → 「3/9」 빈 칸 → 눌러 갤러리 사진 → 편집 → [완료] → 3/9에 새 사진(무료라 자물쇠) · 왼쪽 탭으로 2/9 · 사진 0장 카드 탭 → 추가 창. `flutter analyze` 0. 시험 사진·파일은 지움.
- 서버는 안 바뀜 → AWS 배포 없음.

### 2026-12-12 [포스트] — 기획서 261207(12-12 다시 저장) 3-1: **무료도 9장까지 등록** · 다른 건 남에게 보이는 장수뿐

사용자: *"세션작업에 추가된게 있어 확인하고 작업해줘."* — 09 포스트 줄의 "261207 다시 저장 3-1 — 미반영". 3장 diff는 이 세 줄뿐: *"무료 최대 2장, 유료 최대 9장까지 **상대방에게 노출** 가능 · 무료 또는 유료 모두 최대 9장까지 포스트 사진 앨범 등록 및 편집 가능 · 무료와 유료의 차이는 상대방에 노출되는 사진의 수만 다름"*(원문 "무료 또는 무료"는 "무료 또는 유료"의 오타로 읽음).

- **서버**: 등록 한도 = `max-photos-pass`(9) **모두 같게** — `POST /posts/photos` · `PUT /posts/album`. 남에게 보이는 장수는 그대로(`PostPhotoVisibility`: 무료 앞 두 칸 · 유료 전부). `GET /posts/me`에 `publicPhotos`(무료 2 · 유료 9), `maxPhotos`는 이제 9. 설정 키는 그대로 두고 뜻만 적음(`application.yml` 주석: `max-photos-free` = 무료가 남에게 보이는 장수). 마이그레이션 없음.
- **앱**: `MyPost.publicPhotos`·`isFree` · 앨범 자물쇠 = `publicPhotos`번째 칸부터(예전엔 "한도를 넘으면") · 교체 횟수 문구는 `isFree`로 고름. 메인 카드 장수 표기는 무료도 「1/9」.
- **확인**(로컬 8081): `verify_post_album.py` **무료 9장 등록·10장 409(field 9)·[촬영] 10번째 409·잠긴 사진 맨 앞으로** 등으로 고쳐 32/32 · `verify_post_lock.py` `maxPhotos 9 · publicPhotos 2`로 고쳐 16/16 · `verify_post_comment_own` 5/5 · 에뮬(8081 시험 빌드): 무료 계정 3장 → 앨범 「3/9」 · 3번 칸 자물쇠 → `+`로 4번째 추가·등록 → 3·4번 칸 자물쇠. 시험 데이터 지우고 AWS 빌드로 다시 깖.
- 🔎 상점의 앨범 패스 혜택 문구(*"포스트 사진 최대 9장 업로드"*)는 기획서 8장 그대로라 손대지 않음 — 지금은 무료도 9장 업로드라 뜻이 겹친다(09 상점 줄에 기록).
- AWS 배포: 아래 커밋 뒤 `deploy/deploy.sh`.

### 2026-12-12 [프로필] — 수정사항 20261212 프로필 몫: 자기소개 글자 · 미리보기 글자 · 프로필 `<` = 바로 전 탭

드라이브 `수정사항/20261212`(원문 `tools/spec/text/fix_20261212.txt`) 중 프로필 셋. 셸 쪽(주메뉴 숨김 · 백키)은 그 외가 먼저 함.
- **자기소개 입력 글자 30%↑** — STEP 6 입력칸 글 42 → `42 * 1.3`(프로필 [자기 소개] 편집도 같은 화면이라 함께). 📌 **쓰는 글만** 키웠다 — 빈칸일 때 보이는 안내 제목·예시는 시안 크기 그대로(문서가 "입력 시 폰트"라서). 상자는 글이 늘면 커지는 그대로.
- **미리보기 자기소개 글자 20%↑ · 줄 간격 10%↑** — 48 · 1.19 → `48 * 1.2` · `1.19 * 1.1`. 남의 [프로필 보기]도 같은 위젯이라 함께 바뀐다.
- **프로필 `<` = 바로 전 주메뉴 탭**(`previousTabProvider`, 예전엔 늘 포스트) — 백키와 같다.
- **주메뉴가 빠진 높이**: 줄 목록은 스크롤이라 늘어난 만큼 아래가 넓어질 뿐 고칠 배치는 없었다. 다만 셸의 `SafeArea`가 제스처 막대 자리를 비워 **검은 띠**가 보여서, 머리를 상태바 뒤로 끌어올린 것처럼 **흰 판을 화면 맨 아래까지** 이어 칠함(그 자리 제스처 막대는 어두운 색).
- **확인**: analyze 깨끗 · 테스트 57/57 · 에뮬(로컬 8080 시험 빌드, 목 애플 "나무"): 대화방 → 프로필 → `<` = 대화방 · 가든 → 프로필 → 백키 = 가든 · 프로필 아래 흰 판 끝까지 · 자기소개 편집 글자 커짐 · 미리보기 소개 커짐. 줄 간격은 소개가 한 줄이라 눈으로는 못 봄(코드만). 뒤에 AWS 빌드로 다시 깖.

### 2026-12-12 [프로필] — 타이틀 배경 세 번째 판(12-12 13:03, 구도 변경)

그 외 기록(09 프로필 줄). `back_main_login.png` 3.7 → 2.7MB, 1080×2640 그대로 — **대각선 보라 띠가 없어지고** 위(지하철 남자, 재킷 · 더 크게)와 아래(이자카야 여자)가 보랏빛으로 부드럽게 이어진다. 좌표 시안은 새로 오지 않아 **좌표 그대로** 갈아끼움(코드 변경 없음).
- 옛 좌표로 한·일 모두 얹어 확대해 봄: 버튼 셋은 보라 이음에 앉고 Google 버튼 아랫변(1703)은 여자 머리 바로 위 — 안 겹친다. 자동 로그인 로고(1297/1323)는 보라 이음 한가운데라 잘 보인다.
- 📌 [로그인 선택] 로고(796)는 남자 가슴께라 「달빛」·「月あかり」 아랫부분이 **밝은 스웨터 위의 흰 글자**가 된다 — 로고 그림의 옅은 그림자로 읽히긴 한다. 그래픽이 로고 자리를 바꾸면 `TitleArt.titleTopLogin` 한 줄.
- 대조 도구 바뀐 것 0. 앱 화면으로는 안 봄(에뮬 꺼짐) — 판이 `cover`로 시안 좌표를 그대로 옮기는 것은 12-12 둘째 판 때 에뮬로 확인했다.

### 2026-12-12 [프로필] — **한 계정 한 기기** 앱 쪽(밀려난 기기에 팝업 → 타이틀) · 타이틀 배경 12-12 판

09 프로필 줄 "그 외 기록 12-12 — 미반영 둘"(사용자 "프로필 쪽에 세션작업 추가되었는데 확인하고 진행").

**1. 한 계정 한 기기**(기획서 261207 2-2 재저장분 — *"동일 계정으로 다른 기기 … 기존 로그인 세션을 종료"* · *"다른 기기에서 로그인하여 접속이 종료되었습니다"* 팝업을 종료되는 기기에). 서버는 `/server`가 끝냄(V37, 01 §1.1).
- 새 `core/network/session_events.dart`(`SessionEvents.replaced` 스트림 · `sessionEventsProvider`) — 네트워크 층이 알리고 `SessionController`가 듣는다.
- `DioClient`: 401이고 `code == SESSION_REPLACED`면 **갱신·재시도 안 함** → 토큰 지우고 알림. `/auth/refresh`가 같은 401을 줘도 같다(소켓 AUTH_FAIL 복구 길).
- `SocketClient`: `SESSION_REPLACED` 패킷 · `AUTH_FAIL{code:SESSION_REPLACED}` · close **4001** → 재연결 없이 끊고 알림(`Op.sessionReplaced` 추가).
- `SessionController._onReplaced`: 소켓 끊기 · 토큰 지우기 · `unauthenticated` + `error = sessionReplacedError`. **이미 로그아웃 상태면 무시**(여러 요청이 한꺼번에 알려 와도 한 번). 앱 시작 `/me`가 이 코드면 같은 길.
- `LoginScreen`(ConsumerStatefulWidget으로): 밀려나 **새로 그려질 때** 세션에 담긴 사유를 보고 `ConfirmDialog.alert`(제목 없는 [확인] 짧은 카드) → `clearError()`로 한 번만.
- 문구 `loginSessionReplaced` — 기획서 그대로 **"다른 기기에서 로그인하여\n접속이 종료되었습니다"**(카드 폭에서 "접/속"으로 끊겨 줄바꿈을 넣음) · 일 「別の端末でログインしたため、\n接続が終了しました」(기획서에 일본어가 없어 지음). `errorMessage`에도 `SESSION_REPLACED` 매핑(l10n 테스트가 잡아 줌).
- 일반 401(`UNAUTHORIZED` · sid 없는 옛 토큰)은 예전대로 팝업 없이 타이틀.
- 시험 `test/session_replaced_test.dart`: 401 SESSION_REPLACED → 요청 한 번뿐(재시도 없음) · 토큰 둘 다 지움 · 알림 1회.
- 확인: 로컬 DB·8080(꺼져 있어서 띄움, Flyway **V37** 적용) · curl로 옛 토큰 `/me`·`/auth/refresh` 둘 다 401 `SESSION_REPLACED` · **에뮬(로컬 시험 빌드)**: '나무'로 로그인 → curl로 같은 계정 로그인 → **곧바로**(소켓) 타이틀 + 팝업 · [확인] 뒤 다시 안 뜸 · 앱을 끈 사이 밀려난 경우 **다음 실행에**(REST) 같은 팝업. 끝나고 에뮬엔 AWS 빌드를 다시 깜.

**2. 타이틀 배경** `back_main_login.png` 12-12 07:00 판(4.0 → 3.7MB, 같은 일러스트를 다시 그림)으로 교체 — 한·일 로고·버튼 셋·자동 로그인 로고를 얹어 보니 자리 그대로(합성 + 에뮬 화면). 코드 변경 없음.

analyze 깨끗 · test **57/57**.

### 2026-12-12 [그 외] — 빌드는 전부 AWS 테스트 서버로(사용자 결정) · 서버 상태 확인 · 드라이브 대조

사용자: *"서버를 붙였다. 확인해서 기록해 주고, 앞으로 테스트는 로컬에서 할지언정 빌드는 전부 저 서버에 붙여야 한다. 서버 쪽 작업은 무조건 이번에 새로 붙인 AWS에 연결해야 한다."*

- AWS 확인: `https://54-153-129-174.sslip.io` — `POST /auth/social` 400 · `GET /feed` 401(인증 필요 = 살아 있음) · http → https 308 · `/ws` 101. 컨테이너 넷(app · db healthy · redis · caddy) Up · 메모리 1.9GB 중 여유 약 870MB. 배포된 `app.jar` 12-12 10:24 — 서버 코드 마지막 커밋(922b101, 10:11)보다 뒤라 **최신**. 데이터를 바꾸는 호출은 안 했다.
- **`AppConfig.apiBaseUrl` 기본값 `http://10.0.2.2:8080` → `https://54-153-129-174.sslip.io`** — `--dart-define`을 잊어도 AWS로 간다. 로컬 시험 때만 주소를 넣는다.
- 같이 고침: `home_screen.dart` `_absolute()`가 기본 주소를 **따로 박아 두고 있었다** → `AppConfig.apiBaseUrl`(포스트 파일 — 09 포스트 줄에 기록). 그대로 두었으면 기본 빌드에서 포스트 사진만 에뮬 주소로 가 깨졌다.
- 드라이브(12-10 10:30 이후): **`달빛톡 기획서_261207.docx`가 같은 이름으로 다시 저장**(12-12 10:59, +675바이트) — 본문 diff 여섯 줄: 2장 **한 계정 한 기기**(다른 기기 로그인 → 옛 기기 종료 + 팝업 *"다른 기기에서 로그인하여 접속이 종료되었습니다"*) · 3-1 **무료도 9장 등록, 차이는 남에게 보이는 장수뿐**(지금은 무료 2장까지만 올라간다). 그래픽은 `로그인 화면/타이틀 화면/back_main_login.png` 한 장이 **또** 바뀜(12-12 07:00, 3.7MB — 같은 일러스트를 다시 그림, 인물·띠가 조금 이동). 다른 폴더는 그대로. 텍스트 `tools/spec/text/261207_1212.txt`. 09 포스트 · 프로필 · 서버 연동 줄에 미반영으로 기록.
- 공통 규칙 §5 맨 위에 규칙(빌드 = AWS · 릴리스 APK는 `USE_MOCK_LOGIN=true` · 로컬은 시험만 · 서버 바꾸면 `deploy/deploy.sh` · AWS DB는 함께 쓰는 데이터) · §4-5에 한 줄 · 09 머리 실기기 줄 · 함정 #29.

### 2026-12-12 [서버 연동] — 18시 배치를 **18:00:01**로 · **한 계정 한 기기**(V37) 서버 쪽

- **18시 배치**(사용자: *"18시마다 동작하는 것들이 지금도 동작하나? 매 18시 정각마다"*): AWS 서버에서도 켜져 있었다(`@EnableScheduling` 무조건 · cron `zone=Asia/Seoul`) — 다만 18:05 정리 · 18:10 신청 만료 · 18:20 메시지 보관이었고, 서버를 10:25에 띄워 아직 한 번도 안 돌았다.
  → **셋 다 `1 0 18 * * *`(18:00:01)**. 00초가 아닌 건 경계 판정이 `시각 < 18시면 전날`이라 밀리초 일찍 깨면 **옛 날짜로 정리**(방금 끝난 영업일을 못 지움)하기 때문. 스케줄러 스레드가 하나(Spring 기본)라 같은 시각이어도 차례로 돌고, 셋은 서로 의존하지 않는다(순서 있는 메시지→빈 방은 한 메서드 안). `message-retention-cron`도 yml에 꺼내 적었다. 05·02 문서 시각 고침. ⚠️ 남의 파일(`tools/README.md`·`seed_*.py`·`/word` 스킬)의 "18:05"는 그대로 — 09 줄에 기록.
- **한 계정 한 기기**(그 외 세션이 기록한 기획서 261207 12-12 재저장 2-2 — *"동일 계정으로 다른 기기에서 로그인하면 기존 세션 종료 · 종료되는 기기에 팝업"*. 사용자가 앞서 "추후 기획에 추가될 것"이라 한 그것):
  - **V37** `users.login_session_id`(번호부터 커밋·푸시). 로그인마다 `LoginSessionService.startNewSession` → 새 UUID를 DB·메모리에 + JWT `sid`. `JwtAuthInterceptor`·`/auth/refresh`·소켓 `AUTH`가 `check(userId, sid)`.
  - 옛 기기: 새 로그인 순간 소켓에 `SESSION_REPLACED` 패킷 → **close 4001** · 이후 REST/갱신 **401 `SESSION_REPLACED`** · 소켓 재인증 `AUTH_FAIL{code:SESSION_REPLACED}`. sid 없는 옛 토큰은 일반 401 `UNAUTHORIZED`.
  - 지금 세션은 메모리 캐시(요청마다 DB 안 읽음, 없으면 DB) — 서버 한 대 전제, 여러 대면 Redis로. 끄기 `app.auth.single-session.enabled`.
  - **AWS 배포 후 바깥에서 확인**(순수 소켓 클라를 직접 짜서): A 로그인·소켓 AUTH_OK → B 로그인(같은 목 계정) → A 소켓 `SESSION_REPLACED` 받고 4001로 닫힘 → A `GET /me` 401 SESSION_REPLACED · A 갱신 401 SESSION_REPLACED · B 요청·갱신 200 · A 옛 토큰 소켓 재인증 AUTH_FAIL SESSION_REPLACED. 시험 계정은 지움.
  - 로컬 8081은 안 띄웠다 — 마이그레이션이 있어 로컬 공용 DB에 V37이 먼저 들어가면 옛 코드 8080이 다시 뜰 때 Flyway 검증에 걸린다(메모리 규칙). 칸 하나 더하는 것이라 AWS에서 바로 확인.
  - 검증 도구 영향 없음: `verify_feed_block_page2.py`가 같은 계정에 두 번 로그인하지만 새 토큰을 받아 쓴다.
  - ➡️ 앱 몫(프로필 줄): `SESSION_REPLACED` 구별 → 팝업 → 타이틀. 지금 앱은 갱신 실패 시 토큰을 지우고 로그아웃까지만 한다. 계약은 01 §1.1·§2.2.
  - ⚠️ 배포 순간 폰들의 토큰은 sid가 없어 **한 번 로그아웃**된다 — 같은 버튼으로 다시 로그인하면 같은 계정(기기별 목 계정 그대로).

### 2026-12-12 [서버 연동] — ☁️ 바깥 테스트 서버 가동(AWS Lightsail **시드니** $12) — USB 없이 폰 접속

- **사용자 결정**: 최소 사양으로 → **$12(2GB·2vCPU·60GB·트래픽 1.5TB)**. $7(1GB)은 서버+DB+Redis 한 대엔 빠듯해서. 리전은 **시드니에서 먼저**.
- **왜 시드니인가**: 사장님 계정이 AWS **"새 가입(new experience)"** 으로 만들어졌다(settings.aws.com → 프로젝트 "Idea Launchpad"). 새 가입은 리전을 못 고르고 **연락처 국가로 정해진다 — 한국·일본 → 시드니**, 연락처를 바꿔도 안 바뀐다(AWS 문서 "AWS Regions for your projects").
  서울을 쓰려면 소유자가 **계정 업그레이드(유료) → "advanced features" 활성화**(지출 한도가 없어지고 예산 알림 도구로 대체됨). 그때 스냅샷을 서울로 복사해 옮기면 되고, **고정 IP는 못 가져가니 주소가 바뀐다 → APK 다시 빌드**(도메인을 사면 피함).
- **만든 것(AWS)**: 인스턴스 `moonlight-test`(Ubuntu 24.04, ap-southeast-2a) · 고정 IP `moonlight-test-ip` = **54.153.129.174**(붙어 있으면 무료) · 방화벽 22·80·**443** 추가. SSH는 시작 스크립트로 공개키만 넣었다(개인키 `~/.ssh/moonlight_lightsail`, 이 PC에만).
- **배포 묶음**(`deploy/`): docker compose(서버 jar · MariaDB 11.4 · Redis · Caddy) · `deploy.sh`(jar 빌드 → scp → 재시작 → HTTPS 응답 확인) · `server-setup.sh`(Docker·스왑 2GB·`.env` 비밀값을 서버에서 생성·매일 04:30 DB 백업 7일) · `backup.sh`. 2GB에 맞춰 JVM `-Xmx768m`, InnoDB 버퍼 256M, performance_schema 끔.
- **`application-dev.yml`** = 이 서버용: 목 로그인·목 결제 켬 · 업로드 `/data/uploads` · `forward-headers-strategy: framework`. 🚨 공개 주소에서 목 로그인이 열려 있다 — 진짜 사용자 전에 끈다.
- **확인**: Flyway **V1~V36 적용** · `POST /auth/social`(GOOGLE, `dev-google`) → **토큰 발급** · `/ws` 업그레이드 **101** · http → https 308 · 메모리 서버 357MB / DB 99MB / Redis 10MB / Caddy 22MB(여유 740MB).
- 고친 것: `server-setup.sh`의 crontab 줄이 빈 crontab에서 `set -e`에 걸려 멈췄다 → `|| true`.
- 폰 APK: release(디버그 키 서명) + `API_BASE_URL=https://54-153-129-174.sslip.io` + `USE_MOCK_LOGIN=true`.
- **데모 데이터**(같은 날, 사용자 요청 "8080·8081처럼"): `deploy/seed_demo.py` — 공용 `tools/demo/` 스크립트를 **고치지 않고** 불러, mysql 자리를 "ssh → 서버 db 컨테이너 mariadb"로 바꿔 끼운다(DB 비밀번호는 컨테이너 환경 변수로만, 이 PC로 안 가져옴). 사진(`uploads/seed`)은 tar로 서버 볼륨에 푼다.
  ① 인자 없이: 임시 유저 40 · 오늘 포스트 40(사진 118) · 한마디 답 14·좋아요 56·댓글 33 · 사진 201장(9.2MB) — 바깥 주소로 사진 200 확인. ② `--me`: `demo_talk`·`demo_friend`·`temp_*_requests.sql` + 한마디 `--me` — **폰에서 [LINE] 목 계정으로 가입한 뒤에** 돌린다(그 계정에 붙는 데이터라).
  ⚠️ 윈도우 콘솔(cp949)에서 도구의 "—" 출력이 죽는다 → 래퍼가 stdout을 UTF-8로.
- **기기별 목 계정**(같은 날, 사용자 결정 "1번으로"): 목 로그인은 버튼 하나 = 계정 하나라 **테스트 서버를 쓰는 모든 폰이 같은 계정을 나눠 썼다** — 중복 로그인을 막는 장치가 없어(JWT를 서버가 안 들고 있음 · `SocketRegistry`는 계정당 연결 여러 개) 둘 다 붙은 채 메시지·읽음이 섞인다.
  → `MockSocialSignIn`에 **`--dart-define=MOCK_LOGIN_PER_DEVICE=true`** — 토큰 끝에 기기마다 한 번 만든 8자리 번호(보안 저장소)를 붙인다(`dev-kakao-1a2b3c4d` → 서버 `mock-dev-kakao-1a2b3c4d`). 업데이트 설치는 같은 계정, 지우고 새로 깔면 새 계정. **서버 변경 없음**(목은 원래 토큰 = 계정). 로컬 빌드는 기본 꺼짐 — 공용 데모 SQL이 `mock-dev-line`을 찾기 때문.
  → `seed_demo.py --me`는 공용 SQL의 `provider='LINE' AND provider_uid='mock-dev-line'` 자리를 **가장 최근 가입을 마친 목 계정**(또는 `--uid`)으로 바꿔 보낸다(다섯 파일 각 1곳, 남는 곳 없음 확인).
  → 폰 두 대 가입 뒤 **두 계정 모두에** `--me`(사용자 요청): 공용 `demo_talk`·`demo_friend`·한마디 `--me`는 **한 계정용**(다시 돌리면 먼저 비움)이라, 둘째 계정은 상대(demo- 유저)를 같이 쓰고 **관계 INSERT만 골라 ID를 바꿔**(`demo-b-r1`·`demo-b-fs1`… / 한마디 `temp-word-me2…`) 한 번 더 넣는다 — 여전히 공용 CLEANUP(`demo-%`·`temp-word-%`)에 걸린다. 받은 신청 두 SQL은 원래 두 칸([LINE]·[KAKAO]) → 첫째·둘째. 결과: 루벤스(KAKAO)·붕어팡(GOOGLE) 각각 대화방 3 · 받은 대화 신청 12 · 친구 5 · 받은 친구 신청 12 · 내 한마디 1 + 댓글 8.
  🔜 실서비스 **중복 로그인 정책**(뒤 기기가 앞 기기를 튕길지)은 기획에 추가될 예정(사용자) — 정해지면 서버가 계정마다 현재 기기를 기억해 갱신·소켓에서 확인하는 식.
- 남은 일: 도메인 · 사진 S3+CloudFront(서명 주소 만료 정각) · 소셜 실키 · 서울 이전.

### 2026-12-10 [프로필] — 타이틀 배경 `back_main_login` 일러스트 판으로 교체

그 외 세션 기록(09 프로필 줄 "타이틀 배경이 다시 왔다 — 미반영"). 드라이브 `로그인 화면\타이틀 화면\back_main_login.png`(12-10 10:28)를 `assets/images/scene_login/title/`에 그대로 갈아끼움 — 1080×2640 · 실사 → 일러스트, 3.0 → 4.0MB.
- 좌표는 **안 바꿨다**: 새 배경 위에 시안 좌표대로 타이틀(295/211, 796)·버튼 셋(148, 1182·1374·1567)·자동 로그인 타이틀(1297/1323)을 한·일 모두 얹어 옛 배경과 나란히 보니 같은 자리(위 남자 · 보라 띠 · 아래 여자 구도가 같다). 버튼은 예전처럼 보라 띠 위.
- 대조 도구 🔴 0. 코드 변경 없음(`TitleArt.background` 그대로).
- 📌 에뮬이 꺼져 있어 앱 화면으로는 안 봤다 — 그림 합성으로 확인. 다음에 로그아웃할 일이 있으면 한 번 볼 것.

### 2026-12-10 [그 외] — 드라이브 다시 확인: 기획서 그대로(261207) · 타이틀 배경 한 장만 바뀜 → 프로필 줄에 기록

- 기획서 폴더 변화 없음. 그래픽은 12-09 15:40 뒤로 `로그인 화면/타이틀 화면/back_main_login.png`(12-10 10:28) 하나 — 실사 풍 → 일러스트 풍, 규격·구도 같음(대조 도구 🔴 이름 같고 다름, 전체 영역).
- 09 §0 프로필 줄에 미반영으로 기록. 대조 도구의 나머지는 이미 알던 사본 셋(포스트 `button_previewback` · 상점 `frame_primealbum_kr copy` 둘).

### 2026-12-10 [프로필] — 기획서 261207 8장 · **미리보기 기본 ↔ 상세**(그래픽 `8. 프로필_미리보기 화면`, 12-08~09) · 사진 편집 **[사진 등록] 확인 팝업**

09 프로필 줄에 그 외 세션이 적어 둔 "261207 8장 새로 씀 + 그래픽 12-08~09 — 미반영"(사용자 "세션에 작업이 추가되었어").
8-1~8-5는 12-07에 만든 화면과 같은 흐름이었다 — 얼굴 사진 없으면 성별 그림 ✅ · 얼굴 = 동그라미 크롭 ✅ · 프로필 사진 = 3×3 격자 ✅. 새로 한 것은 둘.

**1. 미리보기(8-6)** — `ProfilePreviewView` 다시 그림. 🚨 **남의 [프로필 보기]도 같은 위젯**이라 함께 바뀐다(기획 "다른 사용자에게 어떻게 출력되는지").
- 머리 고정: `<`(`button_previewback` 65,137) · 가운데 로고 `title_appmains`(한 283×113 / 일 365×113 `ja/`). 스크롤 칸은 341부터.
- **기본**: 큰 사진 카드(29,341 · 1022×1533 = 2:3 · 둥글기 44) 위에 **이름 나이**(흰 80) · **나라, 지역**(흰 60) · 오른쪽 위 **`● ON`**(가든 그림 `icon_garden_online` 공용) · 오른쪽 아래 `^`(`button_details_preview` 168). 그 아래 자기소개(회색 (130,130,140) 48).
- **상세**: 같은 내용 아래 **선 · 관심사 칩**(STEP 4 칩 그림 `InterestChip`, 사이 25) **· 선 · 거주 지역 "경기도, 성남"**(`areaPlaceLabel` — 남이 보는 곳에 세부 지역이 처음 나온다)이 붙고 화면이 **268 위로** 올라간다(시안 두 장의 차이가 정확히 268 — 사진 윗부분과 이름이 머리 밑으로 들어간다). 화면 오른쪽 아래(아래에서 148)에 고정된 `v`(`button_basic_preview`)로 기본에 돌아간다. 길면 세로 스크롤.
- 등록 안 한 항목은 **칸째 안 그린다**(자기소개 · 관심사 · 거주 지역). 펼칠 것이 없으면 `^`도 없다.
- `ON`: 남의 것은 `PostInfo.online`(가든과 같은 판정 — 서버 몫), **내 미리보기는 늘 ON**(지금 앱을 쓰고 있다).
- 얼굴 동그라미·국기는 새 시안에 없어 뺐다(`ProfilePreviewData.facePhotoUrl` 없앰). 남의 프로필의 `[원문보기]`·하단 버튼은 그대로(시안에 자리가 없어 원문보기는 소개 위 오른쪽).
- 정리: 옛 그림 `title_profile` · `frame_facephoto` · `frame_profile`, `ProfileTagChip`(옛 미리보기 전용 칩) · `ProfileCatalog.interestArt/regionArt` · 마지막 남은 `scene_profile/create/region_seoul.png`(폴더째 없어짐).

**2. [사진 등록 확인] 팝업(8-2 · 8-4 "미 저장 상태에서 나가기 → 하단 [사진 등록 확인] 팝업")** — `PhotoCropScreen(confirmLeave: true)`(프로필 메인에서 열 때만).
`<`와 휴대폰 뒤로(`PopScope`) 둘 다 공용 `ConfirmDialog` [네]/[아니요]. **[네] = 지금 틀대로 등록**, **[아니요] = 버리고 나감** — 포스트 앨범 [앨범 등록] 팝업과 같은 짜임.
온보딩 STEP 7 · 포스트 앨범 사진 편집은 기획에 없어 예전처럼 그냥 나간다.

**판단으로 정한 것**(바꾸려면 말해 달라):
1. 팝업 문구는 기획서에 없어 [앨범 등록]과 같은 꼴로 지었다 — 제목 **"사진 등록"** / 본문 **"이대로 사진을 등록할까요?
등록하지 않으면 변경사항이 반영되지 않아요"**(일 「写真登録」「このまま写真を登録しますか？
登録しないと変更内容は反映されません」).
2. 상세로 넘길 때 올리는 거리는 시안 그대로 268(화면이 짧아 다 안 올라가면 끝까지만).
3. 프로필(자유) 사진이 없으면 카드는 옛 회색 + 사람 모양 자리 그대로 — 성별 그림(`button_profile_mansphoto`)은 `+`가 그려진 **등록 버튼**이라 남에게 보이는 칸엔 맞지 않다.
4. `v`는 화면에 고정(스크롤과 무관), `^`는 사진 카드에 붙어 함께 움직인다 — 시안 두 장의 자리가 그렇다.

⚠️ **일본어 로고 `title_appmains_jp`의 「月あかり」가 흰 글자**다 — 미리보기 바탕이 흰색이라 일본어판에서는 「トーク」 말풍선만 보일 것(그림 문제, 그래픽 확인 필요).

확인: analyze 깨끗 · test 56/56 · 대조 도구 프로필 폴더 깨끗(`KOREAN_DIRS` + `8. 프로필_미리보기 화면` → `scene_profile/preview`, `SHARED` 2줄) · 서버 변경 없음.
✅ 에뮬(Pixel_10, 8080 — 다른 세션이 다시 띄워 둠)에서 봄: 기본(나무 26 · 한국, 인천광역시 · ON · 소개) → `^` → 상세(관심사 셋 · "인천광역시, 미추홀") → `v` → 기본 · 얼굴 사진 편집에서 `<`와 휴대폰 뒤로 둘 다 팝업, [아니요]면 바뀐 것 없이 돌아옴. 📱 실기기 · 남의 [프로필 보기] 눈 확인은 아직.

### 2026-12-10 [가든] — 기획서 261207 4-1 **[ON] = 최근 2시간 활동 · [NEW] = 가입 7일 이내** · `icon_garden_new` 새 판 · 잠금 문구 "공유" → "새 사진 등록"

09 가든 줄에 다른 세션들이 적어 둔 두 건(사용자 "세션에 추가된 게 있을 거야 확인하고 진행").
- **[ON]**: 전에는 `presenceService.isOnline`(소켓 60초)만 → **지금 접속 중 또는 `users.last_seen_at`이 최근 2시간 안**(`GardenService.activeRecently`).
  last_seen_at(V16)은 소켓 AUTH·PING 때 5분에 한 번 쓰인다 — 마이그레이션 없음. **Online Point(10점)도 같은 판정**으로 바꿨다(기획서가 "접속 중"을 이 문장으로 정의 — 카드엔 ON인데 점수는 미접속이면 어긋난다).
- **[NEW]**: 응답에 `newUser`(글쓴이 `users.created_at`이 7일 안, `isNewUser`). 12-07에 들여만 둔 그림을 **이름 줄 ON 뒤**에 붙임(시안에 자리 없음).
  그림이 12-09에 다시 와서 167×71 → **164×73**(대조 도구 🔴 해소).
- 두 값 다 `app.garden.online-recent-hours`(2)·`new-user-days`(7)로 바꿀 수 있다. 01 문서 §가든에 적음(낡은 "카드 누르면 사진 뷰어" 제스처 설명도 지금 규칙으로 고침).
- **공유 단계 없어짐**(포스트 세션 기록): 가든 후보 조건(`published_at NOT NULL`)·사진 순서(`PostPhotoVisibility.slots`)는 서버가 이미 따라간다 — 가든 코드 바꿀 것 없음.
  남아 있던 잠금 안내 `gardenPhotoLockedBody` "오늘 내 포스트를 **공유하면**…" → "오늘 **새 사진을 한 장 등록하면**…"(기획서 4-1 "매일 자신의 신규 사진 1장 등록", 시안에 이 문구 없음 · ja도). 주석·매퍼 설명도.
- 확인: `tools/verify/verify_garden_on_new.py` **13/13**(8081에 새 코드 — 8080은 다른 세션 것, 마이그레이션 없음). 30분 전 활동 ON · 3시간 전 OFF · 119분 전 ON · 가입 2일 NEW · 8일 아님 · 점수 차 10.
  ✅ **에뮬(Pixel_10)에서 봄**(사용자 "확인해 줘") — 8081에 새 코드 + `adb reverse tcp:8080 tcp:8081`로 앱만 8081을 보게 하고, `seed_users.py`로 오늘 포스트를 채운 뒤
  데모 넷(`temp-01·02·21·22`)의 `created_at`·`last_seen_at`을 잠깐 바꿨다가 **원래 값으로 되돌림**(reverse도 8080으로 복구, 8081 끔).
  `민준 26 🇰🇷 ●ON ●NEW … 1/2` 한 줄, `1/2`와 안 겹침 · ON 2시간 안이라 Online Point가 붙어 맨 앞 · 잠긴 2/2에 새 문구 "오늘 새 사진을 한 장 등록하면…" 두 줄.
  📌 **PICK까지 넷이 다 붙으면** 줄이 모자라 **이름이 말줄임**된다(국기·PICK·ON·NEW 끝이 ≈ 893 > `1/9` 자리 880) — 부스트+신규+접속이 겹칠 때만. 시안에 NEW 자리가 없어서 생긴 것, 그림 자리를 받으면 다시 볼 것.
  📌 **8080은 아직 옛 코드** — 다시 띄워야 ON 2시간·NEW가 나온다.

### 2026-12-10 [포스트] — 기획서 261207 3-1 **포스트 앨범 관리** 화면 · `PUT /posts/album` · 공유 단계 없앰(사진 등록 = 곧 공개)

사용자: *"세션에 새로 적힌게 있을거야 시작해줘."* — 09 포스트 줄의 "261207 3-1이 새로 쓰였다"(기다리던 앨범 화면의 기획 답).

- **서버**: `PUT /posts/album`(`SaveAlbumRequest`) — 앨범 전체를 슬롯 순서로 받아 한 트랜잭션에 반영. 빠진 기존 사진 수만큼 삭제 하루 3회에서 깐다(모자라면 409, 아무것도 안 바뀜) · 첫 칸 = 메인 · 바뀐 게 없으면 아무 일도 안 함. 규칙은 01 §1.3.
  - **슬롯 순서를 바꿨다**: 예전 "최신이 1번" → **메인이 1번, 나머지는 `order_idx` 오름차순**(`PostPhotoVisibility.slots`, 마이그레이션 없음 — 서비스에서 정렬). 무료 공개도 "메인 + 다음 슬롯" → **앞 두 칸**. 메인 삭제 승계 = 2번 칸.
  - **공유 단계 없앰**: `POST /posts/photos`·앨범 등록이 `published_at`을 찍는다(`publishIfUnpublished`). `/posts:publish`는 옛 앱 호환으로만 남김.
  - `GET /posts/me`에 `replaceLimit`(하루 교체 한도) — 앱이 "다 썼다" 문구에 넣는다.
- **앱**: `post_album_screen.dart`(새 화면) · `post_album_art.dart`(그림·좌표) · 그림 넷 `assets/images/scene_post/album/`(`button_album_mainpost` 136×56 · `button_refusal_s` 82×82 · `frame_album_photo` 311×469 · `icon_lock_s` 62×74) · `<`는 `scene_profile/preview/button_previewback`(SHARED).
  - 3×3 · **길게 눌러 끌면 순서**(`LongPressDraggable`/`DragTarget`) · 1번 칸 TOP 표 · 한도 넘는 칸 자물쇠 · X = [사진 삭제] 팝업 · 칸 누르기 = 교체 · `+` = 추가 · 「등록 사진 n/max」 · [등록하기].
  - 추가·교체 = **온보딩 STEP 7의 [사진 선택] 창 + [사진 편집] 화면 그대로**(`pickAndCropPostPhoto`). 메인 카드 [촬영]도 같은 길(옛 `PhotoSourceSheet` 대신).
  - [등록하기]·`<`·뒤로 → 바뀐 게 있으면 [앨범 등록] 팝업. `<`에서 [아니요] = 버리고 나감. 지우기·교체 전에 남은 횟수를 미리 세어 **그 자리에서 이유**(`POST_REPLACE_*`), 꽉 찼는데 `+` → `POST_PHOTO_LIMIT` 토스트.
  - 메인 카드 [포스트 공유하기] → **[포스트 앨범 관리]**(그림이 아직 없어 노란 알약 + 글자, 같은 자리 418×103). `homeSharePostConfirm` 키는 ARB에 남아 있다(안 씀).
  - 🔧 **공용 파일**: `photo_pick_sheet.dart`(프로필 세션)에 선택 인자 `title` — 없으면 예전 그대로라 온보딩 STEP 7 화면은 안 바뀐다.
- **문구**: 시안 "지정되요" → **"지정돼요"**(맞춤법). 삭제 팝업 본문은 기획서에서 빠져 시안 「사진을 삭제하시겠어요?」/「写真を削除しますか？」. [앨범 등록] 본문은 두 줄 사이 빈 줄을 빼야 고정 카드(942×1059)에 맞는다. 일본어 시트 제목은 「アルバム写真を追加/交換」(길면 닫기 X에 깔림).
- **확인**: `verify_post_album.py` 30/30 · `verify_post_lock.py` **기대값을 새 순서로 고침** 16/16 · `verify_post_comment_own.py` 5/5 · `flutter analyze` 0 · 에뮬 ko·ja — 끌어 순서 바꿈 → [네] → DB 순서·메인 맞음·횟수 0 · X 삭제 → 등록 → 횟수 1 · 꽉 찬 `+` 토스트.
  - ✅ **사진을 실제로 골라 올리는 길**(사용자 요청 *"사진 넣어서 테스트 진행해"*): 에뮬 갤러리에 시험 사진 셋(`/sdcard/Pictures/vtest/`, 시드 그림 사본 — 남겨 둠) → 메인 [촬영] → 「포스트 앨범 사진 추가」 → 앨범에서 선택 → [사진 편집하기]에서 끌기 → [완료] = 곧 등록·공개(`published_at`)·PNG 799×1199 · 앨범 `+` → 편집 → 새 사진을 1번 칸으로 끌고 [등록하기] → [네] = 올라가며 메인이 됨, 횟수 0 · 칸 눌러 교체 → `<` → [네] = 횟수 1, 옛 파일 지워지고 새 파일만 남음 · 순서 바꾸고 `<` → [아니요] = 그대로. 끝나고 시험 포스트·파일 지움.
- 함정 #96: 화면 확인 중 시드 그림 하나를 지웠다 → 다시 그려 복구.
- 그림 대기(09): [포스트 앨범 관리] 버튼 · [등록하기] 버튼.

### 2026-12-09 [그 외] — 기획서 **261207** 대조 · 그래픽 12-08~09 대조 · 확인 메시지 팝업 양식(짧은 카드) 반영 · 나머지는 각 세션 줄에

사용자: *"오늘 기획서와 리소스가 갱신됐다는데 전부 확인해 볼래? 새로운 것 말고 수정된 것까지."* → *"네, 진행해 줘."*

- 드라이브 `기획서`: `달빛톡 기획서_261207.docx`(12-09 15:33, 437,932,410바이트) + `12월 7일 변경사항.txt`(일곱 줄 — 대부분 12-07 그래픽 이야기, 7번 "가이드 문구 스타일 변경"은 *토요일 와서 설명*). 🚨 **261111·261128 docx가 폴더에서 지워졌다** — 다른 세션이 11-28에 뽑아 둔 261128 본문 텍스트로 비교했다(그림 `--media` 비교는 못 함). 다음부터 안 잃게 `tools/spec/text/261128.txt`·`261207.txt`를 저장소에 두었다.
- 본문 diff(바뀐 줄 146): 2장 두 줄(STEP 7 사진 칸 남·녀 · 확인 메시지 팝업 형식) · **3-1 포스트 새로 씀**(3단계 · 앨범 관리 화면 규칙 · [포스트 공유하기] 빠짐) · 4장 ON(2시간 내 활동)·NEW(가입 7일) · **8장 프로필 새로 씀**(8-1~8-6, 미리보기 기본/상세). 5·6·7·9·10장은 같다.
- 그래픽(12-07 밤 이후 바뀐 파일): `프로필 화면\8. 프로필_미리보기 화면` 새 폴더(그림 넷 + 시안 넷) · `달빛가든 화면/icon_garden_new` 다시 바뀜(167×71 → 164×73) · `팝업창\확인 메세지 팝업` 새 폴더(카드·버튼은 사본 + 양식 시안). 대조: 같음 485 · 바뀜 1 · 새 14(포스트 앨범 5 · 프로필 미리보기 7 · 상점 사본 2).
- **확인 메시지 팝업**(그 외 몫): 양식은 제목 없는 [확인] 한 버튼에 **카드 942×602**(12-07의 "1059 고정"과 다름) → 사용자 확인 뒤 **제목 없는 한 버튼만 짧은 카드**로. 카드 그림은 늘이지 않고 위·아래 반쪽을 잘라 붙였다(모서리 그대로). 본문은 양식대로 줄 간격 71 · 여러 줄이면 줄은 왼쪽 맞춤·덩어리는 가운데. 두 버튼 팝업은 제목→본문 간격을 118 → 129로 바꿔 자리를 그대로 유지. 1080×2640으로 찍어 맞댐 — 한 버튼: 본문 118/188(양식 116/187) · 버튼 344(346) / 두 버튼: 제목 1521 · 본문 1739 · [네] 1980(시안 1521 · 1737 · 1979). 시험: 카드 크기 넷(두 버튼·제목 있는 한 버튼 = 1059, 제목 없는 한 버튼 = 602).
- 대조 도구: `팝업창/확인 메세지 팝업` → `scene_popup`. `프로필 화면/8. 프로필_미리보기 화면`은 프로필 몫이라 짝을 비워 둠.
- 기록: 09 §0 포스트(3-1 새로 씀 — 앨범 관리의 기획 답) · 가든(ON/NEW 규칙 · NEW 그림 다시) · 프로필(8장 · 미리보기 그래픽) · 대화방·친구·채팅창·상점·한마디 "같다". 공통 규칙 §3(정본 261207 · 옛 판이 지워진다 · 텍스트 보관) · §5(짧은 카드) · 08 §0-6.
- 드라이브 맨 위에 `AWS 계정 개설 순서.html`(12-07 23:29)이 생겼다 — 저장소엔 없음, 열어 보지 않았다.

### 2026-12-07 [프로필] — 새 프로필 UI(`그래픽 소스\프로필 화면` 일곱 폴더) · 닉네임 변경 · 거주 지역 수정 API

그 외 세션이 09 프로필 줄에 남긴 "새 프로필 UI 그래픽 도착 — 미반영"을 반영했다. **기획서는 261128 그대로**(8장은 옛 [작성하기]) — 새 화면은 시안만 있어 UI는 시안, 동작은 기존 규칙(온보딩 STEP·기획서 2장 MSG)을 그대로 따랐다.

**화면 구조** — 메인 한 장 + 편집 화면 여섯. 편집 화면은 시안이 **온보딩 STEP 화면과 같은 그림·같은 좌표**라(대조 도구가 바이트까지 같다고 알려 줌) 화면을 새로 만들지 않고 STEP 화면에 **편집 모드**를 넣었다:

| 메인 줄 | 누르면 | 저장 |
|---|---|---|
| 얼굴 사진(카메라 `button_profile_face`) | [프로필 사진 추가] 시트 → [사진 편집하기] **동그라미 모드**(`frame_profile_facephotoediting` 601×601) | 동그라미에 외접하는 **정사각형 PNG**(≤800)를 `PUT /me/profile-photo` |
| 닉네임 | `NicknameStepScreen(edit: true)` | `PUT /me/nickname` 🆕 |
| 프로필 사진(자유 사진) | 시트 → [사진 편집하기] 2:3 | `PUT /me/profile-main-photo`(PNG) |
| 자기 소개 | `IntroStepScreen(edit: true)` — 지금 글을 채우고 **자판을 띄워** 연다(시안 메모) | `PUT /me/intro` |
| 관심사 | `InterestStepScreen(edit: true)` — 스크롤 칸이 흰 판 윗변(700)부터, 질문 768 | `PUT /me/interests` |
| 거주 지역 | `ResidenceStepScreen(edit: true)` | `PUT /me/residence` 🆕(나라 + 세부 지역 함께) |

- `OnboardingFrame`: `step: null`이면 편집 모드 — 진행 표시·`STEP` 배지 없음, **왼쪽 위 `<`**(`scene_talk/application_received/button_back.png`, 52×98 @ 65,64 — 상태바에 걸리면 그 아래), 아래는 `<` `>` 대신 **[완료]**(`button_finish` 808×139 @ 131,2295, 한·일). `fitFor`가 버튼 높이·아래 여백을 받는다(139/206).
- 편집 모드의 [완료] 규칙은 온보딩과 같다 — 닉네임(빈칸 MSG14 · 길이 MSG10 · 이유별 MSG11~13, **그대로면 그냥 닫는다**) · 자기소개(빈칸이면 MSG16 확인 · 1자 막음) · 관심사(0개면 MSG9 확인 · 넷째는 MSG8 토스트) · 거주(세 줄 다, MSG5~7). `<`는 저장하지 않고 닫는다.
- 메인(`profile_screen.dart` 전면 재작성): 머리(보라 `back_porfile_maintop` + 흰 판 윗변 · 닉네임 흰 글자 · [미리보기] `button_preview` 한·일 · 얼굴 동그라미 `frame_profile_face` + 사진/성별 그림 `frame_profile_man/womanface` · 카메라) + 줄 다섯(이름 95 · 값 446 · `>` `button_next_grey` 946 · 줄 사이 보라 선 = 약관 화면 `icon_porfile_agreefillbar`). 빈 사진 칸은 **성별 그림**(`button_profile_mansphoto`/`womansphoto` 310×430). 거주 지역 값은 **"경기도, 성남"**(`ProfileCatalog.areaPlaceLabel` 🆕). 머리 배경은 포스트·가든처럼 **상태바 뒤까지** 끌어올린다. 머리는 고정, 줄은 스크롤(자기소개 300자).

**판단으로 정한 것**(시안·기획서에 없음 — 바꾸려면 말해 달라):
1. 옛 [작성하기]의 **진행도(25%씩)와 사진 [제거]는 없앴다** — 새 시안에 자리가 없다(시트도 앨범/촬영 둘뿐). 사진은 바꿀 수만 있다.
2. 메인 왼쪽 위 `<`는 탭 화면이라 돌아갈 곳이 없어 **포스트 탭으로** 보낸다.
3. 닉네임 편집은 시안의 빈칸 안내 대신 **지금 닉네임을 채워** 연다(자기소개는 시안 메모가 그렇게 하라고 한다 — 같이 맞췄다).
4. 자기소개·관심사가 비었으면 메인에서 그 줄 아래를 **비워 둔다**(안내 글 없음).
5. 거주 지역 수정은 **나라도 바꾼다**(`users.country`) — 시안에 [거주 국가] 줄이 있다. 나라는 번역 [원문보기] 켜짐·국기에 쓰인다.
6. 🚧 로그아웃은 시안에 자리가 없다 — 머리 오른쪽 위 `…`에 그대로(사용자 2026-11-15 "그 위치에 그대로").

**함께 고친 것**:
- 온보딩 STEP 7 빈칸이 **성별 그림**으로(`button_profile_manphoto`/`womanphoto`, 12-07 판 시안) — 옛 `button_profile_photo`는 드라이브에서 빠져 지웠다.
- [사진 편집하기] 아래 버튼이 `button_register`([등록하기]) → **`button_finish`([완료])**(12-02 판 — 드라이브에서 `button_register`가 빠졌다). 제목 문구도 시안대로 **"사진 수정하기" → "사진 편집하기"**.
- STEP 3 안내 문구가 시안과 달랐다 — *"등록된 프로필은…"* → **"등록된 거주지는 나중에 수정할 수 있어요"**(일 「登録した居住地は後から編集できます」). 편집 시안도 같은 문구.
- 옛 [작성하기] 전용 코드·그림 정리: `interests_edit_sheet` · `regions_edit_sheet` · `profile_notice_dialog`(→ 09의 "alert로 바꿀 수 있다" 기록도 해소) · `MeProfile.filledSteps` · `scene_profile/create/` 그림 16장(남은 것 `region_seoul.png` 하나 — 지역 칩 그림). 쓰이지 않게 된 ARB 키(`profileCreate*` 등)는 남겨 두었다.
- 대조 도구: `KOREAN_DIRS` 일곱 짝(`scene_profile/main` · `face_edit` · `nickname` · `photo_edit` · `intro` · `interest` · `residence`) + `SHARED` 40줄 → 프로필·로그인 폴더 대조 깨끗(남은 🆕는 포스트·상점 몫).

**서버**(마이그레이션 없음): `PUT /me/nickname`(`NicknameRequest` · `ProfileService.updateNickname` — 같으면 그대로) · `PUT /me/residence`(`ResidenceRequest` 나라 `KR|JP` · 코드 `XX00-00` · 앞 두 글자 = 나라). `UserMapper.updateNickname`·`updateCountry`. `verify_profile.py` §6·§7 추가 — **28/28**(8081).

**확인**: `flutter analyze` 깨끗 · `flutter test` 56/56 · 에뮬(Pixel_10, 8081)에서 메인 · 닉네임 수정 → 저장 · 자기소개(채움 + 자판) · 관심사(넷째 토스트 · 바꿔 저장) · 거주 지역(세부 바꿔 저장) · 얼굴 사진(앨범 → 동그라미 편집 → 저장) 모두 눈으로 봤다. 테스트 계정(`mock-dev-apple`)은 원래 값으로 되돌렸다. ⚠️ 8080은 옛 코드 그대로 — 새 API 둘이 없다(재기동 필요). 📱 실기기는 아직.
⚠️ 상태바가 높은 기기(에뮬 Pixel_10)에서는 `<`가 상태바 아래로 내려오며 필기체 `Profile`의 머리에 살짝 겹친다(시안은 상태바를 안 셈).

### 2026-12-07 [포스트] — 12-01~02 그래픽 중 메인 화면 몫 · 삭제 팝업 제목 · 261128 3-1 문구 · 일본어 안내 문구 겹침

09 포스트 줄에 그 외·프로필 세션이 남긴 기록 넷 중 **메인 화면에 닿는 것**만 반영했다(이 PC · 8080은 켜져 있던 것 그대로, 재기동 안 함):
- **`button_delete` 교체** — 105×101 → **113×112**, 그리고 그림이 **휴지통이 아니라 흰 원 안의 X**로 바뀌었다(참고화면 12-01도 X. 좌표값 그림만 옛 휴지통). 자리 (903, 631)는 그대로라 `PostArt.btnDeleteSize`만 고쳤다.
- **삭제 확인 팝업 제목 「사진 삭제」/「写真の削除」** — 시안 `팝업창/사진 삭제 팝업`에 제목이 있다. 본문은 기획서 문구 그대로(공통 규칙 §5 문구 정본). 새 ARB `homeDeletePhotoTitle`.
- **기획서 261128 3-1** "[포스트 앨범 패스]" → "[포스트 앨범]" — ARB `homeAlbumPass` 값만 바꿨다(ko 포스트 앨범 · ja ポストアルバム). ⚠️ 이 키는 지금 **어느 화면도 안 쓴다**(버튼은 글자가 구워진 그림).
- **일본어 안내 문구가 배경 카메라에 닿던 것** — Noto Sans JP로 「今日の日常を写真でシェアしてみましょう。」가 ≈646까지 나가 카메라(x 700~, y 225~)에 걸쳤다. 문구 칸 오른쪽 끝을 **660**(`PostArt.subtitleRight`)으로 막고 넘치면 글자만 줄인다(`FittedBox.scaleDown`). 한국어는 그대로.
- 대조 도구 `KOREAN_DIRS`에 포스트 몫 넷의 짝을 정했다 — `포스트 앨범 화면` → `scene_post/album` · `포스트 앨범 사진 편집` → `scene_post/album_edit` · `사진 추가 방식 선택 화면` → `scene_post/add_method` · `팝업창/포스트 앨범 등록 팝업` → `scene_popup/album_register`(뒤 셋은 아직 시안뿐).

에뮬 확인(ko·ja): 머리 문구가 카메라 앞에서 끝남 · X 버튼 새 크기 · 팝업 제목. 사진은 에뮬 계정(`8803bbd9…`)의 오늘 포스트에 시험 행 하나를 넣어 보고 지웠다(삭제 횟수는 안 썼다 — [아니요]).

🚧 **안 한 것 — 포스트 앨범 화면 흐름(12-02 그래픽)**: 3×3 앨범(길게 눌러 순서 바꾸기 · 1번 = TOP · 잠금 영역 · X 지우기 · + 추가) → 추가/교체 방식 시트(앨범/촬영) → 사진 편집(끌어서 이동·두 손가락 확대) → [등록하기] → 「앨범 등록」 확인 팝업.
**기획서(261128) 3장에는 이 화면이 없다**, 그리고 참고화면(12-01)에서는 카드 아래 [포스트 공유하기] 자리가 **[포스트 앨범 관리]**로 바뀌어 있다(좌표값 그림은 아직 [포스트 공유하기]). 지금 규칙(1번 슬롯 = 최신 사진 · [TOP] 버튼으로 메인 지정 · 삭제 하루 3회)과 부딪히는 곳이 있어 사용자에게 물었다 —
**사용자 답(2026-12-07)**: ① 입구는 **기획 답을 기다린다**(그때까지 앨범 화면은 안 만든다) ② 순서·TOP은 **앨범 규칙으로**(순서 = 사용자, 1번 = 메인) ③ 앨범의 X·교체는 **[등록하기] 때 실제로 빠진·바뀐 장수만큼 삭제 3회에서 깐다**. 스킬 `post/SKILL.md` "이미 정해진 것"에도 적었다.
📌 프로필 세션이 온보딩 STEP 7에 **같은 꼴의 사진 추가 시트·사진 편집(3×3 기준선·두 손가락)** 을 이미 만들었다(08 STEP 7 줄) — 앨범 화면을 만들 때 그것부터 볼 것.

### 2026-12-07 [가든] — 12-01 그래픽(`● ON` · `NEW`) · 대화 신청 알림 둘을 토스트로

09 가든 줄에 다른 세션들이 적어 둔 두 건(사용자 "세션에 새로운 게 추가됐다, 확인하고 작업").
- **`icon_garden_online.png`**(167×71) — 앱이 폰트로 그리던 `● 접속중` 알약(`_OnlineBadge`, 지움)을 그림으로. 🚨 시안(`달빛가든_좌표값` 12-01판)은
  카드 **오른쪽 위**(845, 526)에 두지만 그 자리는 `1/9`(포스트와 같은 자리, 11-15 사용자 결정)라 겹친다 → 사용자 결정: **`1/9`는 그대로, ON은 이름 줄(국기·PICK 뒤)**.
  `GardenArt.badgeOnline`. 글자가 `ON`이라 일본어판 없음
- **`icon_garden_new.png`**(167×71) — 시안에 자리가 없고 기획서 4장에 규칙이 없다 → 사용자 결정: **들여만 둔다**(`GardenArt.badgeNew`, 화면엔 안 그림)
- **대화 신청 알림 둘 → 토스트**(공통 규칙 §5 "알림은 토스트", 대화방 세션 기록): 보낸 뒤 안내 `showChatRequestSentDialog`(✓ 원·제목·"대화방에서 확인" 상자 팝업) →
  `showChatRequestSentToast`(`gardenChatRequestSent` 한 줄) · [MSG NUM2] `AlertDialog` → **신청 창을 닫고** 토스트(창 위에 띄우면 어두운 막 뒤에 깔린다).
  기획서 4-3도 두 안내를 팝업 그림 없이 문구로만 적었다. ARB `gardenChatRequestSentTitle`·`gardenChatRequestWhere` 지움(ko·ja + gen-l10n)
- 공용 파일: `chat_request_dialog.dart`(대화방과 공용) · `postinfo/` 두 화면(호출 이름만) · ARB
- 확인: 이 PC · DB·8080·에뮬을 **이 세션이 띄움**(22:00, 모두 꺼져 있었다 — 서버 코드는 안 바꿈). `seed_users.py`(옵션 없이)로 오늘 포스트 채움.
  ON은 데모 悠真(`temp-30`)을 소켓에 붙여 확인 — 목 로그인 키를 잠깐 바꿨다가 토큰만 받고 되돌림(`scratchpad` 스크립트, 저장소엔 없음). 이름 줄 `悠真 18 🇯🇵 ●ON … 1/2` 겹침 없음.
  토스트 둘 다 에뮬에서 봄(계정 "나무") — 확인용 신청 2건과 그 계정의 오늘 신청 셈(`daily_usage`)은 지웠다.
  📌 悠真은 사진 4장인데 `1/2` — 올린 사람이 무료라 2장만 공개(기획서 3장)라서 맞다

### 2026-12-07 [대화방] — 세션 재개 · 새 공통 규칙(열 세션 · 드라이브 · 확인 팝업 · 폰트) 대조 · `icon_next` 안 들임
- 이 PC. `pull` 뒤 공통 규칙 바뀐 곳(`/server` 추가 · 달빛톡 드라이브 · `ConfirmDialog`/토스트 · 언어별 폰트 · `PortraitFrame`)을 대화방 화면과 맞대 봤다 — **고칠 것 없음**
  (`fontFamily` 직접 지정 없음 · `View.of`는 상태바 높이만 읽어 `PortraitFrame` 주석대로 괜찮다 · 받은 신청 오류 알림은 이미 스낵바).
- 그래픽 대조(드라이브): 대화방 폴더는 `받은 신청/icon_next.png` 🆕 하나뿐 — 친구와 같은 셀 `>`라 **안 들인다**. 대조 도구 `SKIP_FILES`에 한 줄 → 이제 대화방 줄 없음.
  📝 프로필 새 화면 다섯 곳의 `button_back`이 `scene_talk/application_received/button_back.png`와 바이트까지 같다고 도구가 알린다 — 프로필 몫(그 한 벌을 가리키면 된다).
- 기록만: 공용 `chat_request_dialog.dart`의 알림 팝업 둘(보낸 뒤 안내 · [MSG NUM2])이 아직 따로 그린 `showDialog` — 가든 4-3 흐름이라 09 가든 줄에 적었다.
### 2026-12-07 [친구] — 09 친구 줄에 들어온 기록 셋 정리(`icon_next` · l10n 테스트 · 확인 팝업)
- **`친구방 화면/받은 신청/icon_next.png`**(그 외가 12-07 "새 그림"으로 기록): 새로 온 그림이 아니라 9-19 전달본부터 있던 셀 `>` 화살표다.
  친구 [받은 신청]은 대화방 셀 그대로이고 기획사항 2026-09-19 *"뒤로가기 말고는 대화방에는 화살표가 없음!"* 으로 **안 들인다**(`talk_art.dart` 머리 주석).
  다시 안 뜨게 대조 도구 `tools/spec/compare_ui_delivery.py`의 `SKIP_FILES`에 친구 쪽 한 줄(공용 도구 — 대화방 쪽 같은 그림은 대화방 몫이라 넣지 않고 09 대화방 줄에 메모만).
- **`flutter test` 실패 1**(11-15 `ee7888b` 뒤): 와서 보니 `test/l10n_test.dart`가 이미 새 문구("친구 목록이 가득 차서…", 숫자 없음)로 고쳐져 있었다 — `flutter test test/l10n_test.dart` 9/9.
  🪞 11-15에 내가 문구를 바꾸면서 `flutter test`를 안 돌린 탓이다 — ARB 문구를 바꾸면 `test/l10n_test.dart`도 돌릴 것.
- **확인 팝업 새 모양**(그 외 11-28): 친구해제 확인은 공용 `ConfirmDialog.show`를 부르므로 [네]/[아니요]가 저절로 들어왔다. 코드 변경 없음 · `flutter analyze lib/features/friend` 깨끗(에뮬 눈 확인은 안 함).
- 드라이브 `그래픽 소스/친구방 화면`은 11-14 뒤로 새 파일이 없다 · 기획서 최신 261128의 7장은 261111과 같다(그 외 확인).

### 2026-12-07 [그 외] — 드라이브 12-01~07 그래픽 대조 · 그 외 몫 반영(확인 팝업 카드 그림 · 하단 주메뉴 아이콘) · 나머지는 각 세션 줄에

사용자: *"기획서나 리소스 새로 업데이트된 게 있어?"* → *"카드 그림은 그 크기 고정으로. 그렇게 진행하고 나머지 세션 몫은 각 세션 줄에."*

- 기획서: 새 판 없음(261128 그대로, 11-28 보였던 Word 잠금 파일은 없어짐). 11-28 이후 저장소 커밋 0 — 아무 세션도 새 그림을 안 들였다.
- 대조 도구(반영 전): 같음 405 · 바뀜 4 · 새 그림 83(상당수는 이미 있는 그림의 사본) · 시안 111. 폴더가 하위로 나뉘어 짝 없음 13.
- **확인 팝업**(`팝업창\사진 삭제 팝업`, 12-02): 카드 그림 `frame_popup.png`(942×1059)이 새로 와서 **그 크기 고정**으로(사용자). 코드로 그리던 흰 카드를 걷어냈다. 시안 좌표대로 카드는 화면 **아래쪽**(아래 여백 186 — 11-28엔 가운데였다) · 버튼은 카드 아래에 붙음(아래 135 · 사이 62) · 제목이 있으면 글은 위에서부터, 없으면 칸 가운데 · 글이 길면 글만 줄어듦. 버튼 틀 두 장도 새 판(가장자리만 다듬어짐). 1080×2640으로 찍어 시안과 맞댐: 제목 1521(시안 1521) · 본문 1739(1737) · [네] 1980(1979) · [아니요] 2181(2181). 시험 2건 더함(카드 크기 고정 · 긴 본문).
- **하단 주메뉴**(`달빛가든 화면`, 12-01): 친구 아이콘 74×64 → 116×82 · 프로필 아이콘 56×64 → 84×93 — 갈아끼우고 다섯 탭 좌표를 새 `달빛가든_좌표값.png`대로(나머지 셋은 1~4px). 1080×2640으로 찍어 시안과 같음을 확인. 공용 — **모든 탭 화면이 바뀐다.**
- 대조 도구: `팝업창/사진 삭제 팝업` → `scene_popup` · `포스트 화면/포스트 메인 화면` → `scene_post` 짝 · `KOREAN_NAMED` 비움(전달본이 영문 이름이 됨). 반영 뒤 같음 425 · 바뀜 1(포스트 `button_delete`).
- 남의 몫은 09 §0 각 줄에 기록: 포스트(하위 폴더 넷 · `button_delete` · 앨범 화면 새 그림 넷) · 가든(`icon_garden_new/online`) · 대화방·친구(`icon_next`) · 프로필(새 프로필 UI 일곱 폴더 · `button_finish` · 로그인 7 남·녀 사진 버튼). 상점·채팅창·한마디는 바뀐 것 없음.
- 확인: `analyze` 깨끗 · `flutter test` 56/56. ⚠️ 폰·에뮬이 꺼져 있어 실기기로는 아직 안 봤다.

### 2026-11-28 [서버 연동] — ☁️ 클라우드는 **AWS 서울**로 (텐센트와 가격 비교 뒤 사용자 결정)

공식 가격표에서 직접 읽은 서울 단가(정가, 월 730시간, 2026-11-28):

| 항목 | AWS | 텐센트 |
|---|---|---|
| 서버 2코어·4GB | EC2 t4g.medium $30.4 | CVM SA5.MEDIUM4 $27.1(월 구매) |
| DB 최소 | RDS MariaDB t4g.micro $18.3 · Multi-AZ $37.2 · gp3 $0.131/GB | 서울은 **MySQL만**(MariaDB 관리형 없음) · 이중 노드 1C1G $25.7 |
| Redis 관리형 | ElastiCache t4g.micro $14.0 | **최소 4GB** 주·부 $74.9 |
| 파일 저장 | S3 $0.025/GB | COS $0.017/GB |
| 바깥 트래픽 | $0.126/GB(매달 100GB 무료) | $0.12/GB |
| 묶음 서버 | Lightsail 4GB $24(트래픽 4TB) | Lighthouse 2C4G $8.5(2.5TB) |
| CDN(사진) | CloudFront **매달 1TB·1천만 요청 무료**, 이후 한국 $0.12 · 일본 $0.114, **정액 Pro $15 = 50TB** | EdgeOne 무료는 **이미지·음성 대량 전송 금지**, 유료는 한·일 트래픽을 2.68배로 차감(초과 $0.1185/GB) |

- 결정 이유: 서버 값은 텐센트가 조금 싸지만, 우리는 **사진 많은 채팅 앱**이라 비용의 중심이 사진 트래픽(CDN)이고 거기서 AWS가 크게 싸다 · **MariaDB를 그대로** 쓸 수 있다 · 코드가 이미 S3 SDK.
- 계획: 출시 초기 Lightsail 4GB 한 대에 서버·MariaDB·Redis(Docker) + S3 + CloudFront(월 $25~30) → 사용자가 늘면 DB만 RDS MariaDB, 사진 1TB 넘으면 CloudFront 정액 → 서버 여러 대는 소켓 Redis Pub/Sub 작업 뒤(지금 `SocketRegistry`는 한 대 기준 인메모리).
- 🔜 **사진 주소 바꾸기**: 지금 `S3FileStorageServiceImpl`은 응답마다 새 10분 presigned URL → 같은 사진도 주소가 매번 달라 CDN·앱 이미지 캐시가 안 듣는다. 배포 때 CloudFront 서명 주소 + 만료 시각을 정각 단위로 맞춰 한동안 같은 주소가 나가게.
- 계정: **개인 계정으로 시작해도 된다** — 법인을 세우면 AWS 지원 케이스(Account and Billing → Ownership Transfer)로 계정째 넘긴다. 루트 메일은 개인 메일 말고 넘길 수 있는 전용 주소, 평소 작업은 루트가 아닌 IAM 사용자로. 한국 계정의 판매자는 AWS Korea LLC(세금계산서는 세금 설정에 사업자등록증).
  스토어 계정은 따로다 — 애플(D-U-N-S, 몇 주 걸릴 수 있음)·구글 플레이 모두 개인 → 조직 전환이 있지만, 출시 전에 법인이 생기면 처음부터 조직으로 여는 편이 낫다(스토어에 판매자 이름이 보인다).
- 아직 만든 클라우드 자원 없음 · 코드 변경 없음.

### 2026-11-28 [그 외] — ☁️ 새 세션 `/server`(서버 연동) — 외부 서버 배포 · 실제 소셜 로그인

사용자: *"제대로 된 서버 연동을 하고 싶다 — 외부 서버(AWS·텐센트 등)와 구글·애플·라인·카카오 연결을 작업할 세션."* 이름은 그 외가 `/server`로 지었다.

- `.claude/skills/server/SKILL.md` 🆕: 범위(배포 · `application-prod.yml` · 서버 `auth/social/` · 클라 `auth/data/social/` · 네이티브 SDK 설정 줄) · 경계(화면은 `/profile`, 영수증은 `/shop`, 번역 키는 `/chat`) · 규칙(비밀값은 저장소 밖 · 돈 드는 일·공개는 사용자 확인 뒤 · **목 로그인은 남긴다** · 8080은 local 그대로).
- 공통 규칙 §1 표에 한 줄(세션은 **열**) · §4-1 공용 파일 표에 네이티브 설정·`app_config`와 `features/auth/`(프로필 ↔ 서버) 두 줄 · 09 머리·§0에 `/server` 줄 · 프로필 줄에 "SDK 2단계는 `/server`로" 기록 · README.
- 예전 메모 "인프라는 서버 개발자가"(04 §307 · 10 §427)는 그대로 두고, 이 세션 스킬에 "2026-11-28 사용자가 이 세션에서 하기로 함 — 바깥 사람과 나눌지 확인"을 적었다.

### 2026-11-28 [그 외] — 기획서 **261128**을 최신으로 — 3~10장은 261111과 같다(전체 diff)

드라이브 `기획서`에 `달빛톡 기획서_261128.docx`(11-28 12:08, 353,080,077바이트)가 올라왔는데 공통 문서는 아직 261111을 최신으로 적고 있었다.

- `diff_docx_text.py 261111 261128`: 바뀐 줄 129개가 **두 덩어리뿐** — ① 2장 로그인 통째로(2-1 사용자 인증 · 2-2 프로필 생성 STEP1~7 · 메시지 NUM1~17) ② 3-1 한 줄 "[포스트 앨범 패스]" → "[포스트 앨범]". `--media`: 그림 38 → 40장, 앞쪽(2장) 다섯 장이 바뀜. 프로필 세션의 대조(07 §4 11-28 [프로필])와 같은 결과.
- 고친 곳: 공통 규칙 §3(정본 261128 · 바뀐 것 · ⚠️ Word 잠금 파일 `~$톡 기획서_261128.docx`가 보였다 — 고치는 중일 수 있음) · 07 §1(판 흐름·기획 줄) · 09 머리(최신 판 · 옛 "서버 꺼짐" 줄 → 확인 명령) · 09 §0 가든·대화방·친구·채팅창·상점·달빛 한마디 줄에 **"261128 — 이 장은 같다"**. 포스트(3-1 한 줄)·프로필(2장)은 그 세션이 이미 기록.

### 2026-11-28 [그 외] — 🪟 공용 확인 팝업(`ConfirmDialog`)을 그래픽 소스 `팝업창`대로 — [네]/[아니요] · [확인] 한 버튼 · 한·일

사용자: *"`팝업창`이 추가됐다 — 이 프로젝트에서 계속 쓸 확인 팝업. 보통 네·아니요 둘, 상황에 따라 확인 하나. 한·일 문구 모두."*

전달본 `팝업창`(11-26): `팝업창 버튼틀_검정.png`·`_흰색.png`(742×139, **글자 없는 버튼 틀** — 한글 이름이지만 리소스) + 시안 `사진 삭제 확인 팝업.png`(1080×2640).

| 무엇 | 어떻게 |
|---|---|
| `lib/shared/widgets/confirm_dialog.dart` | **다시 그림** — 흰 카드(코드, 폭 937 · 모서리 58) · 제목 78(굵게) · 본문 65 · 버튼 틀 그림 위에 폰트 68. `show()` = [네] 검정 / [아니요] 흰색 → `bool` · 🆕 `alert()` = [확인] 하나. 바탕 검정 40%. 창이 낮으면 통째로 줄인다(스크롤 없음) |
| `assets/images/scene_popup/` 🆕 | `button_popup_black.png` · `button_popup_white.png`(전달본 이름을 영문으로) · `pubspec.yaml` 한 줄 |
| ARB | 🆕 `commonYes`(네 / はい) · `commonNo`(아니요 / いいえ). [확인]은 기존 `commonConfirm`(확인 / 確認) |
| `tools/spec/compare_ui_delivery.py` | `KOREAN_DIRS`에 `팝업창` → `scene_popup` · 🆕 **`KOREAN_NAMED`**: 한글 이름인데 리소스인 파일 → 저장소 영문 이름(시안 건너뛰기보다 먼저 본다) |
| `test/confirm_dialog_test.dart` 🆕 | 네→true · 아니요→false · 바깥→false · はい·いいえ · 이름 바꿔 넣기 · alert 확인/確認 · 낮은 창에서 안 넘침 — 8건 |

- 시안과 맞대 봄: 시험 안에서 Noto 폰트로 1080×2640에 그려 픽셀을 쟀다 — 카드 위→제목 127(시안 124) · 제목→본문 147(147) · 본문 폭 642(640) · 본문→버튼 186(188) · 버튼 사이 65(65) · 아래 136(137). 한·일 × 두 버튼·한 버튼 넷을 눈으로 확인.
  ⚠️ 시안의 카드는 화면 가운데보다 조금 아래(중심 y≈1480)인데 **가운데**로 뒀다 — 어느 화면에서 떠도 같게.
- **이미 쓰던 곳은 자동으로 새 모양**: 포스트 사진 삭제·공유 확인(`home_screen`) · 채팅창 나가기(`chat_screen`) · 친구 포스트(`friend_post_screen`). 버튼이 [취소]/[확인] → [네]/[아니요]로 바뀐다.
  포스트 사진 삭제는 시안대로 **제목 「사진 삭제」**를 달아야 한다 — 포스트 몫이라 09 §0에 기록만. 프로필 `profile_notice_dialog`(한 버튼)도 `alert()`로 바꿀 수 있다고 기록.
- 따로 그림이 있는 팝업(상점 구매 완료·대화/친구 신청 한마디·신고·차단 등)은 그대로 — 공통 규칙 §5에 "새 확인 팝업은 이것으로" 규칙을 넣었다.
- 확인: `analyze` 깨끗 · `flutter test` 54/54 · 대조 도구 `팝업창` 둘 **같음**. ⚠️ 실기기에서는 아직 안 눌러 봤다.

### 2026-11-28 [그 외] — 📂 기획 자료 정본을 **구글 드라이브 "달빛톡" 폴더**로 · `D:\Plan_Chat` 지움

사용자가 구글 드라이브 데스크톱 앱(`G:`)을 깔고, 공유받은 "달빛톡" 폴더에 바로가기를 달았다 →
`G:\.shortcut-targets-by-id\16J-v7zLfufEWJm6ywqeqlbo6QMvFoEE4\달빛톡\`(`기획서\` · `그래픽 소스\` — `D:\Plan_Chat`과 같은 구조). **이제 이 폴더가 정본**(사용자 결정).

- 비교(이름·크기): 기획서 260906·261011·261101·261111은 같음 · **260919·261002는 드라이브가 재업로드판**(D:는 옛 판) ·
  그래픽은 **로그인 화면만 다름** — 드라이브에 `0. 이용약관 및 개인정보처리 방침 동의`(10장) 새 화면, 5·6번 순서 바뀜(`5. 닉네임` · `6. 자기 소개`), `7. 프로필 사진` 새 그림.
- 바꾼 곳: 공통 규칙 §1 머리(경로·스트리밍·`.gdoc` 주의 · "달빛톡 드라이브"라는 말) · §2 대조 명령 · §3 기획서 정본 · §6 기기별 경로 · 스킬 여덟의 `D:\Plan_Chat\…` → `달빛톡 드라이브\…` · README · 07 §1 · 09 머리 · `tools/README` · **`compare_ui_delivery.py` 기본값 = 드라이브**(이제 인자 없이 돌린다).
- 확인: 대조 도구를 드라이브로 돌림 — 같음 **396** · 다름 0 · 공용 다름 0 · 새 그림 33(대부분 로그인 0·5·6·7) · `KOREAN_DIRS` 짝 없음 3(로그인 0·5·6 — 프로필 몫). 09 §0 프로필·상점 줄에 기록.
- 🗑 `D:\Plan_Chat` 지움(휴지통) — 드라이브에 없던 것은 이름만 바꿔 둔 `frame_primealbum_kr.png` 두 장뿐(드라이브엔 원래 이름 ` copy`로 있다).
- 메모리도 맞췄다(`planning-source-google-drive` 새로).

### 2026-11-21 [그 외] — 🖥 넓은 창에서는 세로 화면을 가운데 상자로 (`PortraitFrame` · 10 §0-9-3)

사용자: *"태블릿·폴드도 세로로, 가로는 너무 힘들다"* → **세로 레이아웃 하나만** 유지하고, 넓은 창은 **앱이 직접 그리는 레터박스**로.
(안드로이드 16부터 폭 600dp 이상에서는 세로 고정이 무시돼 "무조건 세로"는 불가능 — 게임 카테고리만 예외)

| 무엇 | 어떻게 |
|---|---|
| `lib/shared/widgets/portrait_frame.dart` 🆕 | 창이 **9:16보다 넓으면** 폭 = 높이 × 9/16 상자를 가운데 · 양옆 `AppColors.night`. 상자 안 `MediaQuery` 크기(+좌우 안전 영역 0)를 상자로 바꿔 **모든 화면·시트·팝업이 폰과 같게** 그려진다 |
| `lib/app/app.dart` | `builder`의 `Theme` 안에 `PortraitFrame` — 공용, 모든 화면이 따라온다 |
| `test/portrait_frame_test.dart` 🆕 | 폰 20:9·16:9 그대로 · 가로 태블릿 2560×1600 → 900 · 폴드 안쪽 1812×2176 → 1224 · 노치는 상자 밖 — 5건 |

- **폰은 바뀌는 것 없음**(20:9 ≈ 0.45, 16:9 = 0.5625 — 상자 조건에 안 걸린다).
- 확인: `analyze` 깨끗 · `flutter test` 42/42 · **에뮬 화면 크기를 바꿔 눈으로**(별도 패키지 `…fframe`, 끝나고 지움): 가로 태블릿 2560×1600·320dpi, 폴드 안쪽 1812×2176·420dpi 모두 포스트 화면이 가운데 서고 하단 메뉴까지 보임. 에뮬 크기는 `wm size/density reset`으로 되돌렸다.
- 🚨 **앞으로 화면 코드에서 실제 창 크기(`View.of(context)`의 크기)로 배치하지 말 것** — 상자 밖 크기를 본다. `MediaQuery.sizeOf`·`DesignCanvas.scaleOf`는 상자 기준이라 그대로 쓰면 된다. 상태바 높이(`padding.top`)는 같아서 지금처럼 써도 된다.
- 남은 것(다듬기, 급하지 않음): 양옆을 단색 대신 배경 그림 흐리게? · 세로로 조금 넓은 화면(폴드 안쪽)에서 띠 없이 채우는 **앵커 대응**은 화면별 일 — 각 콘텐츠 세션 몫.
- 못 본 것: 실제 태블릿·폴드 기기 · 회전/접기 중 입력·스크롤 유지(Tier 3 시험 항목) · 채팅창(키보드) 같은 화면별 확인.

### 2026-11-21 [그 외] — 구글 플레이 조사: 수수료 프로그램은 나중 · 큰 화면은 **가운데 세로 화면**으로 · 출시 정책 목록 (10 §0-9)

사용자가 *"피처드·레벨업처럼 수수료를 줄이거나 마케팅을 해 주는 프로그램 중 이 앱이 할 수 있는 것"* 을 물었다. 구글 공식 페이지로 확인해 **[10 §0-9](10-open-questions.md)** 에 정리했다.

- **수수료**: 구독 항상 10% · 연 첫 100만 달러까지 전부 10%(2026 개편, 일본 09-30 · 한국 12-31). **Level Up은 게임 전용**, 앱은 **Apps Experience** — 할인은 100만 달러 넘는 단건 결제에만, 요건에 **Jetpack Compose**·**Adaptive Tier 2**가 있어 Flutter·세로 고정 앱은 못 맞춘다 → **안 한다.**
- **대체 결제·웹 결제 링크**는 구글 결제 수수료가 빠진다 → 상점 결제는 **두 갈래를 꽂을 수 있게** 설계해 둘 것(`/shop` 줄에 기록).
- 🚨 **큰 화면**: 안드로이드 16 + 최신 API면 폭 600dp 이상(태블릿·펼친 폴드)에서 **세로 고정이 무시된다**. 지금 배율이 `화면 폭 ÷ 1080`이라 넓은 화면에서 **세로로 넘쳐 아래가 잘린다.**
  사용자 확인: **세로 고정 유지 + 넓은 화면에서는 세로 비율 상자를 가운데**(양옆 배경) → Tier 3 수준. 태블릿 전용 레이아웃(Tier 2)은 안 한다. ⏳ **미구현** — "그 외" 몫.
- 출시 정책: **앱 안 계정 삭제가 없다**(구글·애플 필수) · 데이터 보안 양식 · 연령 등급 18+ · Play Age Signals API · 🚨 일본 **出会い系サイト規制法**(경찰 신고·연령 확인 의무 가능 — 법률 검토 먼저).
- 코드는 안 바꿨다. 기록: 10 §0-9 · 07 §1-4 · 09 §0(그 외 · 상점 줄) · 공통 규칙 §5(세로 고정 줄).

### 2026-11-21 [그 외] — 🔤 폰트를 언어별로: 한국어 Noto Sans KR · 일본어 Noto Sans JP (Pretendard와 비교 후 사용자 결정)

그때까지 앱에 넣은 폰트가 없어 **기기 기본 폰트**로 그렸다 — 기기마다 모양이 달랐다(삼성은 사용자가 바꾼 글꼴까지 따라감).
사용자가 두 후보를 **실제 빌드로 비교**해 보고 Noto Sans를 골랐다.

**비교 방법**(별도 worktree `D:\pc_font`, main은 안 건드림): 폰트만 다른 두 벌을 빌드 — ① Pretendard + Pretendard JP ② Noto Sans KR + Noto Sans JP.
둘 다 굵기 조절형(variable) 한 파일씩. 패키지 이름을 `…fpre`·`…fnoto`로 바꿔 원래 앱 옆에 깔고 한·일 × 포스트·가든·대화방·상점(부스트·프라임)·프로필을 찍었다.

| 빌드(출시 arm64 APK) | 크기 | 폰트 없음 대비 | 폰트 파일(원본 → APK 안 압축) |
|---|---|---|---|
| 폰트 없음 | 58.6 MB | — | — |
| ① Pretendard | 68.5 MB | +9.8 MB | KR 6.7 → 3.0 · JP 13.1 → 6.9 |
| ② **Noto Sans** ✅ | 69.8 MB | **+11.2 MB** | KR 10.4 → 5.3 · JP 9.6 → 5.9 |

- 차이: Noto가 글자 폭이 조금 넓고 둥글다. **일본어 포스트 머리 안내 문구**가 Noto에서 더 길게 나가 배경 그림(카메라)에 걸친다 — 포스트 몫, 09 §0에 기록.
- 확인: Flutter 3.44에서 variable 폰트의 굵기 축이 `FontWeight`를 따라간다(400/800 폭이 다르게 측정됨 · 스샷에서도 진짜 굵기).
- 비교 이미지: `build/font_compare/`(저장소 밖 · `flutter clean`이면 지워진다).

**적용**(공용 파일 — 모든 화면 글자가 바뀐다)

| 파일 | 내용 |
|---|---|
| `assets/fonts/NotoSansKR.ttf` · `NotoSansJP.ttf` · `OFL.txt` | Google Fonts 저장소(ofl/notosanskr · notosansjp)의 variable 판. 라이선스 OFL |
| `pubspec.yaml` | `fonts:` 가족 둘 — `AppKo` · `AppJa` |
| `lib/app/theme/app_theme.dart` | `darkFor(languageCode)` — ko: `AppKo`(대신 `AppJa`) · ja: `AppJa`(대신 `AppKo`). `dark`는 `darkFor('ko')` |
| `lib/app/app.dart` | `builder`에서 지금 언어로 `Theme`을 다시 씌움 |
| `lib/main.dart` | `LicenseRegistry`에 OFL 등록(폰트와 함께 배포해야 하는 조건) |

- 코드의 `TextStyle` 243곳 중 `fontFamily`를 직접 쓴 곳이 **0**이라 위 한 군데로 전부 바뀐다. 앞으로도 직접 쓰지 말 것(공통 규칙 §5 · 14 §3).
- 확인: `analyze` 깨끗 · `flutter test` 37/37. ⚠️ **main 빌드를 기기에서 눈으로는 안 봤다**(비교 빌드에서 같은 방식으로 확인) — 각 콘텐츠 세션은 다음 확인 때 **글자 넘침**을 볼 것.
- ⚠️ 작업 중 **공용 에뮬(Pixel_10)이 13:07~13:14 사이에 꺼졌다** — 둘째 에뮬을 띄우려다 실패한 때·빌드 중과 겹친다(원인 미확인). 다시 켜고 원래 앱을 앞에 띄워 두었다.

### 2026-11-28 [프로필] — 실기기(S20)에서 나온 문제 넷: STEP 6·7 머리 잘림 · 자기소개 자판·상자 늘리기 · 사진 칸 맞춤 · X 없앰

1. **STEP 6·7 머리 왼쪽이 잘림** — 짧은 화면에서 위쪽 판을 줄일 때(`fitFor`) 줄인 판의 **폭**까지 좁아져 가운데로 몰렸고, 그 바깥 `Stack`에 깐 보라 머리 배경이 오른쪽으로 밀려 왼쪽에 흰 띠가 생겼다 → `_fitted`가 늘 화면 폭으로(`SizedBox(width)` 안에서 `FittedBox`).
2. **자판이 금방 사라짐** — 자판이 올라오면 `MediaQuery.padding.bottom`이 0이 되어 판 크기를 다시 셌고, `_fitted`가 줄이기 ↔ 안 줄이기로 **다른 나무**를 돌려주며 입력칸이 새로 만들어져 포커스를 잃었다 → 자판과 무관한 `viewPadding`을 쓰고, `_fitted`는 늘 같은 나무(`SizedBox` + `FittedBox`).
   **상자 늘리기** — STEP 6을 STEP 4처럼 `STEP 6` 배지 아래(990)부터 스크롤 칸으로(질문 포함). 상자 그림을 **9조각으로 늘여** 깐다(`sliced_art.dart` `SlicedArt` — `canvas.scale` + `drawImageNine`, 함정 #94). 최소 높이는 시안(621), 글이 늘면 커진다. 자판이 `<` `>` 칸보다 더 올라오면 그만큼 스크롤 칸 아래를 줄여 입력 줄이 자판 위로 보이게(`OnboardingFrame` body 모드).
3. **사진이 점선 칸과 안 맞음** — 사진을 점선 그림 자리 그대로(282,1280 · 510×708), 모서리 둥글기 **60**(그림 실측)으로. 사진이 있으면 점선 그림은 그리지 않는다.
4. **X 버튼 없앰** — 바꾸려면 사진을 다시 누른다(사용자 2026-11-28). `button_deletephoto.png`는 저장소에 두되 안 쓴다.
**검증**: `analyze` 깨끗 · 에뮬: STEP 7 머리 전폭 · 사진이 칸에 둥글게 꽉 참(점선·X 없음) · STEP 6 긴 글 → 상자 늘어남·칸 안 스크롤·자판 유지(`mInputShown=true`).
📱 **실기기(S20) 재확인 못 함** — 설치는 했지만 폰 화면이 잠겨 있었다. 특히 2번(진짜 자판)은 폰에서 볼 것.

### 2026-11-28 [프로필] — STEP 2 생년월일 기본값 2000/01/01 · 실기기(SM-G981N) 설치

- **처음엔 2000/01/01이 채워져 있고 `AGE`도 보인다**(사용자 2026-11-28). 칸을 누르면 여덟 자가 통째로 골라져 첫 숫자부터 새로 쓴다(안 그러면 8자 제한에 걸려 지워야만 고칠 수 있다). 다 지우고 `>`면 MSG4
- 🐛 `AGE`가 안 보이던 것 고침 — 오늘 머리 배경을 줄이지 않게 감싼 바깥 `Stack`이 기본값(잘라 냄)이라 판 높이 아래의 `AGE`(1650~)가 잘렸다 → `Clip.none`
- 📱 새 실기기 **갤럭시 S20(SM-G981N, `R3CN20QDGRT`)** — `adb -s R3CN20QDGRT reverse tcp:8080 tcp:8080` 후 `--dart-define=API_BASE_URL=http://localhost:8080` 디버그 빌드. 보안 폴더(user 150)가 있어 `pm list packages`는 권한 오류가 나지만 설치는 된다

### 2026-11-28 [프로필] — 기획서 261128 반영(사용자 답 13건, 10 §0-10) · 관심사 표 일본어 · 가입 이어 하기

**사용자 결정**(10 §0-10 표): 약관 화면 유지 · **알림은 토스트**(양식 나중) · **문구: UI 글은 시안, 토스트·팝업 글은 기획서**(공통 규칙 §5) ·
국가 미리 고르기 유지 · 관심사 **0개 가능**(MSG9 팝업) · 자기소개·사진 **기획서대로**(MSG16·17 팝업, 자기소개 2자) · 닉네임 **10자까지**(MSG10 "미만"은 오타) ·
**애플 로그인은 안드로이드에도** · 닉네임 변경은 새 프로필 UI와 함께 나중 · 관심사 일본어는 표에서.

| | |
|---|---|
| 문구 | MSG1~17을 기획서 문구로 — ARB `onboardingMsg*`(한·일, 일본어는 세션 번역). STEP1 MSG2 · STEP2 빈칸 MSG4 / 18세 미만 MSG3(없는 날짜는 앱 문구) · STEP3 MSG5·6·7 · STEP4 넷째 MSG8(토스트) · STEP5 빈칸 MSG14 / 길이 MSG10 / 특수문자 MSG11 / 중복 MSG12 / 금지어 MSG13 · STEP6 300자 MSG15. 옛 `onboardingInterestRequired`·`onboardingResidenceDetailRequired` 지움 |
| 확인 팝업 | 공용 `ConfirmDialog.show`(그 외 세션 11-28) — STEP4 0개 MSG9 · STEP6 빈칸 MSG16 · STEP7 사진 없음 MSG17. [네]면 넘어간다. STEP6 1자면 *"자기소개는 2자 이상 작성해 주세요."*(기획서에 문구가 없어 앱 문구) |
| 닉네임 | 서버 `GET /profile/nickname:check`가 **`reason`**(ErrorCode 이름)을 함께 준다 — MSG11·12·13을 가르려고. 서버 형식 검사 **2~10자**로(전엔 1~10). 앱 `ProfileApi.nicknameUnavailableReason` |
| MSG1 | 영구 정지 문구를 ARB로(한·일) — 세션이 `SessionState.bannedError`를 두고 로그인 화면이 바꿔 보인다 |
| 애플 | 로그인 버튼 셋 고정(카카오/라인 · 애플 · 구글) — 안드로이드 릴리스에도. 🚧 진짜 애플 로그인(안드로이드는 웹 방식: Services ID + 돌아올 주소)은 SDK 2단계 |
| 관심사 | 표 13:14판에 일본어 칸 — `tools/spec/gen_interest_catalog.py` → 생성 파일 `interest_catalog.dart`(한·일 모두 표). 세션 임시 번역은 걷었다 |
| 이어 하기 | `OnboardingDraftStore` — 앱 전용 폴더에 JSON + 사진 PNG, **계정(user id)별**. 값이 바뀔 때마다·단계에 들어올 때마다 적고(라우터가 `enterStep`), 약관 화면이 열릴 때 `resume()`으로 되살려 그 단계로 보낸다. 가입을 마치면 지운다. 세션 상태에 `onboardingUserId`(로그인 응답 id) |

**검증**: `analyze` 깨끗 · `flutter test` 54/54 · 서버 `gradlew test` 통과 · 8080 재기동(이 세션 것, 마이그레이션 없음) ·
에뮬: STEP1 MSG2 · **앱이 닫혔다 다시 열리자 STEP 2로 바로**(성별 유지) · STEP2 MSG4 · STEP4 0개 → MSG9 팝업 → [네] · STEP5 MSG14 · MSG10 · STEP6 빈칸 → MSG16 팝업 · 1자 → 2자 안내 · STEP7 사진 없음 → MSG17 팝업. 가입은 끝내지 않아 계정은 가입 전 그대로.
⚠️ 못 본 것: 로그인 화면의 애플 버튼(시험 계정이 온보딩 중이라 로그인 화면이 안 뜬다 — 코드는 조건만 뺐다) · 닉네임 MSG11·12·13(서버 판정 — 중복은 실제 쓰는 닉네임으로 볼 것).

### 2026-11-28 [프로필] — 기획서 **261128** 대조(2장 새로 씀) · 관심사 **39종** · **V36**

**기획서 261128**(달빛톡 드라이브 `기획서`, 11-28 12:08): 261111과 비교 — **2장 로그인 통째로**(2-1 사용자 인증 · 2-2 프로필 생성 STEP1~7 · 메시지 NUM1~17) + 3-1 문구 한 줄("[포스트 앨범 패스]" → "[포스트 앨범]", 포스트 세션 몫 → 09 포스트 줄에 미반영 기록). 8장은 그대로.
구현과 다른 곳 13건 → **10 §0-10**(작성 중 단계 이어 하기 없음 · 약관 화면이 기획서에 없음 · 메시지창 vs 토스트 · 문구 · STEP4 "최소 1개" ↔ MSG9 "이대로 진행?" 모순 · 자기소개 최소 2자·확인 창 · 사진 없음 확인 창 · 프로필에서 닉네임 변경 없음 · 닉네임 10자 "이내/미만" 모순 · 안드로이드 애플 · MSG1 일본어 · 관심사 일본어).

**관심사 39종**(기획서 2-2 STEP4 "목록은 첨부 interest_category_options"):
- `ProfileCatalog.interestGroups` = 8묶음(TRIP · ART · READING · MUSIC · CREATION · HEALTH · FOOD · HOBBY) 39종, 코드 `INT001`~`INT039`(표 그대로). 이름은 카탈로그의 한·일 칸 — **일본어는 표에 없어 세션이 임시로 붙였다**. 옛 ARB 문구 41개(`interest*` 37 · `interestGroup*` 4) 지움
- 묶음 아이콘 = 표의 `1단계_이미지 파일`(`InterestGroup.art`, 규격 `OnboardingArt.groupIconSizes`) — 11-21에 임시로 붙인 짝(취미 ← 게임 패드 …)은 걷었다
- **V36**: 옛 37종 → 가까운 새 코드(`TRAVEL` → 해외여행 INT001 · `KPOP`·`JPOP` → 팝 INT017 …), 짝이 없는 15종(재테크·IT·축구 …)은 지움, 겹치면 하나만. 앱도 옛 코드를 읽는다(`legacyInterestCodes`)
- 가든 `GardenArt.interestArt`의 영화 키를 `MOVIE` → `INT006`으로(가든 파일, 키만 — 안 옮기면 가든·친구 포스트의 영화 칩 그림이 사라진다)
- 데모(`seed_users.py`·`demo_friend.sql`)·검증(`verify_profile.py`) 코드도 새 코드로
**검증**: `analyze` 깨끗 · `flutter test` 46/46 · 8080 재기동(이 세션 것) → **V36 적용**, DB에 옛 관심사 코드 0 · 에뮬 STEP 4: 8묶음·아이콘이 시안(여행·외출 → 문화·예술 …)대로.

### 2026-11-28 [프로필] — 거주(활동) 지역 **3단계**(국가 → 지역 → 세부 지역) · **V35**

| | |
|---|---|
| 목록 | 드라이브 `region_options.xlsx`(고친 판)에 **코드 칸 둘**(`region_code` `KR01`·`JP13` · `subregion_code` `KR01-01`)을 더해 올렸다 — 표 순서가 바뀌어도 저장값이 흔들리지 않게. `tools/spec/gen_region_catalog.py`가 표 → `region_catalog.dart`(생성 파일, `ProfileCatalog`의 part). 한국 17·229 / 일본 47·240(일본 지역 코드는 都道府県 코드와 같다). 이름은 표의 한·일 칸 — 옛 도시 문구 20개(ARB `city*`)는 지웠다 |
| 저장 | **세부 지역 코드** 1곳(활동 지역 = 가입 때 고른 세부 지역). 서버는 코드를 검사하지 않는다(문자열) |
| V35 | 옛 도시 코드 20개(`KR_SEOUL` …) → 새 코드. 표에 그 도시가 세부로 있으면 세부(`JP_OSAKA` → `JP27-01`), 광역 도시는 지역(`KR_SEOUL` → `KR01`). 앱은 둘 다 읽는다 + `legacyRegionCodes`로 옛 코드도 읽는다(다른 기기 DB 대비) |
| 표시 | `regionLabel` = 지금처럼 "나라, 지역"(가든·대화방·친구·프로필 보기 — 다른 세션 화면은 손대지 않았다) · `cityLabel` = 가장 자세한 이름(세부 → 없으면 지역) · `fullLabel` = "지역 세부"(새로). 🔜 남이 보는 프로필이 세부까지 보이게 바뀌면 `fullLabel`로 |
| STEP 3 | 거주 지역 = 지역 목록, 세부 지역 = 그 지역의 목록. 나라를 바꾸면 지역·세부, 지역을 바꾸면 세부를 비운다. 지역 전에 세부를 누르면 *"거주 지역을 먼저 선택해 주세요"* · 셋 다 골라야 넘어감(*"세부 지역을 선택해 주세요"*) |
| 프로필 | [작성하기] 활동 지역 시트: 국가 탭 → 지역 칩 → 세부 지역 칩(1곳, 넘으면 팝업 그대로). 칩이 한 줄을 꽉 채우던 것(`Container.alignment`) 고침 |
| 도구 | 데모(`demo_friend.sql`·`demo_talk.sql`·`seed_users.py`)·검증(`verify_profile.py`)의 옛 코드도 새 코드로 |

**검증**: `analyze` 깨끗 · `flutter test` 46/46(지역 전 항목 한·일 이름 · 옛 코드 읽기 테스트) · 이 PC 8080 재기동(이 세션이 띄운 것) → **V35 적용**, DB 옛 코드 전부 바뀜 · 에뮬: STEP 3 세부 먼저 → 안내 · 부산광역시 → 영도(새로 넣은 곳) → 가입 → DB `KR04-16` · 프로필 탭 칩 "영도" · 시트 부산광역시 → 세부 칩. 확인 뒤 시험 계정은 가입 전으로.

### 2026-11-28 [프로필] — 거주 지역 표 검토 · 고친 표를 드라이브에(`region_options.xlsx` — 처음엔 `_fixed`로 올렸고 그 외 세션이 원본 이름으로 덮어씀)

드라이브 `로그인 화면/3. 거주 지역 선택 화면/region_options.xlsx`(13:06판 — 한·일 이름 칸 7개) · `4. 관심사 등록 화면/interest_category_options.xlsx`(8묶음 39종, `INT001`~) 읽음.
**사용자 결정(2026-11-28)**: ① 세부 지역 이름에 '구'가 섞여 있으면 **뗀다** ② 표의 빠진 곳·겹친 곳은 **세션이 고쳐 드라이브에 올린다**
③ 🚨 **남에게 보이는 프로필도 나중에 바뀌어 세부 지역(3단계)까지 다 보여 준다** → 저장도 3단계까지 해야 한다.
**고친 표**(원본은 그대로, 같은 폴더에 새 파일 · 시트 `수정 내역`에 80건): 한국 지역 17 · 세부 229 / 일본 지역 47 · 세부 240.
- 표기 11: 한국 세부 지역 끝의 구·군·시를 뗐다(수성구 → 수성, 달성군 → 달성, 제주시 → 제주 …, 일본어 표기도). 떼면 한 글자가 되는 중구·동구·서구·남구·북구는 그대로 — '군'·'시'도 같은 이유로 함께 뗐다(판단)
- 삭제 8: 충남 "세종 인근"(지역 이름이 아님) · 겹침 — 東京 八王子·町田(多摩地域 안) · 大阪 東大阪(河内 안) · 福岡 筑後(久留米와 겹침) · 北海道 道央·道北·道南(札幌·旭川·函館과 겹침)
- 추가 61: 서울 성북·중랑 · 경기 11곳(오산 … 연천, 광주는 경기도 광주시) · 부산 영도 · 전남 영암 · 일본 46현에 `その他/기타`(대표 도시만 있어 그 밖에 사는 사람이 고를 곳이 없다. 東京은 셋으로 빈틈이 없어 뺌)
- 같은 이름(중구 6곳 · 강서 2 · 고성 2 …)은 지역이 달라 그대로 — 앱 코드는 **지역과 묶어** 만들 것
**지금 STEP 3**: 세 줄 순서(국가 → 거주 지역 → 세부 지역)와 "나라를 바꾸면 지역을 비운다"는 있지만, 지역 목록은 옛 2단계(한국 11 · 일본 9 도시)이고 **세부 지역은 "준비 중"** — 표가 들어오면 지역을 바꿀 때 세부도 비우고, 위 단계를 안 고르면 아래를 못 누르게(이유를 말한다) 맞춘다.

### 2026-11-28 [프로필] — 온보딩 끝까지: 약관 동의 · STEP 5 닉네임 · 6 자기소개 · 7 사진(+ 사진 편집) · **V34**

**받은 것**(달빛톡 드라이브 `그래픽 소스\로그인 화면`): `0. 이용약관 및 개인정보처리 방침 동의`(새) · `STEP 4` 배지 · **5·6 순서가 바뀜**(5 닉네임 · 6 자기소개) · 7 사진(시안 넷: 등록 전 · 사진 추가 창 · 사진 편집 · 등록 후).
**사용자 결정(2026-11-28)**:
1. STEP 배지는 **일곱 다 그림** — 코드로 그리던 `STEP 4` 알약은 지웠다
2. STEP 7 사진은 **자유 사진**(`main_photo_key`, 미리 보기 큰 칸)
3. 자기소개·사진은 **비워도 넘어간다** — 추후 바뀔 수 있다
4. 약관 본문(`>`)은 **추후 준비** — 지금은 "준비 중" 토스트
5. 광고성 정보 수신(선택)은 **서버에 자리** — V34
6. 사진 편집 제목 "사진 수정하기"는 **글자**
7. 사진 편집은 흔한 방식 — **원하는 부분을 확대·이동해 맞춘 뒤 그 부분만 저장**

| | |
|---|---|
| 흐름 | 타이틀 → **약관 동의** → STEP 1~4 → **5 닉네임 → 6 자기소개 → 7 사진** → `>`로 가입 끝 → 포스트. 라우터 시작점이 약관(`/onboarding/terms`) |
| 약관 | `terms_step_screen.dart` — 흰 화면, 로고 그림(한·일) · 네 줄(전체 · 이용약관 · 개인정보 · 광고성) · 안내 문단 · [다음]. 전체동의는 셋을 함께, 셋 다 켜지면 저절로 켜짐. 필수 둘이 꺼져 있으면 [다음]은 연보라 그림, 눌러도 이유(토스트) |
| STEP 5 | `nickname_step_screen.dart` — 입력칸 그림 위 글자, 오른쪽 **남은 글자 수**(10→). `>`: 2~10자 → 서버 `nickname:check`(형식·중복·금지어, 이유는 `ErrorCode` 문구). 자판이 올라와도 안내 셋까지 보이게 판을 올린다(`keyboardLimit` 1720) |
| STEP 6 | `intro_step_screen.dart` — 상자 그림 안에 안내 다섯 줄(쓰기 시작하면 사라짐) · 여러 줄 입력(상자 안 스크롤) · 남은 글자 수 300→. 300자(코드포인트) 넘기면 잘라 내고 토스트(프로필과 같은 문구) |
| STEP 7 | `photo_step_screen.dart` — 점선 칸 → **[프로필 사진 추가] 창**(`photo_pick_sheet.dart`, 앨범/카메라) → **[사진 수정하기]**(`photo_crop_screen.dart`) → 칸에 사진 + 오른쪽 아래 `X`로 지움. `>` = `submitProfile` |
| 사진 편집 | 2:3 틀은 가만히, 사진을 끌어 옮기고 두 손가락으로 키운다(1~5배). 사진은 늘 틀을 빈틈없이 덮는다. [등록하기] → 틀 안만 `dart:ui`로 잘라 **PNG(가로 최대 1080)**. 화면이 짧으면 틀이 줄어든다(스크롤 없음) |
| 저장 | `submitProfile`: `POST /profile`(+ 약관 셋) → 지역 → 관심사 → 자기소개(있으면) → 자유 사진(있으면, `image/png`) → 세션 전환 |
| 서버 | **V34** `users.terms_agreed_at` · `privacy_agreed_at` · `marketing_agreed` · `marketing_agreed_at`. `POST /profile`이 `termsAgreed`·`privacyAgreed`·`marketingAgreed`를 받는다(없으면 안 건드림 — 옛 빌드) |
| 판 | `OnboardingFrame` — 시안이 2640 높이라 짧은 폰(에뮬 2424)에서 STEP 6·7이 `<` `>`와 겹친다 → **먼저 버튼 아래 여백을 줄이고, 그래도 모자라면 위쪽 판 내용을 같은 비율로 줄인다**(`fitFor`, 테스트 `onboarding_fit_test.dart` 4건). 보라 머리 배경·흰 판 윗변은 줄이지 않는다(줄이면 양옆 흰 띠). `contentBottom` · `centeredLine` · `grayText` · `bullet` 추가 |
| 지움 | 옛 `nickname_screen.dart` · `onboarding_scaffold.dart` · `onboarding_1.jpg` · 안 쓰는 문구 9개(`nickname*` 일곱 · `onboardingNext`/`Back`) |
| 그림 | 27장 들임(`scene_login/terms` · `step5~7` · `step4` 배지) — 같은 그림 셋은 `SHARED`. 대조 도구 폴더 짝을 새 이름으로(0 약관 → `terms`, 5 닉네임 → `step5`, 6 자기소개 → `step6`) |
| 공용 파일 | `shared/widgets/design_canvas.dart` `localizedAssets`에 두 줄(약관 로고 · [등록하기] 일본어판) — 다른 화면엔 영향 없음 |

**판단으로 정한 것**(정해 주면 고친다): 시안 진행 표시(STEP 5·6은 둘째 칸 ◎, 7은 전부 ○)는 1~4처럼 "지난 ✓ · 지금 ◎" · 회색 안내 글자는 지정값 RGB 178,178,183 · 사진 PNG는 사진 한 장 1~3MB가 될 수 있다(나중에 JPEG 인코더를 들이면 줄어든다) · 약관 화면에는 `<`가 없다(로그인 직후).
**찾아서 고친 함정**: STEP 6에서 몇 글자만 들어가고 자판이 꺼졌다 — 첫 글자에 안내 묶음을 `if`로 빼서 뒤 칸 자리가 밀리며 입력칸이 새로 만들어졌다(포커스 잃음). 늘 두고 `Visibility`로만 끈다.
**검증**: `analyze` 깨끗 · `flutter test` 46/46 · 서버 `gradlew test` 통과 · 이 PC에서 DB → **8080 기동(V34 적용)** → 에뮬 콜드 부팅. 에뮬(앱 언어 ko): `mock-dev-apple`로 약관(꺼진 [다음] 토스트 · 전체동의) → STEP 1~4 → 5(빈 칸 토스트 · 입력 · 자판 들어 올림) → 6(입력 · 자판) → 7(창 → 앨범 → 편집 끌기 → 등록 → `X` 자리) → 가입 끝 → 포스트. DB: 약관 셋 시각 · `marketing_agreed 1` · 자기소개 · 관심사 · 지역 · `main_photo_key`(1066×1600 PNG). 확인 뒤 계정은 **다시 가입 전으로** 되돌림(사진 파일도 지움).
📱 **실기기에서 볼 것**: 두 손가락 확대(adb로는 못 흉내 냄) · 카메라 촬영 · 실제 사진 PNG 크기.
⚠️ 8080은 이 세션이 띄웠다(V34) — 켜 둔 채.
- **후속(같은 날, 사용자 요청)**: 사진 편집 틀에 **3×3 흰 기준선** — 틀 그림(`frame_profile_photoediting`)은 회색 둥근 테두리뿐이고 선은 시안 화면에만 있었다. 시안 실측(굵기 2 · 흰색 75%)대로 코드로 그린다(`_GridPainter`). 화면에만 겹치고 저장 사진에는 안 들어간다. 에뮬 확인

### 2026-11-21 [프로필] — 온보딩 STEP 4 관심사 (그래픽 소스 `로그인 화면. 관심사 등록 화면`, 12:39 추가 전달)

**받은 것**: 그림 다섯(그림 · 칩 틀 둘 · 묶음 아이콘 둘) + 시안 둘(좌표값 · 참고화면). `STEP 4` 배지는 없다.
**사용자 지시**: STEP 1~3과 같은 맥락으로 · **관심사 선택은 기존 스펙대로**.

| | |
|---|---|
| 화면 | `interest_step_screen.dart` — 판(`OnboardingFrame`) 위에 질문 *"관심사를 3개까지 선택해 주세요"* · 묶음마다 [아이콘 + 이름] · 칩 셋씩(95 / 409 / 722, 줄 간격 147, 묶음 사이 113 — 시안 실측) |
| 규칙 | **프로필 관심사와 같다** — `ProfileCatalog.interestGroups` 37종·네 묶음 · **최대 3개**(`maxInterests`) · 넘기면 버튼을 죽이지 않고 ~~프로필과 같은 팝업~~ → **토스트**(후속 3, `interestsEditLimit`) · 하나도 안 고르면 `>`가 이유를 말한다(`onboardingInterestRequired`) |
| 저장 | `OnboardingForm.interests` → 가입 끝(`submitProfile`)에 `PUT /me/interests` — 프로필 관심사 그대로 |
| 판 | `OnboardingFrame`에 `body`(질문 아래 ~ `<` `>` 사이를 채우는 칸) — 37종이 화면을 넘어 **이 칸 안만 스크롤**하고 판은 고정. 안내 문구(`note`)는 선택이 됐다(STEP 4엔 없다). `STEP n` 배지 그림이 없으면 같은 자리에 **보라 알약을 코드로**(자리 표시) |
| 순서 | STEP 3 → **4** → (5 건너뜀) → 임시 닉네임(STEP 6) — 닉네임 `<`는 STEP 4로 |
| 문구 | ARB `onboardingInterestQuestion`(`{max}`) · `onboardingInterestRequired` — 한·일 |

**판단으로 정한 것**(정해 주면 바로 고친다):
- 시안의 묶음(**여행** · **문화, 예술**)과 항목(해외여행 · 국내여행 · 드라이브 · 산책 …)은 지금 목록과 다르다 → "기존 스펙대로"라 **목록은 37종 그대로**, 시안에서는 모양·좌표만 가져왔다
- 묶음 아이콘 두 장을 **취미 ← 여행 가방(trip)** · **문화/엔터테인먼트 ← 카메라(art)** 에 붙였다. 라이프스타일·스포츠는 `Icons.*` 자리 표시(보라)
- 시안 진행 표시가 STEP 4인데 ✓ ◎(둘째 칸)로 그려져 있다 — 1~3처럼 **지난 단계 ✓ · 지금 ◎** 규칙대로(✓✓✓◎)
- 관심사를 **최소 1개** 골라야 넘어간다(1~3단계도 채우고 가는 단계라서)

**검증**: `analyze` 깨끗 · `flutter test` 37/37 · 에뮬(Pixel_10, 앱 언어 ko): 애플 목 계정으로 STEP 1 → 2 → 3 → **4**(세 개 고르고 넷째 → 안내 팝업, 끝까지 스크롤 — 네 묶음) → 임시 닉네임 → 가입 끝, DB `user_interests` = `TRAVEL·PHOTO·MOVIE` · `user_regions` = `KR_SEOUL` 확인.
⚠️ 확인 뒤 `mock-dev-apple`을 **다시 가입 전 상태로** 되돌렸다(`users` 이름·생일·성별·나라 비움, 관심사·지역 지움 — 지난번에 남은 `posts` 한 줄은 그대로). 에뮬 앱은 이 계정 토큰을 쥔 채라 켜면 온보딩부터다.

**후속(같은 날, 사용자 지시 셋)**:
1. 관심사 **시안 분류(여행 · 문화, 예술 …)는 나중에 정보를 준다** — 그때까지 목록은 37종 그대로
2. **스크롤 칸을 넓힌다** — 칸 윗변을 `STEP 4` 배지와 질문 사이(시안 y **990**)로 올리고 **질문 문구도 스크롤 안에** 넣었다.
   `OnboardingFrame`에 `bodyTop`(위쪽 판이 끝나는 y)을 더하고 `question`을 선택으로 — 질문 모양은 `OnboardingFrame.questionText` 하나를 판·칸이 같이 쓴다
3. **넷째를 고르면 토스트**(스낵바) *"관심사 등록은 3개까지만 선택할 수 있습니다."* — 팝업이 아니다. 프로필 [관심사] 시트는 팝업 그대로
에뮬: 셋 고른 뒤 넷째 → 아래 토스트 · 위로 밀면 질문까지 함께 올라가 배지 아래에서 잘림 확인(가입은 안 끝내서 계정은 가입 전 그대로).

**추가 전달(14:21) — 묶음 아이콘 여덟**: `icon_interest_{trip,art,creation,food,health,hobby,music,reading}` — 시안의 새 분류(여행 · 미술 · 창작 · 음식 · 건강 · 취미 · 음악 · 독서)용.
- 전부 들였다(`OnboardingArt.group*` 상수 여덟). ⚠️ `art`는 같은 이름으로 그림이 바뀌었다(카메라 → 팔레트, 123×98 → 129×115) — 카메라는 `creation`으로 왔다
- 분류 정보가 오기 전이라 **지금 네 묶음엔 뜻이 맞는 셋만** 붙였다(`OnboardingArt.groupIcon`) — 취미 ← hobby(게임 패드) · 문화/엔터테인먼트 ← music(헤드폰) · 스포츠 ← health(하트·아령). 라이프스타일은 자리 표시 그대로. 분류가 오면 이 표만 바꾸면 된다
- 넓은 아이콘(148)이면 이름(시안 x 251 — 폭 123 카메라 기준)과 붙어서, **아이콘 칸을 148 폭으로 잡아 가운데에 두고 이름을 33 띄운 x 276으로** 옮겼다. 에뮬에서 세 묶음 줄이 맞는 것 확인

### 2026-11-21 [프로필] — 타이틀 화면 · 온보딩 STEP 1~3 (그래픽 소스 `로그인 화면` · **V33**)

**받은 것**: `그래픽 소스\로그인 화면`(첫 전달) — 타이틀 화면 + 온보딩 일곱 폴더(그림은 STEP 1~3만, 4~7은 빈 폴더). 기획서는 이번에 없다.
**대화 중 결정(사용자 2026-11-21)** — 기획서보다 우선:
1. 타이틀(앱 이름 그림)이 바뀌었다 — 일본어 앱 이름은 **月あかりトーク**(ARB `appTitle` 등 두 곳도 바꿨다. 한국어 `달빛톡` 그대로)
2. 🚨 **기기 언어가 곧 나라다** — 한국어면 카카오 · 애플 · 구글 + 모든 그림·글자 한국어, 그 밖은 라인 · 애플 · 구글 + 일본어.
   **지원하지 않는 기기 언어(영어 등)의 기본값은 일본어**(예전엔 한국어). 사용자가 나중에 고르는 거주 국가와는 다른 것 → 공통 규칙 §5
3. 타이틀에서 로그인 → **약관 화면**(🚧 미구현, 시안 없음 — 지금은 바로 STEP 1) → 온보딩 일곱 단계(프로필 탭이 아니라 가입의 첫 단계다)
4. 온보딩 시안 왼쪽 위 `<`는 그림 실수 — 없다
5. 기존 프로필 화면은 나중에 통째로 바뀐다 — `그래픽 소스\프로필 화면` 폴더가 사라졌다(저장소 `scene_profile/`는 지금 화면이 써서 둔다)

**만든 것**:

| | |
|---|---|
| 타이틀 | `login_screen.dart` 다시 씀 — 시안 1080×2640을 `cover`로 깔고 좌표 그대로(`title_art.dart` `TitleFrame`·`TitlePlace`). 버튼 셋은 그림, 아래 *"로그인 방법을 선택해 주세요"* 는 글자. **[자동 로그인]**(저장된 토큰 확인 중 = 스플래시)은 버튼 없이 앱 이름만 가운데(`TitleSplashScreen`) |
| 언어 | `app.dart` 기본값 ko → **ja** |
| 온보딩 판 | `onboarding_frame.dart` — 머리(그라데이션 + `프로필`·설명은 글자) · 흰 판 · 진행 표시 7칸(지난 ✓ · 지금 ◎ · 남은 ○, x = 292 + 83·i 실측) · `STEP n` · 질문 · 회색 안내 · `<` `>`. 위는 시안 좌표, `<` `>`는 화면 아래에 붙인다(고정 화면, 스크롤 없음). `>`가 막히면 이유를 말한다 |
| STEP 1 | 성별 — 그림 버튼 둘. `<`는 타이틀로(로그아웃) |
| STEP 2 | 생년월일 **연·월·일** 여덟 칸 — 숫자는 글자, 보이지 않는 숫자 입력칸이 자판을 받는다. 다 채우면 자판을 내리고 `AGE nn`(만 나이). 없는 날짜·미래·18세 미만은 넘어가지 않는다 |
| STEP 3 | 거주 국가 · 거주 지역 · 세부 지역 — 국가는 **앱 언어의 나라로 미리 골라 둔다**. 지역은 프로필 활동 지역과 같은 목록·코드라 **활동 지역 1곳으로 저장**. 🚧 세부 지역은 목록이 없어 *"준비 중"* 안내 |
| STEP 4·5·7 | 🚧 그림 대기 — 건너뛴다(관심사·자기소개·사진은 프로필에서 채운다) |
| STEP 6 | 🚧 **옛 닉네임 화면이 임시로 마지막 단계** — 통과하면 바로 가입(`POST /profile` → `PUT /me/regions` → 세션 전환) |
| 서버 | **V33** `users.birth_date` · `POST /profile`이 `birthDate`를 받아 **만 18세를 날짜로** 검사, `birth_year`도 채운다(옛 `birthYear` 요청도 받는다) |
| 지움 | 옛 `birth_year_screen` · `gender_country_screen` · `login_bg.jpg`(막힌 것 C 해소) · `onboarding_2·3.jpg` · 안 쓰는 문구 11개(`loginWith*` 넷 · `loginTermsNotice` · `onboardingPrivateNotice` · `birthYearSubtitle` · `genderCountry*` 둘 · `genderSectionTitle` · `countrySectionTitle`) |
| 도구 | 대조 도구 `KOREAN_DIRS`에 `로그인 화면` 짝 · `COUNTRY_PREFIXES`에 `button_kakao_`·`button_line_`(나라별 버튼) |

**판단으로 정한 것**(정해 주면 바로 고친다):
- 좌표 시안의 한국어 앱 이름 *"29, 796"* 은 **295**의 오타로 봤다(자동 로그인 시안이 295)
- 진행 표시: 시안 STEP 1이 ✓ ◎로 그려져 있는데(STEP 2와 같은 그림) **지난 단계 ✓ · 지금 ◎** 규칙으로 했다 → STEP 1은 ◎ ○ ○ …
- 안내 문구: STEP 1 좌표 시안 *"등록된 프로필은 나중에…"* 와 참고 화면 *"작성한 프로필은 언제든…"* 이 달라 **참고 화면**을 따랐다
- 회색 안내는 시안(145,145,152) 대신 프로필 때 정한 지정값 **RGB 178,178,183**
- 시안의 `서울특별시`(광역 이름)와 우리 목록 `서울`(도시 이름)이 다르다 — 거주 지역 목록(광역 17 · 도도부현 47?)과 세부 지역 목록은 정해지면 넣는다
- 애플 버튼은 여전히 **아이폰(또는 개발 빌드)에서만** — 안드로이드 릴리스는 두 칸(사용자 결정 대기, 09 §2-2 F)

**검증**: `analyze` 깨끗 · `flutter test` 32/32(스모크 테스트를 "영어 기기 → 일본어 · 라인 버튼"으로 바꿈) · 서버 `gradlew test` 통과 ·
에뮬(Pixel_10, 이 PC): 영어 기기 → 일본 타이틀 · 앱 언어 ko → 한국 타이틀 · 자동 로그인 화면 · 애플 목 계정으로 STEP 1 → 2 → 3 → 임시 닉네임 → 가입 끝(DB: `birth_date 1999-03-15` · `MALE` · `JP` · `JP_TOKYO`) · 한국어 STEP 3.
⚠️ 에뮬의 앱 언어를 **ko로 설정해 둔 채**다(`adb shell cmd locale set-app-locales com.example.project_chat --locales ko-KR`) — 에뮬 기기 언어가 영어라 그대로면 이제 일본어로 뜬다.
⚠️ `mock-dev-apple` 계정은 **가입 전 상태로 되돌려 두었다**(온보딩 시험용). 서버(8080)·DB·에뮬은 켜 둔 채 — 8080은 이 세션이 V33을 적용하며 띄운 것.
함정 **#95**(에셋 이름을 바꾸면 테스트가 옛 이름을 찾는다).

**후속(같은 날, 사용자 지시 넷)**:
1. **STEP 1에는 `<`가 없다** — 로그인 직후라 되돌아갈 곳이 없다(지금은 개발용으로 로그인 버튼마다 계정이 갈리지만, 나중엔 되돌아갈 필요가 없다). `OnboardingFrame.onBack`이 `null`이면 버튼을 안 그린다
2. STEP 1 안내 문구는 **"등록한 성별은 변경할 수 없어요" / 「登録した性別は変更できません」**(시안의 *"작성한 프로필은…"* 은 틀린 것)
3. **STEP 2 자판은 `AGE`부터만 가린다** — 숫자 칸·안내는 늘 보여야 한다. 기기마다 자판 높이가 달라 고정 값 대신
   **지금 자판 높이(`viewInsets.bottom`)를 재서 자판 윗변이 시안 1650 선(AGE 윗선)보다 위로 오는 만큼만 위쪽 판을 올린다**
   (`OnboardingFrame.keyboardLimit` · 계산 `keyboardLiftFor`, 테스트 `test/onboarding_keyboard_lift_test.dart` 5건). 자판이 낮은 기기는 안 움직인다.
   ⚠️ 이 PC 에뮬은 물리 키보드 설정 때문에 Gboard가 **떠 있는 작은 막대**로만 떠(자판 높이 0) 들어 올림은 눈으로 못 봤다 — **실기기에서 볼 것**.
   겸사겸사 고친 버그: 뒤로 키로 자판을 내린 뒤 숫자 칸을 다시 누르면 자판이 안 올라왔다(포커스가 남아 `requestFocus`가 아무 일도 안 함, #88과 같은 뿌리) → 포커스가 있으면 자판만 다시 띄운다(에뮬 `mInputShown` false → true 확인)
5. **자동 로그인 = 버튼 없는 타이틀을 잠깐 보여 주고 포스트로**(사용자 2026-11-21) — 이미 로그인한 사람이 앱을 켜면 가운데 `달빛톡`만 있는 타이틀([자동 로그인] 시안)을
   **최소 1.5초**(`SessionController.autoLoginHold`) 보여 준 뒤 메인 첫 탭(포스트)으로. 서버가 늦으면 그만큼 더 머문다(프로필 확인과 최소 시간을 함께 기다리고, **상태 반영 직전에** 기다린다 — 반영이 곧 화면 전환이라서).
   처음 쓰는 사람·로그아웃한 사람은 기다리지 않고 로그인 버튼 화면. 진짜 로그인이 붙어도 그대로 쓴다. 에뮬: 시작 화면 → 타이틀 → 포스트 확인
6. 📌 **예정 — 프로필에 [언어 변경]**(사용자 2026-11-21, 아직 안 만듦): 거주 국가 선택과 **다른 것**으로, 앱을 내가 원하는 언어(**한국어 · 일본어**)로 정한다. 바꾸면 **타이틀 화면으로 돌아가** 그림·글자를 모두 그 언어로 다시 그린다. 고른 언어는 기기 언어보다 우선한다 — `app.dart`가 비워 둔 `locale` 자리에 넣으면 되고(앱에 저장해 다음 실행에도 유지), 타이틀 버튼(카카오/라인)도 이 언어를 따른다. 에뮬의 "앱별 언어"(`set-app-locales`)와 같은 효과를 앱 안에서 내는 것이다.
4. 📌 **기억만**: 거주 지역 · 세부 지역은 나중에 **화면을 가리는 팝업**에서 고른다(지금의 아래에서 올라오는 목록은 임시). 그림이 오면 바꾼다

### 2026-11-21 [그 외] — 타이틀(로그인) 화면 · 온보딩을 `/profile` 세션으로

사용자 결정: 프로필 세션이 **타이틀 화면 진행까지** 맡는다. 타이틀 화면 = 앱을 켜면 나오는 **로그인 화면**(기획서 2장 로그인).
- 옮긴 것: 로그인 화면 UI(`login_screen.dart`) · 소셜 로그인 2·3단계(`social_sign_in.dart`의 SDK 연결 · iOS/애플) · 서버 `auth/` 검증기 · 배경 `login_bg.jpg`(막힌 것 C) · 09 §2-2 F(사용자 할 일)
- 기록한 곳: `/profile` 스킬(담당 범위 + **"타이틀 화면" 절** — 지금 상태·다음 단계·기다리는 것) · 공통 규칙 §1 표 · 09 §0 프로필·그 외 줄 · §2-2 F
- ➕ 같은 날 **온보딩(2-1·2-2 — 닉네임 → 출생년도 → 성별·국가)도 `/profile`로**(사용자). 앱을 켜서 프로필이 만들어지기까지가 한 세션이 됐다.
  옮긴 것: `lib/features/onboarding/` · 서버 `GET /profile/nickname:check` · `POST /profile` · 배경 `onboarding_1~3.jpg` · `01` §1.2. "그 외"에는 공용 위젯·주메뉴·문서·환경만 남았다.

### 2026-11-15 [그 외] — 소셜 로그인 1단계: 애플 추가(**V32**) · 카카오·구글 검사 보강 · 앱 로그인 두 단계로

사용자: 구글·애플·라인·카카오 넷 중 하나로 연동한다(애플 추가). 키 없이 할 수 있는 것부터(1단계).
⚠️ 기획서 261111 2장은 아직 *"LINE, KAKAO, GOOGLE 중 선택"* — 대화 중 결정이 우선(신뢰 순서). 기획서 갱신은 사용자 몫.

| 어디 | 한 것 |
|---|---|
| **V32** | `users.provider`에 `APPLE` |
| 서버 `AppleAuthProvider`(새) | identity token을 **애플 JWKS로 직접 서명 검증** · iss · aud(번들 ID/Services ID, 여럿) · exp. 모르는 `kid`면 키 목록 다시 받기(1분 1회) |
| 서버 `KakaoAuthProvider` | 🚨 `/v2/user/me` → **`/v1/user/access_token_info` + `app_id` 대조** — 예전엔 **다른 앱이 받은 카카오 토큰으로도 로그인됐다**. 켜면서 `KAKAO_APP_ID`를 비우면 서버가 안 뜬다 |
| 서버 `GoogleAuthProvider` | 클라이언트 ID **여럿**(안드로이드·iOS·웹, `GOOGLE_CLIENT_IDS`) · iss 확인 |
| 서버 `AuthService` | 토큰 검증 실패가 **500으로 새던 것 → 401** *"소셜 로그인 확인에 실패했어요."*(이유는 로그에만) |
| 앱 `social_sign_in.dart`(새) | 로그인 = ① 공급자 토큰(`SocialSignIn`) → ② 서버. 개발 빌드 `MockSocialSignIn`, 릴리스 `SdkSocialSignIn`(🚧 2단계 전까지 *"아직 준비 중"* 안내 — 죽은 버튼 금지) |
| 앱 `AppConfig.useMockLogin` | 기본값 **개발=목 · 릴리스=SDK**(예전엔 언제나 목 — 릴리스에서 잊으면 아무도 로그인 못 함) |
| 앱 로그인 화면 | **[Apple로 로그인]** 버튼(검정 + 흰 테두리, 애플 가이드). **아이폰에서만**, 개발 빌드는 어디서나. ARB ko·ja `loginWithApple` · `loginProviderUnavailable` |

- 확인: 서버 테스트 `SocialAuthProvidersTest` **13/13**(진짜 키 없이 가짜 공급자 서버를 띄워 애플 서명·aud·iss·만료·남의 키, 카카오 다른 앱 토큰, 구글 여러 ID·iss) · 서버 전체 22/22 ·
  `analyze` 깨끗 · 앱 테스트 새 3건 통과 · **에뮬에서 [Apple로 로그인] → 새 APPLE 계정 → 닉네임 설정 화면**까지 실제로 이어짐(V32 적용).
- ⚠️ `flutter test` 전체는 **1건 실패** — 친구 세션의 `ee7888b`(100명 문구에서 숫자 뺌)를 `l10n_test` "친구 한도"가 못 따라온 것. 남의 범위라 09 친구 줄에 미반영으로.
- ⚠️ 에뮬 앱 데이터를 지웠다(`pm clear`, 로그인 화면을 보려고) — 에뮬에서 쓰던 계정은 다시 로그인해야 한다.
- 다음: **2단계**(키 받으면 SDK 넷 연결 — 패키지와 필요한 값은 `SdkSocialSignIn` 주석) · 3단계(Mac). **사용자 할 일 목록은 09 §2-2 F**.
  덤으로 필요해진 것: **앱 안 계정 삭제**(애플 심사 필수 — 지금 없다).

### 2026-11-15 [그 외] — 두 Claude 계정 번갈아 쓰기: 넘기는 쪽 · 받는 쪽 절차(공통 규칙 §6-1)

사용자: *"다른 클로드로 이동할 건데 서로 다른 두 계정에서 원활히 작업할 수 있게 기록해 줘."*

- **확인한 사실**: 이 세션 도중 계정이 바뀌었는데 메모리 폴더(`~/.claude/projects/D--project-chat/memory`)가 그대로였다 →
  **같은 PC에서는 계정이 달라도 메모리·지난 대화 기록·`settings.local.json`이 같다.** 아까 §6-1번에 "계정·기기마다 따로"라고 쓴 것을 **"기기마다 따로"**로 고쳤다.
  대화 맥락은 넘어가지 않으니 이어받기는 여전히 저장소 문서로 한다.
- **§6-1 신설** — 넘기는 쪽: 커밋·푸시 / 못 끝낸 것은 `wip` 커밋 또는 09 §0 내 줄에 **`🔄 이어받기 — 미커밋 파일 …`** 한 줄 / 07에 확인 못 한 것 / 서버를 켜 두었는지.
  받는 쪽: `🔄` 줄의 미커밋 파일은 **내 것으로 이어받는다**(없으면 §4-2대로 남의 것) · 서버 `000`이면 DB → 8080 → 에뮬 · 지난 대화 `.jsonl`은 검색만.
  같은 콘텐츠는 두 계정이 동시에 열지 않는다 — 동시에 돌릴 땐 콘텐츠를 나눠 맡긴다. §2 시작 절차 2번에도 `🔄` 확인을 넣었다.
- ⏹ **18:51 확인: 8080 서버·DB·에뮬이 모두 꺼져 있다** — 15:28쯤 함께 꺼졌다(서버 로그가 정상 종료 없이 끊김 · 재부팅 아님 · 누가 껐는지 기록 없음).
  이 세션이 13:16에 백그라운드로 띄운 8080이었다. 다시 켜지 않았다(사용자 지시 없음) — 09 머리에 적었다.
  📌 세션 백그라운드로 띄운 서버는 그 세션 소유라 오래 살릴 공용 서버는 사용자 터미널 탭에서 띄우는 편이 낫다(§6-1).
- 폰(Z 플립4 `R3CT80K743R`)에 15:00 빌드 debug APK를 깔아 두었다(`API_BASE_URL=http://localhost:8080`). LINE = Nari · 카카오 = 테스(목 로그인은 버튼마다 고정 계정 — `dev-<provider>`).

### 2026-11-15 [가든] — 사진은 **어디를 눌러도 다음 장**(끝에서 처음으로) · 카드 `1/9` 장수 표기를 크게

사용자 요청 두 가지(에뮬 확인).
- **사진 넘기기**: 기획 4-1의 "우측 탭은 다음, 좌측 탭은 이전"을 **사진 어디를 눌러도 다음 장**으로 바꿨다(사용자 결정). 마지막 장 다음은 **1로 돈다**
  (`1/9 → … → 9/9 → 1/9`). 이전 장으로 가는 길은 없다. 잠긴 장도 한 장으로 센다 — 잠긴 장의 안내 글자 위를 눌러도 넘어간다(글자는 `IgnorePointer`)
  `garden_screen.dart` `_turnPage` → `_nextPage`
- **장수 표기**: 12dp 알약 → **포스트 카드 `1/9`과 같은 크기·자리**(64 × 배율 · w800, 카드 기준 880, 49 — `PostArt.countAt`을 `GardenArt.pageCountAt`으로 옮김).
  이름 줄 안이 아니라 카드 위에 따로 그리고(`IgnorePointer` — 눌러도 다음 장), 이름 줄은 그 자리까지 비운다.
  (처음엔 대화방 [프로필] 팝업의 58로 맞췄다가 사용자가 "포스트였다"고 바로잡음. 화면 실측 글자 909~1000 · 카드 윗변 +55 ≈ 포스트 시안 907~988 · +54)
- **열람 제한은 그대로** — 사용자가 처음에 "3번부터 잠금"이라 했으나 기획서 261111 4-1("무료는 메인 1장만, 2번째 사진 호출 시 [사진 등록 안내창]")을
  보여 주고 물어 **2번째부터(지금 그대로)** 로 확정. 서버·앱 판정 손대지 않음
- 확인: 8080 · 에뮬 Nari — 왼쪽을 눌러도 `1/2 → 2/2 → 1/2`. 잠긴 장은 Nari의 `ALBUM_PASS`(PRIME) 줄을 잠깐 `NO_ADS`로 바꿔 봤다(만료가 아니라 배치가 안 지운다) →
  `2/2`에 흐림 + 안내 + [새 사진 등록하기], 안내 글자를 누르면 `1/2`. **바로 원래 값으로 되돌렸다**

### 2026-11-15 [달빛 한마디] — `그래픽 소스/달빛 한마디 화면` 반영(타이틀 배경 · [사진] 버튼) · 기획서 261111 9장 대조 → 앱은 그대로
- 이 PC에서 달빛 한마디 세션 시작. 대조 결과 한마디 몫은 세 장.
- 타이틀 `back_friends_kr/jp` — 제목 옆 **풍등이 사진+하트 아이콘으로** 바뀌었다(714,210~873,357만). 가든 `button_Moonlight` 새 그림과 같은 모양이다.
  `title/back_friends.png`·`title/ja/back_friends.png` 갈아끼움(글자 자리 그대로라 코드는 안 바뀜).
- 🆕 답글 상세 `button_addphoto_m`(120×120, 노란 원 + 사진 아이콘) — 그동안 노란 원 + `Icons.add_photo_alternate_outlined`로 채웠던 입력줄 [사진] 버튼 자리.
  `reply_detail/button_addphoto_m.png` · `WordArt.photoButton` · 올리는 중엔 그림 위에 도는 표시(안 쓰게 된 `WordArt.yellow` 지움).
- 기획서 **261011 → 261111 9장 diff: 두 줄** — [번역] 버튼이 "[자동번역 패스] 관리 화면" → **"[자동 번역 구매] 화면"**, "[Prime 구독]과 [자동번역 패스]" → "[프라임 멤버십 구독]과 [자동 번역]".
  [번역]이 여는 `PassScreen.route`는 상점 세션이 이미 [자동 번역 구매/관리] 화면(`ShopItemScreen`)으로 돌려 놓았다 → **앱은 고칠 것 없음**.
  소진 문구("…자동 번역 패스를 이용해 주세요")는 261111 본문도 그대로라 `translateCommentExhausted`도 그대로.
- 에뮬(Pixel_10) 눈 확인: 새 타이틀 · 답글 상세 입력줄 [사진] 그림 · 누르면 사진 첨부 시트. 데이터는 `seed_word.py --me`.

### 2026-11-15 [프로필] — 기획 확인 다섯(10 §0-3)을 사용자가 확정 — 전부 지금 동작대로
- ① 자기소개 팝업 **300자**(기획서 "50자"는 옛 문구) ② 지역 팝업 숫자 **1**(기획서 "2군데"는 옛 문구 · 팝업 유지)
  ③ 사진 25%는 **두 칸 다** ④ 자유 사진 없는 큰 칸은 **회색 + 사람 모양 아이콘 임시** ⑤ 로그아웃은 **머리 오른쪽 위 `⋯` 그대로**.
- 앱이 이미 그렇게 동작하고 있어 **코드는 안 바꿨다.** 10 §0-3을 결정 표로 바꾸고, 스킬(`.claude/skills/profile/SKILL.md`) "이미 정해진 것"에 옮겨 적었다.
- 10 §0-3 아래 "[프로필 보기] 버튼 그림은 아직 없다"도 낡아서 고침(그림은 오늘 들어왔다).

### 2026-11-15 [프로필] — 기획서 261111 8장 대조 → 바뀐 것 없음
- `diff_docx_text.py --dump`로 8장만 뽑아 261011 · 261101 · 261111 셋을 비교 — **본문 31줄이 세 판 모두 한 글자도 같다.**
- `--media`로 그림도 대조 — 261111에서 교체된 13장 중 **8-1 그림(image24~27)은 없다**(문서 안 위치로 장을 가림).
- 다른 장에서 프로필을 건드린 문장 변경도 없음. 참고로 5장의 "[프로필 보기] 버튼 명칭 — 채팅창 안은 친구 신청, 밖은 대화 신청"은
  261011부터 있던 문장이고, 앱은 그보다 촘촘한 관계 규칙(`profileViewActionOf`, 2026-10-05 사용자 결정)을 따른다.
  새 그림의 글자는 "대화 신청"이 아니라 **"대화하기"** 다 — 그림 그대로 둔다.
- 남은 기획 확인(10 §0-3 — 팝업 문구의 옛 숫자 "50자"·"2군데" 등)은 261111에서도 그대로라 풀리지 않았다.

### 2026-11-15 [프로필] — `그래픽 소스/프로필 화면` 반영: [프로필 보기] 하단 버튼을 그림으로
- 이 PC에서 프로필 세션 시작. 대조 결과 프로필 몫은 미리보기의 새 그림 두 장뿐(`button_talk` 대화하기 · `button_friend` 친구 신청, 1542×305).
- `assets/images/scene_profile/preview/`에 들이고 `profile_view_screen.dart`의 `_Action`을 `FilledButton.icon` → `ArtImage`로.
  시안 197,2461 → 가운데 686×136. 화면 아래 고정은 그대로(본문만 스크롤). `신청 대기`는 `button_friend` 흐리게(`TalkArt.viewOriginalDisabledOpacity`)
  + 누르면 `errorFriendRequestPending`(막힌 버튼은 이유를 말한다).
- 두 장 모두 x=1285에 **투명 1px 세로 줄**(조각 이음매)이 있어 에뮬(대화방 → 민서 → 프로필)에서 옅은 실선으로 보였다 →
  사용자가 같은 날 14:17 **고친 판으로 교체** → 저장소도 교체, 에뮬에서 줄 없음 확인(08 §0-3).
- 대화방 세션 기록(09 §0 내 줄): 미리보기 `[원문보기]` 248×72 — `TalkArt`에서 빌려 써서 이미 바뀌었고, `profile_preview_view.dart` 주석만 고쳤다.
- 🇯🇵 일본어판 없음 — 글자가 구워져 있어 일본어에서도 한국어 그림이 나온다(08 §0-3 표).
- 공용 파일: `postinfo/.../profile_view_screen.dart`(가든·대화방·친구·달빛 한마디가 여는 [프로필 보기]) — 하단 버튼 모양이 모두 함께 바뀐다.

### 2026-11-15 [친구] — 기획서 261111 7-1 · 5-1 문장 대조 → 100명 안내 문구 하나 고침 · 기획 확인 셋(10 §0-8)
- 이 PC에서 친구 세션 시작. **261011 → 261111 diff에서 7장·5-1은 한 글자도 같다** — 대조는 지금 판(261111) 본문으로 했다.
- **7-1 한 줄씩**: 100명 한도 · 순서(고정 > 신규 > 온라인 > 최근 접속, 고정·신규는 최신 위) · 신규 7일 + `N` · 탭 숫자 = 신규 수(99 최대) ·
  사진 → [친구 포스트 정보] · 이름·나이·국가·마지막 접속 · 온라인 마크 · [대화하기]·[나가기] · [친구 관리] 다섯(고정·프로필 보기·신고·차단·친구해제) ·
  고정 핀 · 차단/해제는 안내 팝업 뒤 삭제 — **전부 맞았다. 다른 것은 안내 문구 하나.**
- 🐛 **100명이 차면** 기획서는 *"친구 목록이 가득 차서 더 이상 추가할 수 없습니다."* 인데 앱은 "친구는 최대 {N}명까지예요."였다.
  Plan_3(08-29) 때 이미 답을 받은 문구(10 §1 ⑦)인데 반영이 빠져 있었다. ARB `errorFriendLimitExceeded` ko·ja를 기획서 문장으로(숫자 자리 없앰) +
  `core/error/error_messages.dart` 호출부 한 줄(공용 파일 — 오류 문구 표, 다른 화면엔 영향 없음). 서버는 주석만(한도 값·`field`는 그대로).
- **5-1**: 100자 · 메시지 선택 · 받은 신청 목록 ✅ · 같은 방 팝업은 `/chat`이 했다(같은 날). 안 맞는 둘은 시안·그림이 없어 **만들지 않고 10 §0-8로**:
  ① 대화 목록 셀의 [친구 신청] 버튼(260919에 걷어냈는데 5-1 문장만 남음) ② 상대 **주메뉴 [친구]의 빨간 점**(주메뉴엔 점이 아예 없다).
  ③ 덤: 수락 때 **보낸 쪽**이 가득 차도 같은 문구가 받는 사람에게 뜬다 — 문구를 가를지.
- 검증: `flutter gen-l10n` · `flutter analyze lib/core lib/features/{friend,chat,postinfo}` 깨끗 · `verify_friend.py` 26/26(8080, 서버 재기동 없음 — 서버는 주석만 바뀜).

### 2026-11-15 [대화방] — `그래픽 소스/대화방 화면` 반영(받은 신청 버튼 둘) · 기획서 261111 6장 대조 → 바뀐 것 없음
- **그래픽**: 대조 도구에서 대화방은 🔴 둘만 — 받은 신청 `button_profile` 256×78 → **252×77**, `button_view trans` 209×73 → **248×72**(글자가 커졌다). `icon_next`는 원래 안 들인다.
  좌표 시안(`대화방_받은신청_팝업창 좌표.png`)대로 `TalkArt.profileLeft` 770 → **756**, `viewOriginalLeft` 211 그대로.
  🔗 **공용**: 친구 요청 상세(`friend_request_screen.dart`)와 프로필 미리보기 `[원문보기]`도 `TalkArt` 값을 써서 함께 바뀐다 — 친구 좌표 시안은 아직 옛 770이다. 두 세션 09 §0 줄에 기록.
- **기획서 261011 → 261111 6장 diff**: 6-1·6-2 본문 **한 글자도 같다**. 10-1의 "프라임 대화 신청은 받은 신청 1일 최상단"도 그대로(`ChatRequestEntity.priorityUntil`, 24시간 — 이미 구현).
- ⚠️ `flutter analyze`: 내 파일은 깨끗. `chat_screen.dart`의 `chatFriendAccepted` 오류 하나는 `/chat` 세션이 ARB를 고치는 중이라 생긴 것(손대지 않음). 그래서 실기기 눈 확인은 미룸.
- **눈 확인(같은 날, `/chat` 커밋 뒤 이 PC 에뮬 Pixel_10 · 8080)**: `demo_talk.sql`·`demo_friend.sql`을 다시 넣고 봤다.
  대화방 받은 신청(미유, JP) · 친구 요청 상세(なな, JP) 모두 화면에서 잰 자리가 `[원문보기]` x 212~457 · `[프로필]` 757~1007 — 시안(211+248 · 756+252)과 같다.
  [프로필] → 프로필 미리보기의 `[원문보기]`(248×72)도 오른쪽 정렬로 넘침 없이 들어간다.

### 2026-11-15 [채팅창] — 채팅창 안 친구 신청 팝업 둘(5장 [친구 신청] 안내 팝업 · 5-1 같은 방 받은 신청)
- **나눔 확인(사용자 2026-11-15)**: 친구 신청 *규칙*(저장·100자·받은 신청 목록·빨간 점·수락/거절)은 `/friend`, **채팅창 위에 뜨는 팝업 둘은 `/chat`**. 친구 세션 09 줄에 없던 일이라 여기서 했다.
- **[⋯] › [친구 신청]**: 예전엔 누르자마자 보내고 토스트만 → 이제 [프로필 보기]와 **같은 팝업**(`friend_request_dialog.dart`의 `showFriendRequestDialog`, 한마디 선택·100자)을 거쳐 보낸다.
- **5-1 같은 방 받은 신청**: 서버는 친구 신청마다 받는 사람에게 `FRIEND_REQ_INCOMING`을 **원래 보내고 있었다** → 서버 변경 없음. 채팅창이 소켓을 듣다가 `fromUserId == 이 방 상대`면
  `showIncomingFriendRequestDialog`(이미 있었지만 쓰는 곳이 없던 5-1 img13 우측)를 바로 띄운다. [친구 수락] → `accept` + 토스트 `chatFriendAccepted`(새 ARB) · [거절] → `reject` · [✕] → 답 안 함(받은 신청 목록에 남는다). 같은 팝업이 겹쳐 뜨지 않게 한 번에 하나.
- 팝업 머리(사진·이름·접속)는 `postInfoProvider(상대)`로 읽는다 — 못 읽으면 오류 문구 토스트.
- ✅ 에뮬(Nari ↔ 건우 `temp-10` MATCH 방): 건우가 API로 신청 → 채팅창 위에 즉시 팝업 · [거절] → 행 삭제 · [⋯]›[친구 신청] → 팝업 → 보내기 → 토스트 + `PENDING` 행. 시험 행은 건우 쪽 거절로 지웠다(데모 데이터 원상태).
  ✅ [친구 수락]도 사용자 허락을 받아 눌러 봤다 — 토스트 `건우님과 친구가 됐어요.` · `friendships` ACCEPTED · 방 `207d6198…` MATCH → **FRIEND 승격**(서버 `ensureFriendRoom`).
  🐛 **찾은 버그 → 고침**: 친구가 된 뒤에도 [⋯]에 [친구 신청]이 남았다 — 메뉴가 들어올 때의 `widget.room.type`만 봤다.
  이제 화면 상태 `_isFriend`(들어올 때 FRIEND · 내가 수락 · 상대가 수락 = `FRIEND_STATE` accepted에 roomId가 이 방)로 숨긴다. 두 방향 다 에뮬 확인.
  ↩️ 시험 뒤 되돌림(SQL): `friendships` 행 삭제 + 방 `type='MATCH'`. ⚠️ 친구 해제 API로는 못 되돌린다 — `remove`는 친구 방을 **닫는다**(MATCH로 안 돌아감).
  DB만 되돌리면 앱의 대화 목록은 FRIEND로 남아 있으니 앱을 다시 띄울 것.
  🔧 temp 데모 계정은 목 로그인 uid(`mock-…`)가 아니라 API로 못 부른다 — `provider_uid`를 잠깐 `mock-<tag>`로 바꿔 로그인하고 바로 되돌렸다.
- 공용: `friend/…/friend_request_dialog.dart`(친구 세션 파일)는 **가져다 쓰기만** 했다 · ARB 키 하나 추가(ko·ja).

### 2026-11-15 [채팅창] — `그래픽 소스/채팅창` · 기획서 261111 5장 대조 → 문구 두 줄만
- **그래픽**: `compare_ui_delivery.py "D:/Plan_Chat/그래픽 소스"` — 채팅창 19장 **전부 같음**(시안 3장 건너뜀). 할 것 없음.
  (이 PC 콘솔이 cp949라 도구가 이모지 출력에서 죽는다 → `PYTHONIOENCODING=utf-8`로 돌릴 것)
- **기획서 261011 → 261111 5장 diff**: 규칙은 그대로, 바뀐 것은 문구뿐 — "PRIME 구독" → **"프라임 멤버십 구독"**, "[자동번역 패스]" → "[자동 번역]"(루나 폐지·상점 개편과 같은 이름 정리).
  → ARB `translateRoomExhausted`·`voiceQuotaExhausted`(ko·ja)를 본문 문장 그대로로. 번역 쪽은 Plan_3 때의 *"무료 번역 **대화방**을"* 도 본문대로 *"무료 번역을"* + 줄바꿈.
  ja는 가든 `errorChatRequestFreeExhausted`와 맞춰 `プライムメンバーシップ`. 서버 쪽 같은 문구 없음.

### 2026-11-15 [포스트] — `verify_post_lock.py` 복구(V31 권리 출처)

가든 세션이 09 포스트 줄에 남긴 기록대로였다 — V31이 `user_entitlements.source`를 `enum('PRIME','STORE')`로 좁혔는데
스크립트는 앨범 패스를 `LUNA_PURCHASE`로 넣고 있었다. 두 곳을 `STORE`(상점 구매 — V31이 옛 루나 구매를 옮긴 값)로 바꿨다.
이 PC 8080에서 **17/17 통과**. 서버·앱 코드는 그대로(스크립트만). `tools/`에 `LUNA_PURCHASE`는 더 없다.

### 2026-11-15 [그 외] — 들어오는 문서 넷을 지금 상태로 · 여러 기기·여러 계정 규칙(공통 규칙 §6)

사용자: *"여기서도 각 세션을 나눠서 작업하고, 필요에 따라 다른 계정으로도 접근한다 — 서로 상충하거나 빠지는 것 없게."*
새 세션·새 계정이 처음 읽는 문서가 9~10월 상태에 머물러 있었다(07 §1은 2026-09-06·V27, README는 `Plan_2` 경로·`/system/gate` 확인법, 공통 규칙 §3 정본 기획서 261011).

| 고친 곳 | 내용 |
|---|---|
| 07 §1 | 2026-11-15 스냅샷 — 아홉 세션 · 기획서 판 흐름(→ **261111**)과 반영 현황 · 그래픽 소스 경로 · V28~V31 마이그레이션 표 · 외부 키 대기(GIF 키 추가) · "친구 동결" 해제 표시 |
| README | 24시간 운영·영업일 18시(게이트 폐지) · 읽는 순서(공통 규칙 → 07 → 09 §0) · 기기별 기획 자료 경로 · 서버 확인을 `POST /auth/social` 400으로(함정 #57) · `gen-l10n` |
| `.claude/content-sessions.md` | §3 정본 기획서 **261111** + 반영 현황 · §4 "여섯" → 아홉+기기+계정, 마이그레이션은 **커밋 즉시 푸시** · **8081 둘째 서버 절차** · **남의 범위는 09 §0 그 줄에 기록만** · §5 프로필 스크롤 예외 · 대화방 수명 30일 · 🆕 **§6 여러 기기·여러 계정** |
| 09 머리 | 2026-09-20 "한 작업" 머리를 지금 방식(§0 표가 정본)·기획 자료·8080 재기동 필요로 갈아끼움. 옛 "친구에서 남긴 것"은 친구 줄 "기다리는 것"에 이미 있다 |

**§6 요지** — ① Claude 메모리는 계정·기기마다 따로라 **결정은 저장소 문서에도** 적는다(둘이 다르면 저장소가 맞다) ·
② 같은 콘텐츠는 한 번에 한 곳에서만(배정은 사용자) · ③ 작게 커밋하고 **바로 푸시** · ④ 시작은 `pull --ff-only` → 마이그레이션·`gen-l10n` ·
⑤ 푸시 전 `pull --ff-only`가 안 되면 멈추고 알림 · ⑥ 기기별 경로 · ⑦ 기기별 DB(데모 데이터는 `tools/demo/`로 다시).

- 메모리에만 있던 결정(8081 절차 · 남의 범위는 기록만 · 프로필 스크롤 예외)을 이번에 저장소로 옮겼다. 다른 메모리 항목은 이미 저장소 문서에 있었다.
- ✅ **8080 재기동**(사용자 지시, 13:16) — 11:44에 뜬 8080은 가든의 서버 변경(12:17 커밋) 전 코드였다. 옛 서버(java + gradlew 래퍼)를 끄고 `bootRun`으로 다시 띄움 — Flyway V31, 마이그레이션 없음.
  8080에서 검증: `verify_chat_request_free` 17/17 · `comment_once` 17/17 · `talk_room` 23/23 · `friend` 26/26 · `word` 23/23 · `profile` 17/17 · `moderation` 22/22 · `post_comment_own` 5/5 · `feed_block_page2` 4/4.
  `verify_post_lock`은 돌리지 않았다(V31 뒤로 깨져 있다 — 포스트 몫, 09 §0). 에뮬 앱은 다시 깔지 않았다.
- 코드는 안 건드렸다. 남의 범위(포스트 `verify_post_lock.py` · 대화방·프로필·상점·한마디의 11-15 미반영 그림)는 이미 09 §0 각 줄에 적혀 있어 그대로 뒀다.

### 2026-11-15 [가든] — 그래픽 소스 11-15 반영(머리글 · Prime · 달빛 한마디 버튼) · 기획서 261111 4-3 대화 신청 **하루 2회 무료**

09 가든 줄에 기록돼 있던 두 건(사용자 지시 "이 세션 작업 목록을 찾아서 작업").

**그래픽** (`그래픽 소스/달빛가든 화면`, 시안 `달빛가든_좌표값.png`)
- `button_prime` 248×83 → **277×92**, 자리 (777, 94) — **Prime 혼자 오른쪽**. 🚨 **공용 그림**이라 가든·포스트·대화방·친구 머리글이 함께 바뀌었다
  (전달본 여섯 폴더가 같은 그림이라 그대로 갈아끼움). 에뮬에서 네 화면 다 확인
- `button_Moonlight` 335×96 → **351×121**, 칩들보다 24 위(332)에서 시작 — 줄 높이는 칩이 정하고 이 그림만 위로 넘치게 그린다(줄이 커지면 카드가 밀린다).
  **일본어판** `ja/button_Moonlight.png` 🆕 + 공용 `design_canvas.dart` `localizedAssets`에 한 줄
- 필터 칸 자리 251 · 488 · 705(간격을 상수가 아니라 좌표에서 계산)
- **제목 아래 안내 문구가 돌아왔다**(47, 197) — ARB `gardenSubtitle`(Plan_4에서 빠졌을 때 남겨 둔 키). 시안에 ✨가 없어 ko·ja 둘 다 뺐다
- 머리글을 Row → **고정 높이 칸 + 시안 좌표**로(포스트와 같은 방식). Row는 가장 큰 그림이 줄 높이를 정해 Prime이 커지면 카드가 9 밀린다
- 🗑 `GardenArt.btnLuna*` 상수 제거(루나 폐지). 그림 `scene_garden/button_luna.png`도 **같은 날 뒤에 지웠다** — 전달본엔 계속 오므로
  대조 도구에 `SKIP_FILES`(그림 한 장씩 안 들이는 목록)를 새로 두고 거기 올렸다(대조 같음 375 → 374, 새 그림으로 안 뜸)

**대화 신청 규칙**(기획서 261111 4-3 — 상점 세션이 11-15에 기록해 둔 것)
- 하루 **2회** 무료(10 → 2) · **KST 18시 초기화**(영업일 셈이라 원래 그렇다) · 프라임 무제한 · **루나 없음**
- 다 쓰면 409 **`CHAT_REQUEST_FREE_EXHAUSTED`**(field = 2) — 문구 [MSG NUM2]. 앱은 남은 0이면 **버튼을 죽이지 않고** 누를 때 같은 문장 팝업(한마디를 쓰기 전에)
- 안내 상자: `하루 2회까지 무료…` · `무료 횟수는 매일 18시에 다시 채워져요` · Prime 줄. 루나 줄 · `(루나 N)` 버튼 문구 삭제
- 🗑 루나 정리: `app.chat.request-luna-cost` · `LunaService.deduct` · `LunaMapper.selectBalanceForUpdate` · `ErrorCode.LUNA_INSUFFICIENT` · ARB `errorLunaInsufficient`·`gardenChatRequestCost(Notice)` ·
  쿼터 응답의 `lunaCost`. 지급·잔액(`grant`·`balance`)은 상점 몫이라 그대로. `chat_requests.luna_cost` 칼럼은 남김(늘 0)
- 공용 파일: 서버 `chat/`(대화방·채팅창과 공용) · `chat_request_dialog.dart`·`chat_models.dart`(대화방과 공용) · `common/ErrorCode` · `application.yml` · `error_messages.dart` · ARB
- 받은 신청 쪽은 바뀌는 것 없음(보내는 쪽 규칙이다)
- `tools/verify/_common.py` `clear_ties`가 **오늘의 대화 신청 셈도 지운다** — 안 그러면 검증이 셋째 신청부터 막힌다

검증: 8080은 남의 것이라 **8081에 새 서버**를 띄워 — 🆕 `verify_chat_request_free.py` **17/17** · `verify_talk_room` 23/23 · `verify_moderation` 22/22 ·
`verify_comment_once` 17/17 · `verify_feed_block_page2` 4/4 · 서버 `gradlew test` 통과 · `flutter analyze lib` 깨끗 · `localized_assets_test` 통과.
에뮬: 가든 머리글 시안과 일치 · 남은 0회 → 버튼 → [MSG NUM2] 팝업. (Nari 계정의 무제한 권리를 잠깐 껐다 되돌렸다 — 만료 처리 중 배치가 행을 지워 백업 값으로 다시 넣었다)
`seed_users.py`(옵션 없음)로 오늘 포스트를 채웠다. ⚠️ **8080은 옛 코드**다 — 서버 재기동 전까지 8080에서는 예전 규칙(10회+루나)이 돈다.

### 2026-11-15 [포스트] — `그래픽 소스/포스트 화면` 반영: 머리글 개편 · 버튼 규격 · 장수 자리

09 §0에 적혀 있던 미반영(`button_boost` 407→430 · `button_postalbum` 601→571)부터 시작했는데,
새 `오늘의 포스트 좌표값`·`참고화면`을 보니 **머리글도 바뀌어 있었다**.

- **기획서 261011(재저장)→261101→261111 3장 diff**: 문구(프라임 멤버십·포스트 앨범)와 이동 화면 이름([포스트 앨범 구매]·[포스트 부스트 구매])뿐,
  그리고 **[보유 루나] 줄 삭제** — 루나 버튼은 /shop 세션이 이미 걷어냈다(067986d). 규칙 변화 없음.
- **머리글**: 루나가 빠져 **Prime 혼자 277×92**(777, 94) · 제목 아래 **안내 문구** `오늘의 일상을 사진으로 공유해 보세요.`
  (그림 없음 → ARB `homeSubtitle`, 47·195, 34 w500). Row → **고정 높이 Stack**(`_Header`) — 높이는 `headerHeight + headerToRow`로
  **가든과 같게** 둬서 `aboveCard()`(공용)·카드 크기가 안 바뀐다. 덤으로 **제목이 시안(47)보다 24 왼쪽(23)에 붙어 있던 것**도 맞췄다.
- **Prime은 공용 그림 그대로**(`scene_garden/button_prime.png`, 아직 248×83) — 처음엔 포스트 전용 사본(277×92)을 넣었다가 **되돌렸다**.
  🚨 "가든 폴더 판은 옛 크기"라고 잘못 봤다 — 실제로는 **전달본 여섯 폴더 모두 277×92 같은 그림**이고 앱의 공용 그림만 옛것이다
  (대조 도구의 "공용 그림 다름"은 *저장소 공용본과 다르다*는 뜻이지 *그 폴더만 바뀌었다*는 뜻이 아니다).
  사용자 결정: 포스트는 공용으로, 교체는 가든 세션 몫(09 §0 가든 줄 미반영). 포스트는 그림·크기를 `GardenArt`에서 받고
  자리를 **시안의 오른쪽 아래 모서리(1054, 186)**에 붙여 계산한다 — 공용이 바뀌면 코드 수정 없이 (777, 94)로 간다. 지금은 806~1053.
- **앨범·부스트**: 571·430, 부스트 시작 645→622. 상태값 칸 재실측(앨범 `|` 342~346·테두리 안쪽 567 / 부스트 239~243·427).
- **카드 안**: `1/9`가 휴지통 **위**(903, 524, 64 w800 — 예전엔 휴지통 왼쪽 13px) · 자물쇠 326→330 · 공유 577→576 · 촬영 1838→1839.
- **확인(에뮬, 참고화면과 픽셀 대조)**: 제목 x48·Prime 777~1053 일치 · 안내 문구 폭 550(시안 551) · 장수 숫자 높이 49(시안 49).
  Nari(프라임)에 사진 3장 + 앨범패스 만료를 잠깐 넣어 자물쇠·장수까지 봤고 **원복**(만료 시각 `2026-11-24 19:32:31` 그대로).
  이 PC는 DB·서버·에뮬이 다 꺼져 있어서 **DB → 8080 서버 → 에뮬을 직접 띄웠다**(마이그레이션 없음, 서버 코드 변경 없음).

### 2026-11-15 [그 외] — 옛 `Plan_Chat\UI` 삭제 · **같은 그림은 한 벌만** — 군더더기 21장 정리

**`D:\Plan_Chat\UI` 삭제(휴지통)** — 587장을 하나씩 맞대 봤다: `그래픽 소스`에 같은 파일 566 · 옛 판이 저장소 에셋에 남은 8(전달본은 새 판) ·
**시안 옛 판 13**(같은 이름의 새 판이 `그래픽 소스`에 있다). 실제 리소스는 하나도 잃지 않았다.
⚠️ 그 시안 13장(친구목록·친구 받은 신청 · 오늘의 포스트 · 프로필 미리보기 · 대화 목록·대화방 받은 신청 · 달빛 한마디 타이틀)은 **내용이 바뀌어 다시 왔다** — 배치가 바뀌었을 수 있다.

**같은 그림은 한 벌만(사용자 결정)** — 에셋 295장을 해시로 맞대 보니 **똑같은 그림이 2~3곳에 있는 묶음 19개, 군더더기 21장(258KB)**.
각 세션이 자기 전달 폴더를 통째로 들여서 생겼다(채팅창 세션은 *"전달 폴더가 다르면 한쪽만 바뀔 수 있다"* 며 일부러 따로 들였었다 — 그 걱정은 아래 도구가 대신 맡는다).
**먼저 들어온 곳 한 벌**만 남기고 코드가 그것을 가리키게 했다:

| 남긴 한 벌 | 지운 것 |
|---|---|
| 가든 `icon_flag_kor/jap` | 채팅창 · 한마디 답글 상세 |
| 한마디 답글 상세 `button_infotrans` · `button_message_color/normal` · `frame_commentprofile` | 채팅창(`frame_chat_profile`은 **이름만 다른 같은 그림**) |
| 친구 목록 `icon_mflag_kor/jap` | 프로필 미리보기 |
| 가든 `button_heart` · `Interest_movie` · `button_Pick` | 한마디 답글 상세 · 프로필 작성하기 · 포스트 `icon_pick`(이름만 다름) |
| 프로필 미리보기 `button_previewback` | 한마디 답글 상세 |
| 상점 `prime_sub/…` `icon_notice` · `icon_primecheck` · `icon_primeuse`(+`ja/`) | 상점 `item/` |
| 한마디 답글 목록 `frame_userprofile` · `icon_mmflag_kor/jap` | 한마디 답글 상세 |

- 고친 코드: `chat_art` · `word_art` · `profile_preview_view` · `profile_catalog` · `post_art` · `shop_popups` · `store_widgets` · `shop_item_screen` · `design_canvas`(일본어판 목록 한 줄) — **경로 상수만** 바꿨다(세션 9곳에 걸침).
- 지우기 전에 남길 것과 **바이트가 같은지 다시 확인**하고 지웠다. 확인: `analyze` 깨끗 · `test` 29/29 · debug APK 빌드 ·
  코드의 그림 경로 272개가 모두 실제 파일(변수 조합 10개는 못 풂). ⚠️ **화면 눈으로 확인은 못 했다**(기기 연결 없음).
- 대조 도구에 **`SHARED`** 표(전달본 자리 → 공용 한 벌) — 같은 그림이 계속 오면 `같음`, **한 폴더 판만 바뀌면 `🟠 공용 그림 다름`**(고치면 쓰는 화면 전부 바뀐다),
  새 그림이 이미 다른 곳에 있으면 `⚠️ 같은 그림이 이미 있다`. 화면 폴더마다 따라오는 `button_prime`, 친구 `button_receive_*`도 표에 넣었다.
  지금 대조: 같음 365 · 다름 8 · 🟠 공용 다름 5(`button_prime` 새 규격) · 새 그림 6.
- 📌 이 덕분에 **세션이 모든 리소스를 뒤질 필요가 없다** — 자기 화면 폴더만 보고 도구를 돌리면 겹침은 도구가 알려 준다(공통 규칙 §1).

### 2026-11-15 [그 외] — 그래픽 전달 폴더가 `Plan_Chat\그래픽 소스`로 · 시안 구별법 다시 못 박음

사용자가 `D:\Plan_Chat\그래픽 소스\`를 넣었다 — **옛 `UI\Scene_*`와 같은 것을 다시 담은 폴더이고 앞으로 이 방식만 쓴다.**
폴더 이름이 한글이 됐다(`포스트 화면` · `달빛가든 화면` · `대화방 화면` · `채팅창` · `친구방 화면` · `프로필 화면` · `달빛 한마디 화면` · `상점 화면 (신버전)/(구버전)`).
**저장소 에셋 폴더(`assets/images/scene_*`)는 그대로 둔다.**

🚨 **시안 구별법(사용자 확인)**: 각 폴더에 `Example/`이 따로 없고 리소스와 함께 있다. **이름이 한글이고 완성된 화면이면 참고 화면이지 리소스가 아니다.**
11-14 상점 세션이 같은 규칙을 이미 적어 뒀고(공통 규칙 §1 · 메모리) 이번에 사용자가 다시 확인했다. 덧붙인 것: **폴더 이름이 한글인 건 상관없다 — 파일 이름으로 판단한다.**
실제로 `그래픽 소스` 전체의 한글 파일명 103장은 **전부** `…좌표값` · `…참고화면` · `화면 확인 샘플`이었다(실제 리소스 중 한글 이름 0장).

| 한 것 | 내용 |
|---|---|
| `.claude/content-sessions.md` §1 | 세션 표를 새 폴더 이름으로 · **옛 `UI\Scene_*` ↔ 새 폴더 ↔ 저장소 에셋 대조표** · 시안 규칙에 "폴더 이름 한글은 무관, 파일명으로" · §2 대조 명령 경로 |
| 스킬 여덟 | UI 줄 끝에 새 경로 + 시안 구별 한 줄 · 설명(description)의 경로 |
| `tools/spec/compare_ui_delivery.py` | 한글 폴더 → `scene_*` 짝 표 **`KOREAN_DIRS`** · 한글 파일명 시안 건너뛰기 `is_mockup` · `상점 화면 (구버전)` 건너뛰기 · 짝 없는 폴더 경고 · 기본 경로 |
| `tools/README` · `08` | 새 경로와 규칙 |
| `09` §0 | 대조 결과 중 **각 세션 몫을 그 세션 줄에 "미반영"으로**(손대지 않음) |

**대조 결과**(`compare_ui_delivery.py "D:/Plan_Chat/그래픽 소스"`): 같음 **361** · 이름 같고 다름 **8** · 새 그림 **15** · 저장소에만 1 · 시안 65장 건너뜀.
- 다름 8: 포스트 `button_boost`·`button_postalbum`(규격) · 가든 `button_Moonlight_kr`(335×96→351×121)·`button_prime`(248×83→277×92, 공용 상단) ·
  대화방 받은 신청 `button_profile`·`button_view trans`(규격) · 달빛 한마디 타이틀 `back_friends_kr/jp`(일부 영역)
- 새 그림 중 진짜 새것: 가든 `button_Moonlight_jp` · 프로필 미리보기 `button_friend`·`button_talk` · 한마디 `button_addphoto_m` · 상점 `frame_primealbum_kr copy.png`(이름에 ` copy`)
- 나머지 새 그림은 **이미 안 들이기로 한 것**이다 — 여러 화면 폴더에 따라온 `button_prime`(공용은 가든 것 하나) · `icon_next`(대화방에서 안 씀) · 친구 `button_receive_*`(대화방 것과 같아 한 벌)

### 2026-11-15 [상점] — 프라임 부스트 **매달 +10 누적**으로 고침 · 가든 노출 믹싱 **6:4 → 5:5**

- 🔁 **사용자 고침(2026-11-15)**: 프라임 부스트는 "매달 10개로 다시 채움"이 아니라 **매달 10개씩 계속 더해진다**(안 쓰면 쌓인다).
  `StoreService.refreshPrimeBoosts`가 `addBoostStock`으로 더하고, 배치가 멈춰 있던 동안 지난 30일 묶음 수만큼 한 번에 더한다(`boost_granted_at`을 그만큼 앞으로). 구독 시작 시도 더하기(`activatePrime`). `setBoostStock`은 쓰는 곳이 없어져 지웠다.
  🔁 **같은 날 한 번 더 고침** — "구독이 끝나면 프라임 구독분이 사라진다"는 **패스(앨범·자동 번역)에만** 맞다(시간제).
  **부스트는 한 개씩 쓰는 물건이라 구독이 끝나도 프라임 구독분이 남고, 그때도 프라임 구독분부터 쓴다**(사용자 2026-11-15).
  → 배치의 프라임 부스트 삭제(`deleteOrphanPrimeBoostStock`)를 지웠다. 확인: 프라임 10 + 상점 5 → 구독·프라임 패스 만료 → 배치 →
  패스는 사라지고 부스트는 **프라임 10 · 상점 5 그대로** → 사용 시 **PRIME에서 1개**(9 · 5). 시험 계정 `shop1115b-…`.
  ⚠️ V31 마이그레이션 주석에는 옛 규칙("10개로 다시 채운다")이 남아 있다 — 적용된 마이그레이션은 체크섬 때문에 고치지 않는다.
- 🧭 **가든 몫을 대신 고쳤다** — 기획서 261111 4-1 일반·부스트 포스트 섞는 비율 **6:4 → 5:5**(`app.garden.mix`, `GardenProperties` 기본값, 주석 · 01·04 문서). 11-14에 "가든 몫"이라고만 적고 안 고쳤던 것을 사용자가 짚었다.
  5:5면 "부스트 풀이 더 크면 비율을 뒤집는다" 규칙은 뒤집어도 같아서 사실상 꺼진다(코드는 그대로 — 비율이 다시 바뀌면 살아난다).
- 확인: 서버를 잠깐 띄워 새 계정으로 프라임 구독 → 1개 사용(9) → `boost_granted_at`을 61일 전으로 → `POST /internal/scheduler/expire-benefits` → **29**(9 + 20) · 한 번 더 돌려도 29(두 번 안 준다). 끝나고 서버·DB를 다시 껐다. 시험 계정 `shop1115-…`이 생겼다.
- 🧭 대화 신청 **하루 2회 무료·18시 초기화·루나 차감 제거**(기획서 261111 4-3)는 **아직 안 했다** — 가든 세션 몫으로 09 §0 가든 줄에 적어 두었다(사용자: 다른 세션 작업은 기록만).
  → 같은 날 가든이 반영했다(09 §0 가든 줄).
- 그래픽 대조(이 PC, 세션 시작 때): `상점 화면 (신버전)` 201장 전부 저장소와 같다. 09에 "미반영"으로 적었던 `frame_primealbum_kr copy.png`는
  `frame_primealbum_kr.png`로 이름이 바로잡혀 다시 왔고 한·일 모두 `scene_shop/item/(ja/)frame_primealbum.png`와 바이트까지 같아 할 일이 없다 → 09 상점 줄 정리.

### 2026-11-14 [상점] — 기획서 261101·261111 + `Scene_Shop(New)`: **루나 상점 폐지**, 상품별 구매·관리 화면 · V31(프라임 구독분 / 상점 구매분)

사용자가 기획서 둘(**261101 · 261111**, 충돌하면 261111)과 새 리소스 `Plan_Chat\UI\Scene_Shop(New)`(201장)를 넣었다.
🚨 **이번부터 시안이 `Example/` 폴더 없이 리소스와 섞여 온다** — 한글 이름 + 화면 전체 완성형 = 시안(사용자, 프로젝트 전체 규칙 → content-sessions §1 · 14 §1-1).

**기획서 261111 10장 요지** — 루나가 없다. 프라임 멤버십(구독) + 개별 상품 셋(포스트 부스트 5·10개 · 포스트 앨범 7·30일 · 자동 번역 7·30일)을 **결제창으로 바로 산다**.
상품마다 [구매] 화면 / [관리] 화면(미사용 보유분이 있으면) · 구매 완료 팝업 → [보유 상품 확인] → 관리. 관리 화면은 **[프라임 구독분]과 [상점 구매분]을 따로**, **프라임 구독분 먼저 사용**.
부스트는 [사용하기 (1개)] → 확인 팝업 → 사용, 쓰는 중엔 그 칸에 `이용 중`. 프라임은 구매 완료 팝업이 새로 생겼다.

✅ 사용자가 정한 것(2026-11-14): **루나는 상점 화면·상단 [루나] 버튼까지** 걷어낸다(서버 루나 지갑·대화 신청 차감은 남겨 대화방·가든 세션에 넘김) ·
프라임 부스트는 **매달 10개로 다시 채움**(남은 건 사라짐, 구독이 끝나면 사라짐) · 상점 패스는 **프라임이 끝난 뒤부터** 흐른다.

| 무엇 | 어떻게 |
|---|---|
| 화면 | `shop_item_screen.dart` 하나가 **구매 / 관리**를 보유 상태로 고른다(보라 바탕 `back_shop`). 팝업은 `shop_popups.dart`(상품 구매 완료 · 프라임 구매 완료 · 부스트 사용 확인) |
| 문 | `BoostScreen.route`·`PassScreen.route`(포스트 [포스트 부스트]·[포스트 앨범], [번역] 버튼들) → `ShopItemScreen` — 부르는 쪽은 그대로. 구매 화면의 [프라임 멤버십 구독 시 ›] 배너 → 프라임 |
| 🗑 루나 | `luna_store_screen`·`luna_charge_screen`·`luna_popups` 삭제 · 상단 [루나] 버튼 삭제(**`art_top_bar`·`night_header`·가든 `garden_screen`·포스트 `home_screen`** — Prime이 오른쪽 끝으로) · `/store/luna:purchase` 삭제 · 옛 루나 그림 97장 삭제 |
| 서버 | **V31** — `boost_inventory`·`user_entitlements` 출처(PRIME/STORE)별 행 · `boost_activations.source` · `subscriptions.boost_granted_at`. 설정 `shop-products`(현금, 표시용 기준가) · 6개월 프라임도 부스트 10개(매달) |
| 규칙 | 결제 기록 **전에** 상점 구매분 보유 → 409 `STORE_ALREADY_OWNED` · `useBoost`는 PRIME부터 · 프라임 시작 시 흐르던 상점 패스를 남은 시간째 멈춤(`pauseStoreEntitlements`) · 혜택 판정은 `started_at <= now` 행만 · 배치(10분)가 30일마다 프라임 부스트 10개로 + 끝난 구독의 프라임 구독분 삭제 |
| 프라임 | 구매 완료 팝업 추가 · 혜택 셋째 줄 `대화 신청 및 음성 메시지 무제한`(시안) |

- 그림: `Scene_Shop(New)` 폴더마다 같은 그림이 겹쳐 와서(바이트까지 같다) `assets/images/scene_shop/item/` 한 벌(62장, 일본어판 18) — 08 §3-1. 프라임 화면 그림은 바뀐 것이 없다.
- 문구: 새 `shop*` 키 · 쓰는 곳이 없어진 루나·충전 키 22개 삭제 · `test/l10n_test.dart` 견본 키 넷 교체.
- 🧭 **다른 세션 몫(기획서 261111에서 바뀐 것)** — 가든: 일반·부스트 포스트 섞는 비율 **6:4 → 5:5**(4-1) · 대화 신청: **하루 2회 무료, KST 18시 초기화, 루나 차감 없음**, 무료를 다 쓰면 *"오늘의 무료 대화 신청을 모두 사용했어요. 프라임 멤버십 회원은…"*(4-3) · 3-1 [포스트 앨범 패스]·[포스트 부스트] 버튼은 **구매 화면**으로(상점이 처리) · 그 밖에 "Prime 구독" → "프라임 멤버십 구독", "자동번역 패스" → "자동 번역" 같은 이름 정리.
- 판단으로 채운 자리는 [10 §0-7](10-open-questions.md) — 가격(시안 자리 채움) · 부스트 사용 확인 팝업 그림 없음 · 다시 사기 조건 · 일본어 이름 · Prime 자리 · 옛 부스트 매수.
- 확인: API로 규칙 6가지(카탈로그 · 중복 409 ×2 · 프라임 시작 시 패스 멈춤 · 프라임부터 소비 · 쓰는 중 재사용 409) · 에뮬(Pixel_10) 한·일 — 부스트·앨범 관리, 부스트 구매 → 구매 완료 → 보유 상품 확인 → 사용 확인 팝업, 프라임 구매 완료 팝업.
  `flutter test` 29/29, `analyze` 깨끗. **DB·서버(8080, V31 적용)·에뮬을 다시 켰다.**
  📌 화면 확인용으로 시험 계정(`3c54ecd7…`)의 부스트·구독을 잠깐 바꿨다가 **기록한 값으로 되돌렸다**(부스트 상점 구매분 10 · 프라임 11-24까지). API 확인용 계정 `shop1114-…` 하나가 생겼다.

### 2026-10-31 [상점] — 루나 상점·충전·상품 관리·구매 완료를 `Scene_Shop/Luna*` 시안대로(밝은 바탕) · 부스트·패스 화면 폐지

새 전달본 네 폴더 97장(일본어판 31) — `LunaShop`(상점) · `LunaCharge`(충전) · `LunaBuyPrev`(상품 관리 팝업 넷) · `LunaBuyAfter`(구매 완료 팝업 셋). `PrimeSub`는 바뀐 그림 없음.
08 §3-1에 목록.

| 화면 | 무엇 |
|---|---|
| 루나 상점 | 보유량 배너 + 카드 셋(부스트 5·10개 · 앨범 패스 7·30일 · 자동 번역 7·30일). 옵션을 고르고 아래 버튼 — **[구매하기]** → 구매 완료 팝업 / 부스트 보유 → **[사용하기 ›]** / 쓰는 중 → **[사용 중 ›]** → 상품 관리 팝업 |
| 상품 관리 팝업 | 부스트: 보유량 · 종료 예정 · 남은 시간 · [사용하기 (1개)](쓰는 중엔 없음) · 패스: 사용 시작 · 종료 예정 · 남은 기간 · `이용 중`. 혜택 세 줄. 지갑을 지켜봐서 [사용하기]를 누르면 그 자리에서 바뀐다 |
| 구매 완료 팝업 | `구매가 완료되었어요!` · 산 것 · 혜택 세 줄 · [보유 상품 확인] → 상품 관리 팝업 |
| 루나 충전 | 카드 다섯(병 그림 1~5 · 한 줄 문구는 순서대로) · `○% 할인`(덤 ÷ 합계) · 리본 · 금액 버튼 = 목 결제 |

- 🧹 **`boost_screen.dart`·`pass_screen.dart`는 문만 남겼다** — `BoostScreen.route(kind)`·`PassScreen.route(kind)`가 `LunaStoreScreen.route(focus: kind)`로 간다.
  이미 가진 상품이면 들어오자마자 그 상품 관리 팝업을 연다(기획서 10-2-1 `사용`·`사용 정보` 화면). **부르는 쪽(`home_screen`·`chat_screen`·`daily_detail_screen`·`translate_pass_button`)은 안 건드렸다.**
- `store_widgets.dart`를 새로 썼다 — `ShopCanvas`(프라임 캔버스를 일반화: 줄일 틈 목록) · `ShopPopup`(시안 화면 좌표 그대로 · 짧은 폰은 높이에 맞춤) · `ShopBenefitBox` · `ShopKindArt`(종류별 그림·문구 표). 팝업은 `luna_popups.dart`. 옛 다크 위젯은 쓰는 곳이 없어져 지웠다.
- 🆕 서버: 카탈로그 `lunaProducts[].discount`(표시값) · `lunaPacks[].price`·`badge` · 지갑 `entitlementStartedAt` · **패스 중복 구매 409 `STORE_ALREADY_OWNED`**(기획서 "중복 구매 불가" — 루나를 빼기 전에 막는다) ·
  `upsertEntitlement`가 만료된 행을 살릴 때 `started_at`도 새로. 마이그레이션 없음.
- 문구 키: 새 `luna*`·`chargeTag*` 등 · 쓰는 곳이 없어진 `boost*`·`pass*`·`store*`·`charge*` **63개 삭제**(옛 부스트·패스 화면 몫).
- 일본어: 카드 설명 칸이 ≈ 12자라 문장을 줄였다 · 충전 한 줄 둘(3·5번째)도 줄였다.
- 판단으로 채운 자리 여덟은 [10 §0-6](10-open-questions.md) — 20% vs 25% · 기본 선택 · 부스트 보유 중 구매 · 구매 확인 · 사용 전 값 · 짧은 팝업 틀 · 충전 할인 표시 · 패스 팝업 제목.
- 확인: 에뮬(Pixel_10) 한·일 — 상점 · 충전(목 결제 200+1,000) · 상점으로 돌아가기 · 부스트 구매 → 구매 완료 → [보유 상품 확인] → 관리 팝업 · 앨범 패스 관리 · 포스트 화면 [부스트] 문 → 상점 + 관리 팝업.
  `flutter test` 29/29, `analyze` 깨끗. **서버는 8080으로 이번 코드로 다시 띄웠다**(지난번에 모두 꺼 둔 상태였다).
  📌 구매 완료를 보려고 시험 계정의 부스트 보유량을 잠깐 0으로 내렸다가 **10으로 되돌렸다**. 루나는 목 충전 1,200 − 부스트 400 = **400** 남아 있다.

### 2026-10-25 [상점] — 프라임 구독을 `Scene_Shop/PrimeSub` 시안대로 다시 그림(밝은 바탕) · [해지 신청 취소] API

기획서 261011 **10-1** + 시안 넷(`SubStart`·`SubManage`·`SubEnd`·`SubEndCancel`). 그림 30장 반입(08 §3-0, 일본어판 12장 포함).
`prime_screen.dart`를 통째로 새로 썼다 — 한 화면이 구독 상태로 세 모습이 된다.

| 상태 | 화면 | 아래 버튼 |
|---|---|---|
| 구독 전 | 요금제 카드 둘(**가로로 넘김**, 처음엔 1개월) · 혜택 다섯 줄 | [구매하기 ₩…] — `구매하기`는 그림, 금액은 폰트 |
| 구독 중 | **구독 정보**(PRIME n개월 · `이용 중` · 구독 요금 · 구독 시작일 · 다음 결제일) · 혜택 | [구독 관리] → 해지 팝업 |
| 해지 신청함 | 같은 틀, 마지막 줄만 **`이용 종료일`** · 안내 `○까지 … 일반 회원으로 전환` | [해지 신청 취소] |

- ✅ **"구독 중에도 요금제 목록을 보여 줄지"가 풀렸다** — `SubManage` 시안이 그 자리에 구독 정보를 둔다 → 안 보인다.
- 🆕 서버: `POST /me/subscription:resume`(해지 신청 취소, `ErrorCode.STORE_NOT_CANCELED` 추가) · `WalletDto.subscriptionStartedAt` ·
  `PrimePlanDto.price`(**표시용 기준가**, 설정 `prime-plans.*.price` 12,900/61,900 — 결제창이 붙으면 스토어 현지 가격으로 바꿀 것). 마이그레이션 없음.
  ⚠️ 실제 스토어에선 해지·재개가 스토어 쪽 동작이라 결제창이 붙을 때 웹훅과 함께 다시 볼 것.
- **좌표는 시안 숫자 그대로**, 화면 전체를 한 번에 줄인다(`_PrimeCanvas`). 시안은 2.44:1인데 20:9 폰은 세로가 모자라서
  ① 안내·버튼을 바닥 기준으로 붙이고 ② 타이틀 위·배너 아래·카드 아래의 빈 띠를 줄이고 ③ 그래도 모자랄 때만 통째로 축소한다. 스크롤 없음.
- 글자 크기는 **높이가 아니라 폭으로** 맞췄다 — 이 기기 글꼴이 시안 글꼴보다 좁아 높이로 맞추면 13%쯤 작아 보였다.
- 한국어 혜택 설명은 시안이 끊은 자리에서 `\n`(Flutter는 한글을 글자 단위로 끊어 `있/어요`가 됐다). 일본어는 한 줄 ≈ 20자라 문장을 짧게 다시 썼다.
- 문구 키 정리: 쓰지 않게 된 `prime*` 27개를 지우고 새 키 23개(ko·ja) · `test/l10n_test.dart`의 견본 키 `primeTitle` → `primeSubInfoSection`.
- 판단으로 채운 자리 다섯은 [10 §0-5](10-open-questions.md) — **관리 화면 [X]**(시안엔 없음) · 가격(엔화·6개월 월 환산) · 혜택 여섯째 줄 · 매달 부스트 · 일본어 문구.
- 확인: 에뮬(Pixel_10) 한·일 두 언어로 **구독 → 관리 → 해지 팝업 → 해지 상태 → 해지 신청 취소** 한 바퀴. `flutter test` 29/29, `analyze` 깨끗.
  🚨 8080 서버를 끄지 못해(권한) **8081에 서버를 하나 더 띄워** 확인했다(`--args='--server.port=8081'`, 에뮬 `adb reverse tcp:8081`).
  8080 서버는 **이 변경 전 코드**다 — 다음에 8080을 다시 띄워야 `resume`·시작일·가격이 나온다.
  📌 에뮬 계정은 지금 **PRIME 1개월 구독 중**(목 결제, 2026-11-24까지)이다 — 다른 세션의 무료 횟수 시험에 영향이 있다.

### 2026-10-25 [채팅창] — `Scene_Chat` 시안대로 다시 그림(밝은 바탕) · GIF 되살림(키 전)

`Scene_Chat` 19장을 `assets/images/scene_chat/`에 들이고(`pubspec.yaml` 한 줄 — **완전 재빌드 필요**)
`chat_screen.dart`를 시안 좌표대로 다시 그렸다. 상수는 새 `ChatArt`(`widgets/chat_art.dart`). 서버·마이그레이션 변경 없음.

| | 무엇 |
|---|---|
| 머리 | 뒤로 · 사진 틀 · `이름 나이`(이름만 굵게) · 국기 그림 · [⋯] — 모두 `y 190` 선. 사진을 누르면 [프로필 보기] |
| 안내 줄 | `작은 배려, 아름다운 대화`(🚧 그림이 없어 ARB `chatSlogan`) · [번역] 그림 + 상태 글자(`TranslatePassButton.labelOf` — 달빛 한마디와 같은 방식) |
| 말풍선 | 그림 9조각(함정 #94) · 상대는 얼굴 + 흰 말풍선 · 나는 노랑 · 시간은 말풍선 바깥 아랫변 |
| 음성 | `button_playback`/`playstop` + 파형(시안처럼 낮은 점 사이로 가끔 높은 막대). 녹음 중·완료는 **입력칸 안**에서 |
| 입력줄 | [GIF] · 칸 · [음성]↔[보내기](글을 치면 바뀜) / 녹음 중 [정지] / 완료 [녹음 삭제]·칸 안 [녹음 재생]·[보내기] |
| 뺀 것 | 매칭 안내 줄 · 읽음 ✓✓ · 😊 버튼과 **`emoji_sheet.dart`**(기획서 *"스마트폰 내장 기본 이미지 패널"* — 키보드 이모지) |
| 더한 것 | [대화방 나가기] **확인 팝업**(기획서 "안내 팝업" — 예전엔 누르자마자 방이 지워졌다) |

- **GIF** — 사용자 결정(2026-10-25) *"되살린다, 키는 나중에"*. 지금은 버튼만 있고 누르면 `GIF 검색은 아직 준비 중이에요`.
  키가 오면 남은 것: 검색 시트 · 메시지 종류 `GIF`(서버 `chat_messages.type` + 허용 도메인 검사) · GIF 말풍선
- ARB: `chatSlogan` · `chatGifNotReady` · `chatLeaveConfirm` 추가, `chatInputHint` → `메시지를 입력해 주세요`(시안은 `메세지` — 맞춤법을 따랐다),
  `chatMenuFriendRequest` `친구 요청` → **`친구 신청`**(기획서 5장), `chatMatchedNotice`·`chatEmoji`·`chatEmojiRecent` 삭제
- 검증: `analyze` 0 · `flutter test` 29/29 · 가짜 데이터로 화면을 찍어 시안과 대조(기본·글 입력·녹음 중·녹음 완료 네 모습)
- **에뮬(Pixel_10, `adb reverse`)에서 확인** — Nari ↔ `ゆい`(친구 방) · 소켓 `AUTH_OK` · 글 전송 · [GIF] 안내 · 녹음(권한 창 → 녹음 → 정지 → 미리듣기 → 전송) ·
  받은 음성 재생 · [⋯] 메뉴(친구 방이라 [친구 신청]은 숨김 — 기존 규칙) · 나가기 확인 팝업(취소). 대화는 `demo-chat-1~4`로 개발 DB에 넣었다
  - 고친 것 셋: ① 내 말풍선 최대 폭(`myReserve` 150 → 100 — 실기 폰트에서 시안 문장이 두 줄로 넘어갔다)
    ② 키보드가 올라오면 마지막 메시지가 가려졌다 → 키보드 높이가 늘면 맨 아래로 ③ [▶]→[Ⅱ] 순간 버튼이 한 프레임 사라졌다 → `gaplessPlayback`
  - 처음 한 번 받은 음성 재생이 조용히 실패한 적이 있는데 **재현되지 않았다**(서버는 파일을 정상으로 준다). 실패하면 `voice_player.dart`가 말없이 초기화한다
  - 확인 팝업(`ConfirmDialog`, 공용)은 어두운 상자라 밝은 채팅창 위에서 튄다 — 시안이 오면 함께
- 🚧 그림이 안 온 것 셋(08 §0-5): 안내 문구 · 노란 [정지] · [⋯] 패널. `참고화면.png`의 사진(+) 버튼은 기획서에 없어 안 만들었다

### 2026-10-25 [그 외] — 채팅창 `/chat` · 상점 `/shop` 세션 분리

사용자가 리소스 둘을 넣었다 — `Plan_Chat\UI\Scene_Chat`(21장 + `Example/` 좌표값·참고 화면) ·
`Plan_Chat\UI\Scene_Shop`(`PrimeSub/` 넷 `SubStart`·`SubManage`·`SubEnd`·`SubEndCancel` 38장, **`LunaShop/`·`LunaCharge/`는 빈 폴더**).
작업 공간으로 명령 둘을 만들었다 → 콘텐츠 세션 **아홉**.

| 명령 | 맡는 것 | 갈라 온 곳 |
|---|---|---|
| `/chat` 💌 | 기획서 261011 **5장 채팅창** — `chat_screen.dart` · 음성 · 이모지 · 서버 메시지·소켓 | `/talk`에서 떼어 냄(대화방은 6장 목록·받은 신청만) |
| `/shop` 👑 | 261011 **10장 유료 상점** — `lib/features/store/` · 서버 `store/`·`luna/` | "그 외"에서 떼어 냄 |

- 🚨 **`lib/features/chat/` 폴더와 서버 `chat/` 패키지를 `/talk`·`/chat`이 나눠 쓴다** — 화면 파일은 갈랐고 `chat_provider`·`chat_api`·`chat_models`·서버 `chat/`은 공용(공통 규칙 공용 파일 표에 추가).
- 상점은 **문이 남의 화면에 있다** — 상단 [Prime]·[루나](`art_top_bar.dart`), 포스트 [부스트]·[포스트 앨범], [번역 패스](`translate_pass_button.dart`). 문을 바꾸면 보고.
- 🚧 `/chat`이 먼저 물어야 할 것: **GIF를 되살릴지** — 예전에 키가 없어 *"문제 있을 경우 해당 기능 삭제"* 를 따라 뺐는데, 이번 전달본에 `button_chat_gif`가 왔고 261011 본문도 GIF(KLIPY·Tenor)를 적고 있다.
- `Scene_Shop` 그림 이름의 `_kr`/`_jp`는 **언어 변형**이다(프로필과 같은 규칙: 접미사 떼고 `_jp`는 `ja/`).
- 📌 **기획서 261011이 같은 이름으로 또 바뀌었다** — 지금 파일은 **2026-10-25 17:56 · 302,500,303바이트**(달빛 한마디 세션이 10-11에 본 갱신판은 303,499,904바이트).
  사용자도 *"완전 최신화는 아닐 수 있다"* 고 했다. 각 세션은 자기 장을 **본문 diff**로 다시 볼 것(`tools/spec/diff_docx_text.py`).
- 공통 규칙 표를 261011 장 번호로(상점 **10장**) · ARB 접두어에 채팅창 `chat*`·상점 `prime*`/`store*`/`boost*`/`pass*`/`luna*` · `/talk`·`/post` 스킬의 경계 문장 · 09 §0에 두 줄.

### 2026-10-11 [달빛 한마디] — 대댓글 시험용 더미 (`seed_word.py --me`)

사용자 요청 "대댓글 쓰고 싶은데 내 계정에 더미 댓글을". 같은 일을 또 할 것 같아 스크립트 옵션으로 넣었다.

```bash
python tools/demo/seed_word.py --me
```

- **내 한마디**(없으면 `temp-word-me`로 만든다)에 남이 단 1단계 댓글 5개(사진 1) → 내가 **2단계** 답글
- 그중 하나와 별도로 **끝난 대화**(남 → 나 → 남) 1 — 3단계라 더는 못 다는 안내를 볼 수 있다
- **남의 한마디 2개**(이번엔 ゆうと·ひなた)에 내 1단계 + 글쓴이 2단계 → 내가 **3단계**
- 다시 돌리면 더미 댓글에 **앱에서 단 답글까지** 함께 지운다(부모가 사라져 떠도는 줄이 안 남게). 내가 직접 쓴 한마디는 안 지운다
- 에뮬 확인: [내 한마디] → 댓글 8 → 민준 댓글을 눌러 "민준님에게 답글 남기는 중" → 보내기 → 2단계로 붙음(확인 뒤 지움)

### 2026-10-11 [달빛 한마디] — 기획서 261011 **갱신판** 대조 (같은 이름, 15:37 · 303,499,904바이트 · 그림 31장)

같은 파일명으로 다시 왔다(아침 판 303,012,043바이트 · 그림 30장). 아침 판에서 뽑아 둔 본문과 통째로 diff(함정: 이름이 같아도 내용이 바뀐다).

| 바뀐 곳 | 내용 | 결과 |
|---|---|---|
| 9-1 | [오늘의 질문]·**[내 한마디 등록]에서 작성된 답변글**도 KST 18시 초기화 | ✅ 답은 원래 질문 단위라 18시에 새 질문으로 넘어간다. 더해서 **18시가 지나는 순간 쓰던 등록 시트를 닫는다**(그대로 두면 지난 질문에 쓴 글이 새 질문의 답이 된다) |
| 9-2 | 댓글 규칙을 본문에 적음 — 1단계 = 글쓴이 빼고 누구나 · 2단계 = 글쓴이만 · 3단계 = 1차 댓글 쓴 사람만 | 바꿀 것 없음(이미 그대로 — docs/01 §댓글) |
| 9-2 | **[사진 추가]** → 입력창 위에 **썸네일** 표시, 거기서 확인·제거, 전송 완료까지 유지, [메시지 등록]으로 전송 | ✅ 썸네일 줄을 새 그림 **image26** 대로 다시 그림 — 썸네일 · `사진 1/1` · `사진이 첨부되었습니다.` · ✕(등록 시트 `button_wordclose`). 썸네일을 누르면 크게 본다 |
| 9-2 | "댓글 정보는 하단에서 올라오는 Bottom Sheet" — 문장은 **남아 있다**(줄 순서만 바뀜) | 그림 image25가 **댓글을 본문 아래에 이어 그린 모양으로 바뀌어** 지금 화면과 같다 → 그대로 둔다 |
| 10장 | **유료 상점 9 → 10장** — 번호 겹침이 풀렸다 | 문서의 "9.로 겹친다"를 고침(`content-sessions` · `/word`) |
| 그림 | image25(답글 목록·상세) 다시 교체 · **image26(답글 사진 등록 썸네일) 새로** | 목록 셀에 [원문보기]가 그려졌다 — 이미 그렇게 했다 |

- ❓ **상세의 ♥·💬 옆 숫자**: `Reply Detail/Example` 좌표 그림엔 `124`·`15`가 있는데 같은 폴더의 참고 화면과 갱신판 image25엔 **없다**. 지금은 **보이게** 뒀다(본문 "좋아요 수치 1증가") — 확인 대기.
- 에뮬 확인: 상세 → [사진] → 앨범 → 썸네일 줄(시안대로) → 썸네일 누르면 크게 → ✕로 지움. 에뮬 앨범에 시험 사진 1장(`/sdcard/Pictures/word_sample.jpg`)을 넣어 뒀다.
- 공용 파일 안 건드림. ARB `dailyCommentPhotoTitle`·`dailyCommentPhotoAttached`(ko·ja).

### 2026-10-11 [달빛 한마디] — [답글 상세] 다시 그림 (`Scene_Word/Reply Detail` · 기획 메모, 기획서는 아직 옛 판)

**받은 것**: `Reply Detail` 17장 + 시안 2장, 그리고 `Reply List/button_view trans_m`(목록 [원문보기]) 1장. 기획서는 갱신 전이라
사용자가 기획 메모를 대화로 줬다(기획서보다 우선):

| 기획 메모 | 결과 |
|---|---|
| 이름 **바로 아래부터 스크롤** | ✅ 머리(`<` · 얼굴 · 이름 나이 · 국기)와 아래 입력줄은 고정, 그 사이(본문 · 큰 사진 · ♥/💬 · [번역] · 댓글)만 스크롤 |
| "시스템 이모티콘 호출"은 이모티콘이 아니라 **사진** | ✅ 입력줄 왼쪽 = 사진 첨부(촬영/앨범 시트, 1장). 🚧 단추 그림이 안 와서 노란 원 + 아이콘 |
| 댓글에 **시스템 이모지** | ✅ 자판의 이모지를 그대로 받는다(50자는 코드포인트로 — 이모지가 섞여도 서버와 같은 셈) |
| 댓글·대댓글 규칙은 기존과 같음(A → B → A) | ✅ 그대로 — 줄을 누르면 답글 대상을 고르고, 못 고르는 줄은 이유를 말한다 |
| 대댓글 앞에 **`ㄴ`** | ✅ `icon_link` — 2단계 `128`, 3단계 `211`에 붙고 얼굴은 `170`·`251`로 들어간다 |
| 보내기: **회색이다가 글이 들어가면 노랑, 노랄 때만 눌림** | ✅ `button_message_normal` ↔ `_color` |

**정한 것**
- 🧱 261011 본문은 "댓글 정보는 하단에서 올라오는 Bottom Sheet"인데 시안·메모는 **본문 아래에 이어 그린다** → 시안대로 **한 화면**.
  그래서 가든 공용 댓글 시트는 **이 화면에서 안 쓴다** — 답글 자격·번역(창 단위 5회) 로직을 같은 식으로 옮겼다. 공용 시트는 손대지 않았다.
- 큰 사진은 **있을 때만** 그린다(시안의 빈 흰 카드를 빈 채로 두지 않는다). 누르면 원본 팝업.
- `•••`는 가든 댓글 창과 같은 메뉴([프로필 보기] / [대화 신청]). 🚧 그림이 없어 아이콘.
- 💬를 누르면 입력칸으로 간다(새 댓글). 내 한마디면 힌트가 "댓글을 눌러 답글 달기"(포스트와 같은 문구)이고 보내면 이유를 말한다.
- 목록 [원문보기]를 새 그림(182×53)으로 바꿨다. 상세에서 돌아오면 목록 숫자를 다시 읽는다.

**공용 파일**(전부 덧붙이기만 — 다른 화면 동작은 그대로)
- 서버 `comment/`: `CommentDto.authorAge`(+ 엔티티·매퍼 `birth_year`) — 포스트 댓글 응답에도 실리지만 가든 창은 안 그린다
- 앱 `garden/data/models/feed_item.dart`의 `Comment.authorAge` · `shared/widgets/translate_pass_button.dart`의 `labelOf()`(글자만 꺼내 쓰기)
- `pubspec.yaml` 한 줄 · ARB `dailyCommentHint`·`dailyCommentSend`·`dailyLike`(ko·ja)

**검증**: 서버 재기동(다른 세션이 띄운 서버를 내리고 다시 띄움) · `verify_word` 23/23 · `analyze` 0 ·
에뮬: 結衣 상세(댓글 4 — `ㄴ` 두 단계·나이·국기·`•••`·[번역 | 준비 중]) → 글을 치면 보내기가 노랑 → 보내면 댓글 5 · 서연 상세(사진 카드).
⚠️ 처음엔 `frame_commentphoto`를 사진 **위에** 얹어 사진이 하얗게 가려졌다 — **속이 흰 카드**였다(08 §0-4).

### 2026-10-11 [달빛 한마디] — 기획서 261011 9장 · `Scene_Word` 첫 전달본 · 답변글 200자(**V29**) · 등록해야 목록이 열린다

**받은 것**: `D:\Plan_Chat\기획서\달빛톡 기획서_261011.docx`(303,012,043바이트 · 그림 30장) + `D:\Plan_Chat\UI\Scene_Word`(그림 32 + 시안 6).
261002와 본문 diff — **77줄**, 거의 전부 9장. 그림은 image24·25(달빛 한마디 네 화면)가 바뀌고 image26이 빠졌다.

**261011 9장 — 무엇이 바뀌었나**

| | 261002 | 261011 |
|---|---|---|
| 흐름 | 타이틀 → [참여하기] → **목록** → 작성 버튼 | 타이틀 → [참여하기] → **[내 한마디 등록]** → [등록하기] → **[답글 목록]**. **등록해야 목록 열람** |
| 타이틀 | 댓글·좋아요 한 사람 수 + 남은 시간 | 남은 시간만, **분까지만**. `<` 나가기 → 메인 |
| 글자 수 | 100자 | **200자, 띄어쓰기 포함** |
| 목록 | 최신순/인기순 | [최신]/[인기], **아래에서 올라오는 시트**, **자동 번역 + [원문 보기]**, 얼굴 → [프로필], [나가기] → 메인 |
| 상세 | 8-2(번호 오류) | 9-2 [답글 상세] — 댓글 정보가 아래에서 올라오는 시트, 번역은 "해당 창 5회 무료" |

**대화 중 사용자 결정**(기획자와 나눈 이야기, 기획서보다 우선 — 신뢰 순서):

| 묶음 | 내용 | 결과 |
|---|---|---|
| **A**(지금 그림·기획으로 됨) | [참여하기] → 등록 시트가 **아래에서 위로** 올라온다 | ✅ `DailyIntroScreen` 안에서 320ms 올림 |
| A | `✕` → **애니메이션 없이 뚝 사라지고, 쓴 글·사진도 초기화** | ✅ 컨트롤러를 0으로 떨어뜨리고 시트를 트리에서 뺀다(다시 열면 빈 시트). 뒤로 키도 같다 |
| A | 답변글 **200자** — 시안의 `0 / 300`은 오류 | ✅ V29 + 설정 + 앱 `0 / 200`. **코드포인트로 통일**(함정 #82 해소) |
| A | 나라가 다르면 목록 셀만 자동 번역(지금은 기능 없음) + **[원문보기]를 셀 오른쪽 위**에 | ✅ 자리·상태만. 번역이 붙으면 `_translated`만 채운다 |
| A | 같은 나라면 [원문보기]가 **안 보이고 안 눌린다** | ✅ 대화방·친구·프로필의 "흐리게 자리만"과 **다르다** — 여기는 아예 없다 |
| **B**(UI·기획이 더 와야 함) | [답글 상세]: 유저 이름 **바로 아래부터 스크롤** | ⏸ 대기 |
| B | 시안의 "시스템 이모티콘 호출"은 이모티콘이 아니라 **사진** 첨부 단추다 | ⏸ 대기 |
| B | 댓글 입력에서 **시스템 이모지**를 낼 수 있게 | ⏸ 대기 |
| B | 댓글에 **보내기 버튼** 추가 | ⏸ 대기 |
| B | 댓글·대댓글 규칙은 기존과 같다 — **A → B → A까지**(A=댓글 단 사람, B=글쓴이) | ⏸ 지금 공용 댓글 규칙(3단계) 그대로라 바꿀 것 없음 — 상세를 다시 그릴 때 확인 |

**한 것**

| 영역 | 파일 | 내용 |
|---|---|---|
| 에셋 | `assets/images/scene_word/{title,reply_register,reply_list}/`(+`ja/` 셋) · `pubspec.yaml` 6줄 · `DesignCanvas.localizedAssets` 5줄 | 08 §0-4 |
| 타이틀 | `daily_intro_screen.dart` | 배경 한 장 위에 **같은 배율로** 얹는다(`_Canvas` — 위에 붙여 덮고, 시계·[참여하기]는 화면 아래 기준). 질문은 구워진 카드 기울기(≈-10°)대로 돌림. 남은 시간 `HH : MM`, 0이 되면 새 질문을 읽는다. 이미 답했으면 [참여하기] → 바로 목록 |
| 등록 | `widgets/daily_write_sheet.dart`(새) · `daily_write_screen.dart` **삭제** | 시안 좌표 그대로. 키보드가 글칸을 덮으면 **그만큼만 시트를 올린다**(스크롤 없음). 200자 넘으면 잘라 내고 `200자까지 입력할 수 있어요` — **키보드 위에** 띄운다(함정 #91). 빈 글·사진 올리는 중엔 이유를 말한다 |
| 목록 | `daily_list_screen.dart` · `widgets/word_art.dart`(새) | 아래에서 올라오는 전환. 셀 = 얼굴(누르면 [프로필 보기], 내 것 빼고) · 이름 · 국기 · `● ON`/`N분 전` · [원문보기] · `>` · 글 · 사진 · 좋아요·댓글. 틀은 9조각(함정 #90 방식) |
| 서버 | `DailyQuestionService` · `DailyAnswerDto`(+`photoUrl`·`online`) · 매퍼(얼굴 칸 조인) · `application.yml` 200 · **V29** | 목록·남의 상세는 내 답이 없으면 403 `DAILY_ANSWER_NOT_YET` |
| 공용 | `request_message_input.dart`에 `codePointLimit()` 하나 | **대화방·친구 화면 동작은 그대로**(기존 규칙을 밖으로 꺼냈을 뿐) |
| 도구 | `compare_ui_delivery.py`(나라 접두어 `icon_mmflag_`) · `tools/verify/verify_word.py`(새) | |
| ARB | `daily*` — 참여 인원·미션 안내 삭제, `dailyWriteEmpty`·`dailyWriteUploading`·`dailyViewOriginal` 추가, 일본어 이름 「月のひとこと」 | |

**검증**: 서버 재기동 → **V29 적용** · `verify_word` **18/18**(등록 전 403 · 이모지 섞인 200자 통과 · 201자 거절 · 남의 상세 403 → 등록 뒤 열림 · 셀 재료) ·
`flutter analyze` 0 · `flutter test` 29/29 · **에뮬(Pixel_10, Nari)**: 타이틀 → 시트 올라옴 → 글 쓰고 `✕` → 뚝 사라짐 → 다시 열면 빈 칸 →
205자 입력 시 200에서 멈추고 안내가 키보드 위 → 등록 → 목록(JP 사용자 칸에만 [원문보기]) → [인기] → [내 한마디] → [나가기] → 가든.
200자 + 사진 칸으로 셀이 틀 원래 높이(647)를 넘어도 틀이 따라 늘어나는 것까지 봤다.

**남은 것 · 물어볼 것**
- 🏮 B 묶음 전부 — [답글 상세] 그림이 오면. 지금 상세는 옛 어두운 화면 그대로다
- 셀의 `3분 전`과 `● ON`: 시안 두 칸이 하나씩 보여 줘서 **"접속 중이면 ON, 아니면 쓴 지 얼마"** 로 읽었다 — 기획 확인 대기
- 일본어판 없는 그림 5장(08 §0-4) · `[원문보기]` 전용 그림 · 눌린 [최신]/[인기] 투명 판
- 목록은 **첫 20개만** 읽는다(페이지 넘김 없음 — 예전부터). 참여가 많아지면 붙일 것
- 등록 전에 올린 사진을 `✕`로 버리면 저장소에 남는다(화면엔 안 나온다)
- 📌 **다른 세션 몫**: 261011에서 **3-1 포스트 등록**에 4줄이 늘었다 — *유료 → 무료 전환 시 기존 사진은 지우지 않고,
  메인 + 다음 슬롯 1장만 공개, 나머지는 잠금 표시, 재구독 시 다시 이용*. `/post` 세션에 알릴 것

**이어서 — 사용자 지시 셋**(같은 날)

| # | 지시 | 결과 |
|---|---|---|
| 1 | 타이틀 질문 글이 편지보다 덜 기울었다 — **오른쪽을 조금 더 올릴 것** | ✅ `WordArt.questionAngle` -10° → -12° → **-11°**(-0.17 → -0.21 → -0.192 rad, 12°는 과하다고 다시 지시) |
| 2 | **한 번 참여하면** 다음 질문(18시)까지 **타이틀을 띄우지 않고 바로 목록** | ✅ 가든 입구는 그대로 `DailyIntroScreen`을 열고, 오늘 답했으면 **타이틀 대신 목록을 그린다**(읽는 동안은 그림 없이 로딩 — 타이틀이 번쩍이지 않게). 들어올 때마다 새로 읽는다(함정 #93). provider 셋을 `autoDispose`로 — 정렬도 들어올 때 [최신]으로 돌아간다 |
| ❓ | vwordA의 검은 네모는 사진인가 → 사진이면 누를 때 **가운데 팝업으로 원본**, 배경을 누르면 닫힘 | 사진 칸이 맞다 — 검증하며 DB에 **파일 없는 가짜 키**를 넣어서 검게 보였다. ✅ 셀 사진을 누르면 공용 `showOriginalImage`(원본 비율, 배경·✕로 닫힘), 사진 밖을 누르면 그대로 상세. 진짜 사진으로 확인 |
| 4 | 사진 등록도 **사진 촬영 / 앨범에서 가져오기** 둘 중 고르게(포스트·프로필에 있는 것) | ✅ 공용 `PhotoSourceSheet`를 그대로 씀(제목 `한마디 사진 등록`, ARB `dailyPhotoSheet*`). 열기 전에 자판을 내린다(함정 #88). 에뮬에서 카메라·사진 선택기 둘 다 열리고 취소하면 시트로 돌아오는 것 확인 |
| 5 | **내 글에는 좋아요·댓글을 하면 안 된다** — 지금 어떻게 돼 있나 | 이전: **둘 다 됐다**(서버 `like()`에 본인 확인이 없었고, 1단계 댓글은 "누구나"). ✅ 서버가 막는다 — `DAILY_ANSWER_SELF_LIKE`·`DAILY_ANSWER_SELF_COMMENT`(403). 상세의 하트는 내 글이면 부르기 전에 이유를 띄운다. **남이 단 댓글에 내가 답글**(A → B → A의 B)은 그대로 된다. 포스트 댓글(가든)은 안 바꾸려고 공용 `CommentService`가 아니라 `DailyQuestionService`에서 막았다 |
| 6 | 다른 유저가 사진·글을 올린 것처럼 **더미** | ✅ `tools/demo/seed_word.py` — 임시 유저 40명 중 14명(한 7·일 7)이 답(사진 12 · 200자 가까운 긴 글 1) + 좋아요 56 · 댓글 33(A → B → A 스레드 포함). 18:05에 지워지니 다음 날 다시 돌릴 것 |

- ⚠️ 댓글 창은 가든과 **공용**이라 내 글에서도 입력칸이 보인다 — 보내면 서버가 막고 이유를 띄운다. 입력칸 자체를 숨기는 건 [답글 상세]를 다시 그릴 때(B 묶음) 한다.
- 검증 `verify_word` **23/23**(내 글 좋아요·1단계 댓글 403 · 남의 댓글에 답글은 됨). 서버 재기동.
- `● ON` = 접속 중, 아니면 `N분 전` — **사용자 확인으로 확정**.
- 실기 확인: 미참여 → 타이틀 → 등록 → 목록 → [나가기] → 다시 들어가면 목록 바로 → DB에서 내 답을 지우고 다시 들어가면 타이틀(18시 넘김과 같은 상황).

### 2026-10-04 [친구] — 친구 셀 글자·간격 · [친구 관리] 20% · 관심사 줄을 가든 그림으로 · 신규 `N`은 7일 규칙

| # | 지시 | 결과 |
|---|---|---|
| 1 | 원형 칸: 이름·지역·접속 줄 간격 10%씩 ↑ · 나이 = 이름 크기 · 지역·접속 글자 +1 | ✅ `FriendArt.cityTop`/`presenceTop`을 줄 간격 ×1.1로(이름 줄은 제자리) · 나이 40 → 44 · 지역 36 → 37 · 접속 30 → 31 |
| 2 | [친구 관리] 메뉴 20% ↑(카드·이미지·글자) | ✅ `_ManageMenu._grow = 1.2` — 폭 515 → 618, 줄 114 → 137, 아이콘·글자·손잡이 함께 |
| 3 | [친구 포스트 정보] 관심사 줄 → 가든 `Interest_movie`와 같은 그림, 없으면 안 나오게 | ✅ **`GardenArt.interestArt`를 같이 쓴다** — 그림 없는 관심사는 감추고 앞 칸부터 채움. 글자 임시 칩(`_PlaceholderChip`) 삭제. 보일 칩이 0개면 **하트도 감춘다**(하트 혼자면 빈 줄 같다) |
| 4 | 새 친구를 열어 봐도 `N`·탭 숫자 `2`가 안 줄어든다 | ⏸ **버그 아님 — 기획 규칙.** 261002 7-1 "[신규 등록]은 수락 … 시점부터 **7일간 유지**(N마크 포함)" · 탭 숫자 = 신규 등록 수. 서버 `newlyAdded` = `accepted_at` 7일(`app.friend.new-days`). 받은 신청 `N`(열면 꺼짐, V27 `viewed_at`)과 **뜻이 다르다** |

- 그림이 오면 `GardenArt.interestArt`에 한 줄 → 가든 카드와 친구 포스트 정보에 함께 나타난다.
- **에뮬 검증**(Nari): 친구 2(ゆい·예준, 둘 다 N) — 줄 간격·나이 크기 확인 · ゆい 포스트 정보: 관심사(FASHION·GOLF·JPOP, 그림 없음) 줄 없음 ·
  `[원문보기]` 진함(JP↔KR — 앞 작업의 나라 규칙도 여기서 확인) · [친구 관리] 커진 메뉴가 패널 위에 맞게 뜬다. `영화` 칩이 실제로 서는 모습은 영화 관심사 친구가 없어 못 봤다.

### 2026-10-04 [친구] — 받은 신청 손질 (기획서 261002 7-2) — 대부분 공용 조각으로 이미 들어와 있었다

사용자 지시 여섯 가지를 확인·반영했다. **대화방 세션이 같은 날 공용 조각(`talk_cell.dart`·`request_popup.dart`)을
먼저 고쳐서**(c2bac20 · 56f3368) 친구 쪽은 `[원문보기]` 규칙만 남아 있었다.

| # | 지시 | 결과 |
|---|---|---|
| 1 | 받은 신청 빨간 점 숫자 20% ↑ | ✅ 공용 `RedDot`(대화방이 고침) — 친구 탭도 같은 `ArtTabs` |
| 2 | 셀 사진이 프로필 사진인지 | ✅ 맞다 — `FriendMapper.xml` `p.photo_key` = **얼굴 사진**(V28 이후에도 목록용 칸). 그대로 |
| 3 | 팝업 신청 한마디 20% ↑ | ✅ 공용 `PopupPanel` 38 → 45.6 |
| 4 | 팝업 사진 = 포스트 사진 · 탭 넘기기 · 2번째부터 잠금 | ✅ 공용 `PopupPhotoArea`(가든 카드 규칙) — 친구 화면은 이미 `postInfoProvider`를 넘기고 있었다 |
| 5 | `[프로필]` → 상대 프로필 | ✅ 원래 `showProfileView` |
| 6 | `[원문보기]` 나라 규칙 | 🆕 **친구 두 화면에 넣음** — 다른 나라면 눌림, 같은 나라면 흐리게·반응 없음 |

- 6은 [친구 요청 상세](`friend_request_screen.dart`)와 [친구 포스트 정보](`friend_post_screen.dart`) **둘 다**다.
  기획서 261002는 7-2에만 "동일 국가 미노출"을 적었지만, 같은 패널·같은 버튼이라 한 규칙으로 맞췄다.
  기획서는 "미노출"이고 사용자 결정은 "흐리게·반응 없음" → **대화 중 결정이 앞선다**. 회색 그림이 오면 `TalkArt.viewOriginalDisabledOpacity` 대신 그 그림.
- **에뮬 검증**(Nari·KR): 받은 신청 6 · 셀 `#02 FACE` · 湊(JP) 팝업 `#26 POST 1/3`·`[원문보기]` 진함 → 오른쪽 탭 `2/3` 잠금 안내
  → `[프로필]` [프로필 보기] / 서준(KR) `[원문보기]` 흐림·눌러도 그대로. [친구 포스트 정보]는 Nari에게 친구가 없어 눈으로는 못 봤다(analyze만).

### 2026-10-04 [대화방] — 받은 신청 손질 여섯 (기획서 261002 6-2) + 받은 신청 데모 10칸

기획서 **261002**의 6장은 260919와 견줘 **세 줄**이 바뀌었다: 탭 숫자 *"99개를 넘으면 99개로 표기"*(기획사항과 같아졌다 —
이미 그렇게 해 두었다) · 셀 확인창 문장 삭제(이미 지웠다) · **`[원문보기]` 규칙 둘**(아래). 5장은 친구 신청 25 → 100자뿐.

**사용자 지시 여섯**
1. 탭 빨간 점 숫자 **20% 키움** — 한 자리 30 → 36 · 두 자리 26 → 31.2(`RedDot`)
2. 셀 사진은 **프로필 얼굴 사진**(`user_profiles.photo_key` — 8-1 첫째 칸)이 맞다 → 그대로
3. 팝업 신청 한마디 **20% 키움** — 38 → 45.6(`PopupPanel`). 100자도 스크롤 없이 사진 칸이 줄어 버틴다
4. 팝업 사진 = 상대의 **오늘 포스트 사진**, 달빛가든 카드 규칙 그대로 — **오른쪽 반 탭 다음 · 왼쪽 반 이전**(밀기도 남겼다),
   무료 + 오늘 내 포스트 없음이면 **2번째 장부터** 흐린 배경 + `[새 사진 등록하기]`(가든의 `photo_lock.dart`를 그대로 씀).
   버튼은 탭을 포스트로 바꾸고, 떠 있는 팝업을 **모두 닫는다**(팝업은 탭 위에 떠 있어 탭만 바꾸면 안 보인다)
5. `[프로필]` → 상대 [프로필 보기] — **이미 그렇게 돼 있었다**
6. `[원문보기]` — 261002: *"번역문을 신청 메시지 원문으로 **전환**하여 표시. **동일 국가** 사용자일 경우는 미노출."*
   - 보이는 조건: **상대 나라 ≠ 내 나라**(전엔 "번역문이 원문과 다를 때"라 개발 중엔 아예 안 보였다). 어느 쪽 나라를 모르면 옛 규칙
   - 누르면 번역문 ↔ 원문을 **바꿔 끼운다.** 260919판의 "원문 위 · 구분선 · 번역문 아래(파란 글)"는 버렸다
   - 번역 공급자가 `none`인 지금은 눌러도 글이 같다 — 공급자가 붙으면 그대로 동작한다
   - 🆕 **같은 나라면 감추지 않고 흐리게(알파 0.35) + 눌러도 반응 없음**(같은 날 사용자 결정 — 기획서의 "미노출"보다 앞선다).
     **회색 비활성 그림이 오면** `TalkArt.viewOriginalDisabledOpacity` 대신 그 그림으로 바꾼다.
     "원문이 보이는 동안 0.55로 흐림"은 지웠다 — 못 누르는 흐림과 헷갈린다

🚨 **공용 조각을 고쳤다 → 친구 화면도 함께 바뀐다**: `RedDot`(친구 탭 숫자) · `PopupPanel`(글 크기 · 원문보기가 바꿔 끼우기로) ·
`PopupPhotoArea`(탭 넘기기 · 잠긴 장) — [친구 요청 상세] · [친구 포스트 정보]도 같다.
친구 화면은 `canViewOriginal`을 안 넘겨 **보이는 조건만 옛 규칙**이다 — 7-2에도 같은 "동일 국가 미노출" 문장이 생겼으니 친구 세션이 넘기면 된다.

**받은 신청 데모** `tools/demo/temp_received_requests.sql` — 임시 유저(`seed_users.py`) 10명이 **Nari(`mock-dev-line`)와
테스(`mock-dev-kakao`) 둘 모두에게** 같은 글로 신청(한국어 6 · 일본어 4 · 안 열어 봄 7 · 100자 1 · 5분~10일 전). id `temp-q*`/`temp-k*`.
14일이 지나면 EXPIRED — 다시 돌리면 새 시각으로 들어간다.

검증: `flutter analyze lib/features/chat lib/features/friend` 깨끗 + **Pixel_10 에뮬(Nari)** — 빨간 점 숫자 ·
얼굴 사진 셀 · 蓮 팝업 `1/3` → 오른쪽 탭 `2/3` 잠금 안내 → `[새 사진 등록하기]`로 팝업 닫히고 포스트 탭 /
민준(같은 한국) `[원문보기]` 없음 · 100자 4줄 스크롤 없음 · 왼쪽 탭 `1/3` 복귀 · `[프로필]` → 프로필 보기 /
ひなた(일본) `[원문보기]` 보임 · 누르면 흐려짐. 열어 본 신청은 탭 숫자 5 → 4로 줄었다. 친구 화면 팝업은 눈으로 안 봤다.
📌 오후 6시가 지나면 임시 유저의 포스트가 지난 영업일 것이 돼 **팝업이 프로필 사진 한 장**만 보인다 —
`python tools/demo/seed_users.py`(옵션 없이)로 오늘 포스트를 다시 채울 것.
(시작할 때 MariaDB·서버가 둘 다 꺼져 있어 띄웠다.)

### 2026-10-04 [가든] — [포스트 댓글] 시안대로 (기획서 261002 4-2) · 카드에서 바로 사진 넘기기

기획서 **261002**를 받았다(293,878,255바이트 · 그림 31장). 4장 본문은 260919와 **한 글자도 다르지 않고**
4-2 화면 그림(`image9.emf`)도 **바이트까지 같다** — 즉 바뀐 건 없고, 그동안 시안과 다르게 그려 둔 걸 맞췄다.
`Scene_Garden`에 댓글 그림이 없어 **기획서 화면**을 따랐다.

**[포스트 댓글] 시트**(`comments_sheet.dart`)
- **흰 시트**(시안 실측 `#F8F8F8`) · 머리글 `댓글 N` · `[★ 번역 | …]` · `✕`
- 줄: **얼굴 사진** · 이름 · **국기** · `N분 전` · `⋯` → [프로필 보기]/[대화 신청]. 내 댓글엔 `⋯`가 없다
- 답글은 들여쓰기 + 왼쪽 세로 선, 스레드 사이에만 가는 선
- **줄을 누르면 답글 대상**(8-2 "댓글 타겟 선택" — 보라 테두리 칸 + 아래 띠). 못 고르는 줄은 **이유를 말한다**
- 입력줄: 흰 알약(글자칸 + 사진) + 보라 `[등록]`. 힌트 `따뜻한 댓글을 남겨보세요 😊`
- **50자 넘으면 안내 문구**(4-2 "댓글은 50자까지 입력할 수 있어요") — 전엔 `maxLength`가 말없이 멈췄다.
  **코드포인트로 센다**(서버도 `length()` → `codePointCount`로 바꿨다 — 이모지가 2로 세지던 것)
- **번역 연결** — 서버엔 `scope=COMMENT`가 있었는데 **클라가 한 번도 부르지 않았다.** 자리를 받으면 다른 나라 사람 댓글을
  줄마다 옮겨 원문 아래 회색으로. 공급자가 `none`이라 지금은 원문이 그대로 와서 줄이 안 생긴다
- 스낵바를 **시트 안에** 띄운다(바깥 Scaffold에 띄우면 시트에 가려 안 보였다)
- 🚨 `commentsProvider`를 **autoDispose**로 — 첫 목록이 캐시에 남아 **다시 열어도 남이 단 댓글이 안 보였다**
- 서버: 댓글 목록에 `authorCountry` · `authorPhotoUrl`(얼굴 = `user_profiles.photo_key`). 스키마 변화 없음
- 공용 `translate_pass_button.dart`에 `light` 옵션(흰 바탕용) — 기본값은 그대로라 대화방은 안 바뀐다
- 대화 신청 한 바퀴를 `chat_request_flow.dart`로 뺐다 — 카드 버튼과 댓글 `⋯`가 같은 길

**카드에서 바로 사진 넘기기**(사용자 지시 · 기획 4-1 "우측 탭 다음, 좌측 탭 이전")
- 팝업(`post_photo_viewer.dart`)을 **지웠다.** 카드의 오른쪽 반을 누르면 다음, 왼쪽 반은 이전. `1/N`이 따라 바뀐다
- 무료 + 오늘 내 포스트 없음이면 **2번째 장부터** 흐린 배경 + 안내 + `[새 사진 등록하기]` → 포스트 탭
- 🚨 **흐린 배경은 그 장이 아니라 메인 사진을 뭉갠 것이다** — 잠긴 장은 서버가 URL을 안 준다(열람 제한은 서버 몫).
  진짜 그 장을 흐리게 보이려면 서버가 아주 작은 축소본을 따로 만들어야 한다(`photo_lock.dart` 주석)

검증: Pixel_10 에뮬 · 서버 재기동(댓글 DTO). 4장 카드 2/4 잠금 → 1/4 복귀 → 버튼이 포스트 탭 /
시트 `댓글 4·6` · 3단계 스레드 · 첨부 사진 · `⋯` → 대화 신청 팝업 · 제3자 줄 탭 → 거절 문장 · 내가 고를 수 있는 줄 → 강조+띠 ·
55자 입력 → 안내. 시험 댓글은 지웠다. `flutter analyze lib` 깨끗.
⚠️ 시트를 흰색으로 바꿨으므로 **달빛 한마디 상세에서 여는 댓글 시트도 흰색**이다(8-2·8-3 시안도 흰 바탕이라 맞다).

### 2026-10-04 [가든] — 카드 손질 넷 + 댓글 수가 안 오르던 것

사용자 지시 다섯 건(클라만, 서버·스키마 변화 없음).

1. **관심사는 그림 있는 것만** 카드에 띄운다 — 표 `GardenArt.interestArt`(지금 `MOVIE` 한 줄).
   그림 없는 관심사는 자리 칩도 없이 **감춘다.** 그림이 오면 `scene_garden/`에 넣고 표에 한 줄.
2. **`1/N` 장수가 오른쪽 끝에 안 붙던 것** — `Flexible(이름)`과 `Spacer()`가 남는 폭을 반씩 나눠 가졌다.
   이름·국기·PICK·접속을 `Expanded` 한 덩어리로 묶었다.
3. **자기소개를 카드에서 뺐다**(길어질 수 있게 바뀌어서). 관심사가 없으면 그 자리는 비어 있다.
4. **지역 표기** — 핀 아이콘 제거 · 흰색 · 12 → 16.
5. 🚨 **남의 포스트에 댓글을 달아도 카드 숫자가 그대로**였다 — 서버는 `post_stats.comments`를 올리는데
   클라가 피드를 다시 읽지 않았다. `FeedController.commentAdded()`로 +1(오늘의 포스트에서 연 창이면 피드를 깨우지 않는다).
   - 덤: 좋아요 뒤 카드를 손으로 다시 만들던 `_withLikes`가 **`region`·`decorated`를 빠뜨려** 좋아요를 누르면
     지역 표기와 무지개 외곽선이 사라졌다 → `FeedItem.copyWith`로 바꿨다.

검증: Pixel_10 에뮬 — 장수 우측·지역 표기 확인, 댓글 0 → 1(재실행 뒤에도 1), 임시로 `MOVIE`+`TRAVEL`을 준 계정에서
`영화` 칩만 뜨는 것 확인 → 시험 데이터(관심사·댓글·집계)는 되돌렸다. `analyze lib/features/garden` 깨끗.

### 2026-10-11 [포스트] — 내 포스트에 내가 새 댓글을 못 단다 · 댓글 수 갱신

사용자 지시: 내 포스트 좋아요가 안 되듯 **내 포스트에 내가 댓글을 달 수 없어야** 한다. 또 내가 댓글을 달아도 숫자가 안 올랐다.

- **막는 범위는 1단계(새 댓글)만.** 답글은 그대로 둔다 — 3단계 대화(`남 댓글 → 내 답글 → 남 답글`)의 가운데가
  글쓴이 몫이라 막으면 3단계가 성립하지 않는다(사용자 확인 전 판단, 보고에 적음).
- 서버: `GardenService.addComment`에서 `userId == targetUserId && parentId 없음` → **403 `COMMENT_OWN_POST`**(공용 `ErrorCode` 한 줄).
- 클라(`comments_sheet.dart` — 가든과 공용): 내 포스트 창에서 대상 없이 [등록] → 이유 스낵바(서버와 같은 문장),
  입력창 힌트는 `댓글을 눌러 답글 달기`(긴 문장은 잘렸다). 달빛 한마디 창은 그대로.
- **숫자가 안 오르던 원인**: 서버는 답글·내 댓글까지 잘 세고 있었다. 포스트 화면이 댓글창을 닫은 뒤 **다시 읽지 않았다**
  ("낡았으면 다시 읽기" 1분만 믿음). 창이 닫히면 `myPostProvider.refresh()`.
- 검증: 새 `tools/verify/verify_post_comment_own.py` **5/5**. 에뮬(Nari): 대상 없이 등록 → 스낵바 · 남 댓글 눌러 답글 → 달림 ·
  닫으면 2 → 3. 시험 댓글은 지웠다. ⚠️ Nari 포스트에 **예전에 단 자기 1단계 댓글 1개(`ㅇㄴㄹㅁㄴ`)는 남아 있다**(사용자 데이터라 안 지움).
  **서버 재기동 1회.**

### 2026-10-11 [포스트] — 사진 잠금: 유료 → 무료 전환 (기획서 261011 3-1 · `icon_lock`)

기획서 261011에서 3-1에 4줄이 늘었다 — 유료가 무료로 바뀌면 **사진은 지우지 않고**,
**메인 1장 + 다음 슬롯 1장**만 남에게 공개, 나머지는 잠금 표시, 유료 재개 시 다시 이용 가능.
(같은 판의 다른 변경은 **9장 달빛 한마디** 개편뿐 — /word 세션 몫, 손대지 않음. 3-1 그림만 바뀌어 잠금 마크 자리가 생겼다)

- **서버**: `post/service/PostPhotoVisibility` 신설 — 잠금을 **저장하지 않고 매번 계산**(유료 여부 + 메인 위치).
  남에게 사진을 내주는 세 곳(가든 `toItem` · `PostInfoService` · `FriendService.todayPost`)을 전부 `publicKeys`로 돌렸고,
  우회로가 남지 않게 **`GardenMapper.selectPhotoKeys`를 지웠다.** `PostPhotoDto.locked` 추가.
  잠긴 사진 TOP 지정 → **409 `POST_PHOTO_LOCKED`**(공용 `ErrorCode`에 한 줄). 마이그레이션 없음.
  메인 판정(`resolveMainPhotoId`)은 컴포넌트로 옮겨 한 벌만 남겼다.
- **클라**: 잠긴 사진에 `icon_lock`(`[TOP]`과 PICK 사이, 시안 326·527 — 높이 84로 TOP과 같다).
  사진 자체는 그대로 보인다(내 사진). 잠긴 사진의 TOP은 죽이지 않고 누르면 `errorPostPhotoLocked`.
  장수 표시는 무료로 돌아와 `3/2`가 되지 않게 `max(장수, maxPhotos)`를 분모로.
- **판단(사용자 확인 전)**: ① 잠긴 사진은 TOP 불가 — "유료 재개 시 다시 이용 가능"을 "지금은 못 쓴다"로 읽음.
  ② 메인이 마지막 슬롯이면 **직전 슬롯**을 연다(메인 삭제 승계와 같은 방향). ③ 잠긴 사진도 삭제는 된다.
- **검증**: 새 `tools/verify/verify_post_lock.py` **17/17**(유료 9장 → 만료 → 잠금 7장 · post-info·친구 포스트 `[4,3]` ·
  TOP 409/200 · 끝 슬롯 `[0,1]` · 무료에서 메인 삭제 · 재개 시 해제). 회귀 `verify_friend` 26/26 · `verify_feed_block_page2` 4/4 ·
  `verify_profile` 17/17. 에뮬(Nari, 9장·패스 만료로 잠깐 바꿨다가 원복): 잠금 마크 · 메인 5/9 · 다음 6/9 열림 · 토스트 확인.
  **서버 재기동 1회.**

### 2026-10-04 [포스트] — 공유 버튼은 사진 없어도 눌린다 · BM 상태 글자 20% 축소

사용자 지시 두 건(`home_screen.dart`만, 서버·스키마 변화 없음).

1. **[포스트 공유하기]는 사진이 없어도 흐리지도 죽지도 않는다.** 누르면 스낵바로
   `포스트 사진을 등록해 주세요.` — 서버가 같은 경우에 던지는 **`POST_PHOTO_REQUIRED`** 문장을 그대로 쓴다
   (memory "막힌 UI는 이유를 말한다"). 그래서 ARB `errorPostPhotoRequired`의 "새로운"을 뺐다
   (ja `新しい` 도) — 서버 거절 때도 같은 문장이 나간다. 토스트 전용 구조는 없고 앱 전체가 `SnackBar`다.
2. **포스트 앨범·부스트 상태값(`구매`/`4일`/`가능`/`45분`) 26 → 21.** 그림 글자는 각진 굵은 고딕
   (Noto Sans KR Black·Pretendard 계열로 보임)인데 **앱에 묶인 폰트가 하나도 없어** 크기만 줄였다.
   에뮬 실측: `구매` 글자 높이 64 → 53px(−17~18%, `FittedBox`가 26에서도 거의 안 줄이고 있었다).
   폰트를 넣으려면 `pubspec.yaml`(공용) + `assets/fonts/` + 한·일 글리프 둘 다 필요.
   → **이어서 그림 글자에 맞췄다**: 크기 `40 × 배율`(시안 px, 화면 폭을 탄다) · **흰색** ·
   **막대(`|`) 끝 ~ 테두리 안쪽의 가운데**(그림 실측 앨범 348~597 · 부스트 244~404, 왼쪽 정렬은 쏠려 보였다) · 아래 6px 올림.
   에뮬 실측으로 그림 한글과 **세로 424~461px가 같다**. 활성 색(달빛·금색) 구분은 없앴다 — 상태는 문구가 말한다.

검증: Pixel_10 에뮬, 사진 0장 계정 — 공유 탭 → 문구 확인 · 26/21 두 빌드 화면 비교. `analyze lib/features/post` 깨끗.

### 2026-10-04 [프로필] — 프로필 [작성하기]·[미리 보기] 개편 (기획서 261002 8-1 · `Scene_Profile` · **V28**)

**받은 것**: 기획서 **`달빛톡 기획서_261002.docx`**(293,878,255바이트 · 그림 31장, 260919 대비 **본문 110줄** · 그림 5장 교체)
+ `Scene_Profile`(Create 19장 · Preview 6장 · 시안 5장) + 대화 중 지시 7개.
260919와 통째로 diff했다 — **프로필 장이 `7.` → `8. 프로필`로 번호가 바로잡혔고**(달빛 한마디는 9장),
6장·7장(대화방·친구)의 문장도 바뀌었다 → 그쪽은 **대화방·친구 세션 몫**이라 손대지 않았다.

**기획서 8-1에서 바뀐 것**:

| | 260919 | 261002 |
|---|---|---|
| 화면 | 사진·관심사·소개·지역 카드 + Prime 배너 | **[작성하기]** 4단계 + 진행도(단계별 25%) · **[미리 보기]** |
| 사진 | 1장 | **얼굴 사진 + 자유 사진 2장** — 얼굴은 목록용, 자유는 메인 사진 |
| 소개 | 소개 한마디 50자(팝업) | **자기소개 300자**(띄어쓰기 포함) · 남은 자수 · 칸이 늘어난다 |
| 지역 | 최대 2 | **최대 1** |
| Prime | [자세히 보기] → 구매 | **장에서 빠졌다** → 배너·루나·부스트 진입 제거(상단 `Prime`·`루나`와 포스트 화면이 계속 연다) |

**대화 중 지시(2026-10-04)** — 기획서보다 우선:
1. 어떤 경로로 들어와도 **기본은 [작성하기]** — [미리 보기]는 위에 덮는 창이라 닫으면 늘 작성하기로 돌아온다
2. 네 단계 하나마다 25% · 언제든 다시 고칠 수 있다
3. 사진은 **아이콘용(얼굴)** 과 **미리 보기의 큰 사진(자유)** 두 장
4. 🚨 **[미리 보기] 창 = 남이 내 프로필을 눌렀을 때 뜨는 창** → 공용 `ProfileViewScreen`도 같은 위젯을 쓴다
5. 이번 프로필은 **두 화면 다 스크롤한다** — 고정 화면 무스크롤 원칙(#85)의 **예외**
6. 글자가 든 그림(`mark_*`)은 그림 그대로, **회색 설명은 글자 · RGB(178,178,183)** · 폰트는 기본
7. 비주얼은 시안, 기능은 기획서 + 위 지시

**만든 것**:

| | |
|---|---|
| 서버 | **V28** `user_profiles.main_photo_key` · `intro` 50 → **300** · `user_regions` 넘치는 행 정리 / `PUT /me/profile-main-photo` / `MeResponse`·`PublicProfileResponse`·**`PostInfoDto`(공용)** 에 메인 사진 URL / 자기소개 길이를 **코드포인트**로(신청 한마디와 같은 원칙) / 🔒 사진 등록 key가 `profile/<내 id>/`가 아니면 400 |
| 클라 | `profile_screen.dart` 전면 재작성(시안 좌표 그대로) · `profile_preview_screen.dart` · 위젯 `profile_preview_view.dart`(공용 창) · `profile_tag_chip.dart`(칩 = 그림, 없는 것은 같은 규격 자리 칩) · `profile_notice_dialog.dart`(한도 **팝업** — 스낵바였다) |
| 공용 | `postinfo/.../profile_view_screen.dart` → 미리 보기 위젯 + 하단 [대화 신청]/[친구 신청]만 남김 · `post_info.dart` 필드 하나 · `design_canvas.dart` 일본어판 1줄 · `pubspec.yaml` 3줄 · ARB(+6키, **-23키** 옛 프로필·Prime 배너 문구) |
| 지움 | `intro_edit_dialog.dart`(소개는 이제 칸에 바로 쓴다) |
| 에셋 | `assets/images/scene_profile/{create,preview}/` 25장. 일본어판은 **`back_profile` 한 장만** 왔다(틀이 1426×1103로 다르다 — 폭 맞춰 위에서부터 그린다) |
| 도구 | `compare_ui_delivery.py` — 접미사 `_jp`·`_kr`도 언어 변형으로 읽는다(프로필부터 이 이름으로 왔다) · **`tools/verify/verify_profile.py` 17/17** |

**판단해서 정한 것**(기획 확인이 필요하면 10 §0-3):
- 기획서 팝업 문구 두 개가 옛 숫자다 — *"소개 한마디 … 최대 50자"*, *"지역 선택은 2군데만"*. 한도는 본문(300·1)을 따르고 **문구의 숫자도 한도로 조립**했다
- 사진 단계는 **두 칸 다 차야** 25% — 안내가 "한 장씩을 담아 주세요"다
- ~~자유 사진이 없으면 미리 보기 큰 칸에 얼굴 사진~~ → **빈 칸**(사용자 지시, 아래 후속)
- 시안에 없는 **로그아웃**은 머리 오른쪽 위 `⋯`에 임시로 남겼다(지우면 로그아웃할 길이 없다)
- `back_upper`는 아이보리(250,248,245)인데 시안은 흰색 — **모양만 쓰고 흰색으로 칠했다**(이음매가 보였다)

**검증**: `analyze` 깨끗 · `flutter test` 23/23 · `verify_profile` **17/17** · 회귀 `verify_friend` 26/26 · `verify_talk_room` 23/23 · `verify_moderation` 22/22
· 에뮬(Pixel_10)에서 작성하기 → 소개 저장 → 진행도 25→50→75% → [미리 보기] → 관심사 4번째·지역 2번째 **안내 팝업** → `region_seoul` 칩 · "한국, 서울" 확인.
⚠️ **자유 사진 업로드는 API로만 확인**했다(에뮬 갤러리 자동화가 어렵다) — 실기기에서 한 번 눌러 볼 것.
함정 **#88**(뒤로 키는 포커스를 안 푼다) · **#89**(흰 화면 뒤 상태바).

**후속(같은 날, 사용자 지적 셋)**:
1. [작성하기]는 **머리 고정** — 밤 사진·작성하기/미리 보기·진행도는 움직이지 않고, 진행도와 `프로필 사진` 제목 사이(884)부터 아래만 스크롤한다
2. 자유 사진이 없으면 [미리 보기]의 큰 칸은 **빈 칸**이다 — 얼굴 사진으로 채우지 않는다(남이 보는 창도 같다)
3. 자기소개에 줄을 여럿 넣으면 글이 회색 칸 밖으로 넘쳤다 → 회색이 칸과 같이 늘어나고 남은 자수도 따라 내려간다(함정 **#90**)

**후속(2026-10-05)**: 남이 보는 [프로필 보기]에 **`[원문보기]`** — 대화방·친구와 같은 그림(`button_view_trans.png`)·같은 규칙
(나라가 다르면 눌림, 같으면 흐리게 `TalkArt.viewOriginalDisabledOpacity` · 반응 없음). 자리는 메인 사진 아래, 자기소개 바로 위 오른쪽.
🚧 번역 기능이 없어 **눌러도 하는 일이 없다**(사용자 결정 — 자리만). 회색(비활성) 그림이 오면 흐림 대신 그 그림으로.
내 [미리 보기]에는 없다(`viewOriginalEnabled: null`). 에뮬에서 湊(JP) = 선명 · 예준(KR) = 흐림 확인.
같은 날: 큰 사진의 **외곽선(`frame_profile.png`)을 뺐다**(사용자 결정) — 둥근 모서리 사진만. 미리 보기·남의 프로필 보기 모두.

**[프로필 보기] 하단 버튼 규칙 변경(2026-10-05 사용자 결정)** — 위에서부터 먼저 맞는 것이 이긴다:

| 상대와 나 | 하단 |
|---|---|
| 나 자신(내 [미리 보기] · 가든 댓글 작성자가 나일 때 등) | 없음 |
| 이미 친구 | 없음 (전엔 흐린 `친구` 버튼이었다) |
| 상대가 나에게 **대화 신청**을 보냄(대화방 [받은 신청]에 있음) | 없음 — 답은 받은 신청에서 |
| 대화 중 · 친구 아님 | [친구 신청] (내가 이미 보냈으면 흐린 `신청 대기`) |
| 아무 관계도 아님 | [대화 신청] |

- 규칙은 화면에서 떼어 **`profileViewActionOf()`** 한 함수에 두고 `test/profile_view_action_test.dart`(6건)가 지킨다. 버튼이 없으면 하단 자리도 없다.
- 표에 없는 경우(대화 중에 **상대가 먼저** 친구 신청 / 내가 보낸 대화 신청이 대기 중)는 버튼을 그대로 두고, 누르면 서버가 이유를 말한다(`FRIEND_REQUEST_PENDING` 등).
- 에뮬: 친구 湊 → 없음 · 받은 신청의 도윤 → 없음. `flutter test` 29/29.

### 2026-10-11 [그 외] — 댓글 하나에 답글 하나 구현 (**V30**)

같은 날 확정한 규칙 *"2차는 1차 하나당 1번(3차도 2차 하나당 1번)"* 을 코드에 넣었다. 포스트·한마디가 함께 바뀐다.

| 어디 | 한 것 |
|---|---|
| **V30** | `comments.parent_id`를 **유니크**로(`uk_comments_parent`). 1차는 NULL이라 몇 개든. 그 전에 **이미 갈라진 줄 정리** — 부모마다 가장 먼저 달린 답글만 남기고 나머지와 그 밑 3차를 지운다(개발 DB 1건: 한마디 더미에 Nari가 폰에서 단 두 번째 2차 "cv") |
| 서버 `CommentService` | 부모에 답글이 있으면 409 `COMMENT_ALREADY_REPLIED`. 판정 순서 = 깊이 → 대화의 두 사람인가 → 이미 답글이 있는가(제3자에게는 "이 대화의 사람이 아니다"가 맞는 말). 동시 요청이 유니크에 걸리면 `DuplicateKeyException` → **같은 409**(500 아님) |
| 앱 | 가든 `comments_sheet.dart` **와** 한마디 `daily_detail_screen.dart` — 답글 판정이 **두 파일에 한 벌씩** 있었다(한마디 세션이 [답글 상세]를 새로 그리며 복사). 둘 다 `_replyBlockedReason`(못 다는 **이유**를 돌려줌)으로 바꿔 줄을 누르면 왜 안 되는지 말한다 |
| ARB | `errorCommentAlreadyReplied` ko·ja — *"이 댓글에는 이미 답글이 있어요. 댓글 하나에 답글은 하나씩만 달 수 있어요."* |
| 검증 | 새 `tools/verify/verify_comment_once.py` **17/17** — 동시에 두 번 보낸 답글도 하나만(200 + 409). `verify_word` 23/23 · `verify_moderation` 22/22 회귀 없음 |

- 📌 문구에서 한 번 걸렸다 — 처음엔 *"더 이야기하려면 새 댓글을 남겨 주세요"* 로 썼는데, **이 안내를 받는 사람은 대부분 게시자**이고 게시자는 자기 글에 1차를 못 단다. 누구에게나 맞는 문장으로 바꿨다.
- ⚠️ 서버를 재기동해 V30을 적용했다(다른 세션의 검증이 잠깐 끊겼을 수 있다). **다른 기기는 풀받고 서버를 한 번 띄울 것.**

### 2026-10-11 [그 외] — 댓글 규칙 확정 기록(포스트·달빛 한마디 공통)

사용자가 댓글 규칙을 한 번에 정리해 줬다 — **3단계까지 · 1차 = 게시자 빼고 누구나 몇 번이든(게시자는 자기 글에 1차 금지) ·
2차 = 게시자만 · 3차 = 그 1차 댓글 쓴 사람만.** 한 댓글 아래 대화는 둘이서 세 마디로 끝난다(대댓글 최대 2개).

- **코드는 이미 이 규칙대로다** — 확인만 했다. 2·3차 자격은 공용 `CommentService.requireCounterpart`("답글은 부모를 쓴 사람의 상대만"),
  게시자 1차 금지는 같은 날 포스트(`COMMENT_OWN_POST`)·한마디(`DAILY_ANSWER_SELF_COMMENT`) 세션이 **각자의 호출부에** 넣었다.
  앱 `comments_sheet.dart` `_canReply`도 같다.
- 정본을 `docs/01` §댓글 머리 **표 하나**로 세우고, 공통 규칙(`.claude/content-sessions.md` §5)·`/post`·`/garden`·`/word` 스킬에 한 줄씩 연결했다.
- 🚨 **`docs/01`에 낡은 문장이 있었다** — *"달빛 한마디(`DAILY_ANSWER`)에는 이 제한이 없다"*. 포스트 세션이 게시자 1차 금지를 넣으며 적었는데,
  몇 시간 뒤 한마디 세션이 같은 제한을 넣고 §1.9에만 적어 **두 절이 서로 반대**가 됐다. 세션을 나누면 이런 일이 생긴다 —
  공통 규칙은 **한 곳에 정본**을 두고 나머지는 가리키게 할 것.
- ⚠️ 게시자 1차 금지가 **서버 두 곳에 따로** 있다. 규칙이 같다고 확정됐으니 공용 `CommentService`로 모으는 것이 자연스럽다 — 지금은 기록만.
- ➕ **추가(같은 날)**: **2차는 1차 댓글 하나당 1번만**. 앞서 *"한 댓글에 대댓글은 총 2개가 끝"* 이라 했으므로 3차도 2차 하나당 1번 —
  한 1차 댓글 아래는 **언제나 한 줄**(1차 → 2차 → 3차).
  🚨 **이건 코드에 없다** — `CommentService.resolveDepth`도 앱 `_canReply`도 부모에 이미 답글이 있는지 보지 않는다.
  지금은 게시자가 같은 1차 댓글에 2차를 여러 번 달 수 있다. 구현은 공용 `CommentService`에 한 줄(부모의 자식이 있으면 거절)
  + 앱 `_canReply`에 같은 조건 + 새 `ErrorCode` 문구(ko·ja)가 필요하다 → 09 §0.

### 2026-10-11 [그 외] — 달빛 한마디를 따로 떼어 `/word` 세션으로

사용자 요청으로 달빛 한마디를 가든 세션에서 분리했다 → 콘텐츠 세션 **일곱**(`/post` `/garden` `/talk` `/friend` `/profile` `/word` + 그 외).

| 파일 | 한 것 |
|---|---|
| `.claude/skills/word/SKILL.md` | 새 명령. 기획서 261002 **9장** · `lib/features/daily/` · 서버 `dailyquestion/`(V14) · 가든과 공용인 것 · 9장 요지 · 알아둘 것 |
| `.claude/skills/garden/SKILL.md` | 8장·`daily/`·`dailyquestion/`을 빼고 "`/word` 몫"이라 적음. **댓글 창은 공용**이라는 표시를 양쪽에 |
| `.claude/content-sessions.md` | 세션 표를 **261002판 장 번호**로 갈아끼움(프로필 8장 · 달빛 한마디 9장) + 공용 파일 표에 댓글 창 · ARB 접두어 `daily*` |
| `docs/09` §0 | `/word` 줄 추가 |

- 📌 **기획서 장 번호가 판마다 다르다** — 260919까지는 프로필·달빛 한마디가 7·8장(`7.`이 두 번), 261002에서 8·9장.
  그런데 261002에도 9-2·9-3이 **`8-2`·`8-3`으로 남아 있고**, 유료 상점도 `9.`로 겹친다. 장 번호만으로 찾지 말고 **제목으로** 찾을 것.
- 🏮 달빛 한마디는 **전용 리소스 폴더가 아직 없다**(`Plan_Chat\UI`에 `Scene_*` 다섯뿐) — 화면은 코드로 그린 상태. 입구 버튼 `button_Moonlight`은 가든 것.
- 🚨 스킬을 쓰다 발견: **한마디 100자를 서버는 `body.length()`(UTF-16), 앱은 Flutter `maxLength`로 센다** — 신청 한마디를
  코드포인트로 통일한 규칙(함정 #82)과 어긋난다. 고치지 않고 `/word`의 첫 할 일로 넘겼다(09 §0).

### 2026-10-05 [그 외] — 앱 세로 고정

폰을 가로로 들면 앱이 가로로 돌아갔다 — 화면 전부가 **1080×2640 세로 캔버스 좌표**로 그려져 가로에선 깨진다.
사용자 결정: **폰이 가로여도 앱은 무조건 세로.**

| 어디 | 무엇 | 왜 거기도 |
|---|---|---|
| `lib/main.dart` | `SystemChrome.setPreferredOrientations([portraitUp])`를 `runApp` 전에 `await` | iOS·그 밖의 플랫폼 |
| `android/app/src/main/AndroidManifest.xml` | `android:screenOrientation="portrait"` | **엔진이 뜨기 전**(스플래시)부터 막는다 — Dart 쪽만 두면 켜지는 순간 잠깐 돈다 |
| `ios/Runner/Info.plist` | iPhone 방향 목록을 세로 하나로 | iOS는 여기 목록이 우선한다 |

- 뒤집힌 세로(`portraitDown`)도 막았다 — 거꾸로 들면 그대로 거꾸로 보인다(일반 폰 앱과 같다).
- ⚠️ iPad 목록(`~ipad`)은 손대지 않았다 — 지금은 폰 전용이다. 태블릿을 지원하게 되면 다시 볼 것.
- ⚠️ **안드로이드 16 이상의 큰 화면**(가로·세로 짧은 변이 600dp 이상 — 폴드를 펼친 화면·태블릿)은 OS가 방향 고정을 무시할 수 있다.
  플립(펼쳐도 폰 크기)에서는 해당 없다.
- 확인: `flutter analyze` 깨끗 · `flutter test` 29/29 · 빌드한 APK의 합쳐진 매니페스트에 `screenOrientation="portrait"` 들어감.
  실기기 회전은 사용자가 폰에서 확인.

### 2026-10-04 [그 외] — 임시 유저 40명 · 개발 DB를 41명으로 정리 · 폰 두 대

**사람으로 찬 화면을 보려고** 임시 유저 40명을 넣었다(`tools/demo/seed_users.py`, 한남·한여·일남·일여 각 10).
전원 얼굴·자유 사진 + 오늘 포스트 1~4장. 사진은 스크립트가 그린다(실루엣 + 밤 풍경, 구석에 `#07 FACE` 번호).

| 결정·사건 | 내용 |
|---|---|
| **개발 DB = Nari + 테스 + temp 40** | 사용자 요청으로 그 밖의 계정(검증용 35 · 옛 샘플 3 · 빈 KAKAO · vprof 2)과 옛 `demo-` 데이터를 지웠다. ⚠️ `verify_*.py`를 돌리면 검증 계정이 다시 생긴다 |
| **관계는 각 콘텐츠 작업에서 만든다** | 처음엔 스크립트가 Nari에게 대화·친구를 붙였는데 사용자가 빼 달라고 했다 → 기본은 안 붙임(`--ties`로만) |
| **다시 돌려도 유저를 안 지운다** | 포스트가 18:05 배치에 지워져 매일 다시 돌려야 한다. 그때마다 유저를 지우면 **다른 작업이 만든 관계가 함께 날아간다** → 기본 실행은 오늘 포스트만 채움, 처음부터는 `--reset` |
| **받은 신청 데모 둘** | 대화방 세션이 `temp_received_requests.sql`(대화 10칸), 친구 신청 10칸은 DB에 직접 넣고 파일이 없었다 → `temp_friend_requests.sql`로 옮겨 적음(대기 중인 것만 갈아끼워 폰에서 수락한 친구는 안 지운다 · 롤백 트랜잭션으로 시험) |
| **폰 두 대** | S24(`R3CX10J5CEL`, Nari=LINE) + **갤럭시 Z 플립4(`R3CT80K743R`, 테스=KAKAO)**. 플립4엔 7월 12일 다른 PC 빌드가 있어 **서명이 달라 덮어쓰기 실패**(`INSTALL_FAILED_UPDATE_INCOMPATIBLE`) → 지우고 설치 |
| ⚠️ **MariaDB가 혼자 꺼져 있었다** | 빌드 전에 보니 3306이 닫혀 있었다(서버 `/auth/social`은 DB 없이도 400을 줘서 **서버만 보면 모른다**). 다시 띄우니 데이터는 그대로. 원인 미확인 — 띄운 셸이 닫히며 같이 죽었을 수 있다 |
| ⚠️ **DB를 직접 고치면 앱은 모른다** | 관계를 지웠는데 에뮬에 대화방이 그대로 — 앱이 받아 둔 목록이었다. 앱을 다시 띄우면 맞게 나온다 |
| ⚠️ 플립4 USB가 자주 끊긴다 | 다시 붙을 때마다 `adb reverse`가 풀려 앱이 서버를 못 찾는다 → 다시 걸 것 |

### 2026-10-04 [그 외] — 콘텐츠별 세션 여섯으로 나눔 (`/post` `/garden` `/talk` `/friend` `/profile`)

사용자가 작업을 **콘텐츠별 세션**으로 나눠 동시에 돌리기로 했다. 명령 다섯은 **프로젝트 스킬**로 만들어
저장소에 넣었다 — 다른 기기도 풀받으면 같은 명령이 생긴다.

| 파일 | 무엇 |
|---|---|
| `.claude/skills/{post,garden,talk,friend,profile}/SKILL.md` | 콘텐츠별 범위 — 기획서 장 · 주로 볼 `Plan_Chat\UI\Scene_*` · 에셋·클라·서버·문서·검증 경로 · **되돌리지 말 결정** · 기다리는 것 |
| `.claude/content-sessions.md` | 다섯이 먼저 읽는 **공통 규칙 정본** — 시작 절차 · 신뢰 순서 · 🚨 동시 작업 규칙 · 공용 파일 표 |
| `docs/09` §0 | 콘텐츠별 다음 할 일 표 — **세션마다 자기 줄만** 고친다 |

- 명령 없이 열린 세션은 **"그 외"**(로그인·온보딩 · 상점 · 공용 위젯 · 하단 주메뉴 · 문서 정리 · 환경).
- 스킬은 `disable-model-invocation: true` — **사용자가 쳤을 때만** 켜진다. 대화 중에 "대화방"이란 말이 나왔다고
  가든 세션이 대화방 세션으로 바뀌면 안 되기 때문이다.
- UI 폴더는 **출발점이지 울타리가 아니다** — 하단 주메뉴·`Prime`·`루나` 그림은 `Scene_Garden`, 친구 `[받은 신청]` 탭은 `Scene_Talk`에 있다.
- `Scene_Profile`은 **비어 있다**(2026-10-04) — 프로필 세션은 리소스가 오면 시작한다.

🚨 **여섯 세션이 한 작업 폴더를 쓴다 — 지금까지 없던 위험 셋**:
1. `git add -A`가 **다른 세션이 쓰다 만 변경**을 내 커밋에 쓸어 담는다 → 커밋은 경로를 집어서만
2. 두 세션이 같은 **Flyway 번호**를 만들면 서버가 안 뜨고 **전부 멈춘다** → 만들기 직전 확인 + 즉시 커밋
3. 서버(8080)·폰이 하나 — 한 세션의 재기동이 다른 세션의 검증을 끊는다

### 2026-09-20 — 이 PC를 친구 개편(V27) 상태로 동기화 · 검증 49건 통과

다른 기기가 올린 커밋 5개(`22d4bf3`~`9bc5373`)를 받아 **이 PC(D:\project_chat)에서 실제로 도는지**까지 확인했다.
받기만 하고 서버를 안 띄우면 **스키마는 V26에 멈춘 채 화면만 새 것**이 되어, 친구 고정·받은 신청 `N`이
이유 없이 안 되는 것처럼 보인다(09 §6 표의 첫 줄이 그 말이다).

| 한 것 | 결과 |
|---|---|
| MariaDB 기동 → 서버 `bootRun --spring.profiles.active=local` | **V27 적용**(`Successfully applied 1 migration … now at version v27`) |
| `flutter pub get` → `flutter gen-l10n` | ARB 생성물 갱신(ja 4장 추가분은 그림이 아니라 목록만 늘었다 — 08 §0-1) |
| `flutter analyze` / `flutter test` | **No issues found** / **23/23 통과** |
| `python tools/verify/verify_friend.py` | **26/26 통과** — 고정 순서·보는 사람마다 따로·403/409·끊었다 다시 친구·받은 신청 `viewed` |
| `python tools/verify/verify_talk_room.py` | **23/23 통과** — V26 규칙이 공용 조각(`talk_cell.dart`·`request_popup.dart`)으로 옮겨진 뒤에도 그대로다 |

📌 **대화방 작업이 친구 작업에 흡수된 모양을 확인했다.** 내가 쓴 두 화면은 다른 기기에서
`talk_cell.dart`(`TalkCell`·`CellGrid`·`CellLoading`·`CellEmpty`·`ArtTabs`)와
`request_popup.dart`(`PopupPhotoArea`·`PopupPanel`·`PanelItem`·`PopupDecideRow`·`PopupDecide`)로 쪼개져
**친구 화면 셋이 같은 벌을 쓴다.** 결정 둘(**확인창 없이 바로 입장** · **받은 신청 팝업 무스크롤**)은
합쳐진 코드에도 그대로 살아 있다 — 🚨 이 조각을 고치면 **세 팝업이 함께 바뀐다**.

⚠️ **`scene_friend`에 `ja/` 폴더는 아직 없다.** 09가 말한 *"일본어판 4장 추가"* 는 **받았다는 뜻이 아니라
필요 목록이 21장으로 늘었다**는 뜻이다(08 §0-1). `pubspec.yaml`에도 `scene_friend/ja/` 줄은 없으니,
그림이 오면 **폴더 선언 한 줄을 먼저 넣고 완전 재빌드**할 것(함정 #30).

⚠️ **`compare_ui_delivery.py`의 기본 경로는 다른 기기 것(`D:/MyProject/Plan_Chat/UI`)이다.**
이 PC는 `D:/Plan_Chat/UI`를 인자로 넘길 것(안 넘기면 *"전달본 폴더가 없다"* 로 멈춘다 — 조용히 틀리지는 않는다).
넘겨서 돌린 결과는 **같음 104 · 이름 같고 다름 0 · 새 그림 3 · 저장소에만 0** —
전달본과 에셋이 바이트까지 일치한다. 🆕 3장은 **일부러 안 들인 것**이라 정상이다:
`Scene_Friend`의 `button_receive_*`(대화방 것과 md5 동일 → 한 벌만 쓴다) · `icon_next`(쓰지 않기로 한 화살표).
📌 **이 셋은 앞으로도 계속 🆕로 보인다** — 다음 전달본에서 목록이 이 셋뿐이면 "바뀐 것 없음"이라는 뜻이다.

### 2026-09-19(9) — 친구 화면 개편: 목록 · 받은 신청 · 두 팝업 · 목록 상단 고정 (**V27**)

**근거**: 같은 이름으로 다시 올라온 `기획서_260919`의 **7-1·7-2**(09 머리 표) + `Plan_Chat\UI\Scene_Friend`.

| 자리 | 한 것 |
|---|---|
| [친구 목록] | 원형 3열(`frame_friends` 315 · 줄 간격 570). 칸 = 사진(원) · 핀 **또는** `N`(같은 자리 — 고정이 먼저) · 국기 · 이름/나이 · 도시 · `● ON` 그림 **또는** "N시간 전 접속"(글자 — 값이 변한다) |
| 순서 | **서버가 정렬**(`FriendService.FRIEND_ORDER`): 고정(`pinnedAt` 최신) > 신규(`acceptedAt` 최신) > 온라인 > 최근 접속(`lastSeenAt` 최신, 기록 없음은 끝) |
| 신규 등록 | 수락 후 **7일**(`app.friend.new-days`) — 칼럼 없이 `accepted_at`으로 판정 |
| 탭 숫자 | 왼쪽 = 신규 수, 오른쪽 = 안 열어 본 신청 수(99 상한은 `ArtTabs` 공용) |
| 목록 상단 고정 | **V27** `requester_pinned_at`·`addressee_pinned_at` — 🚨 한 행을 두 사람이 같이 쓰므로 **칼럼 둘**. 시각을 담는다("최신순"). `POST /friends/:id:pin`·`:unpin` |
| [받은 신청] | *"화면 구성과 기능은 [대화 목록]창과 동일"* → **대화방 셀을 그대로**(`TalkCell`). `N` = 안 열어 봄(**V27** `viewed_at`, `PostInfoService`가 받는 사람이 열 때 찍는다) |
| [친구 포스트 정보] | 대화방 받은 신청 팝업 골격 + 큰 핀(고정일 때만, 뒤로가기 자리) · 연필 · 소개(번역 기본, 무료 scope `PROFILE`) · `[친구 관리]` · 관심사 줄 · `[나가기]`/`[💬 대화하기]`(방이 없으면 `ensureFriendRoom`) |
| [친구 관리] | 시안의 흰 메뉴 — 고정/해제(문구가 바뀐다) · 프로필 보기 · 신고 · 차단 · 친구 해제(**안내 팝업 후**, `friendsDeleteConfirm` 재사용) |
| [친구 요청 상세] | 대화방 받은 신청 팝업과 **같은 화면**, 오른쪽 버튼만 `button_acceptfriend`. 번역 무료(scope `REQUEST`). 수락하면 [친구 목록] 탭으로 넘긴다(새 친구가 `N`과 함께 맨 위) |

**구조**: 세 팝업이 같은 골격이라(시안을 겹치면 테두리·패널·버튼 자리가 픽셀까지 같다) 대화방에서
`widgets/talk_cell.dart`(셀·탭·빈/로딩) · `widgets/request_popup.dart`(사진 칸·패널·버튼 줄)를 꺼냈다.
대화방 두 화면도 이걸 쓴다 — **한곳이어야 셋이 같이 움직인다.**

**리소스**: 17장 중 **15장** 들임. `button_receive_*` 2장은 대화방 것과 **md5가 같아** 들이지 않고
대화방 경로를 가리킨다(일본어판을 한 번만 받으면 두 화면이 함께 바뀐다). 원형 테두리는 알파 실측(가장자리 4px 안 · 선 2px).
좌표 그림에 이름·도시·접속 줄 좌표가 없어 예시 그림에서 쟀다.

**곁가지로 고친 것 — 팝업 사진이 눌려 보였다.** 공용 `nightScrim`(가운데부터 70%, 아래 18%는 완전 검정)을
사진 칸 그늘로 쓰고 있어서 시안(이름 뒤만 살짝 어둡다)보다 한참 어두웠다. 사진 칸 전용 그늘로 바꿨다
(위 55%는 그대로, 아래 끝 60%). **대화방 받은 신청 팝업도 같은 위젯이라 함께 밝아졌다.**

**확인**
- 서버: `python tools/verify/verify_friend.py` **26/26** — 순서 · 7일 경계 · 고정은 보는 사람마다 따로 ·
  pin/unpin(남의 관계 403, 대기 중 409) · **끊었다 다시 친구 → 옛 고정 없음** · 받은 신청 `N`(보낸 사람이 열면 안 켜짐)
- 에뮬레이터(시안과 나란히): 목록 · 고정 해제 → 큰 핀 사라짐 + 재정렬 · 받은 신청 셀 · 열고 오면 `N`·탭 숫자 꺼짐 ·
  [친구 요청 상세] → 수락 → 목록 탭으로, 새 친구 맨 위 `N` · [친구 관리] 메뉴 위치 · 친구 해제 안내 → 목록에서 빠짐 ·
  `[💬]` → 방 없던 친구의 대화방 생성 · 소개 번역 + `[원문보기]`(`APP_TRANSLATE_PROVIDER=mock`)
- 데모: `tools/demo/demo_friend.sql`(고정 1 · 신규 1 · 접속 시각 셋 · 사진 없음 1 · 받은 신청 2).
  사진은 `tools/demo/make_seed_photos.py`로 만든다 — 🚨 **`uploads/seed`는 저장소에 없다**(이 기기엔 없어서 새로 만들었다)

**남긴 것**(09 §2 곁들여 물어볼 것)
- [친구 관리] 메뉴 아이콘 다섯은 **전달본에 그림이 없다** → `Icons.*` 자리 채움
- 관심사 칩은 `영화`만 그림, 나머지는 자리 칩(08 §0-2)
- 핀과 `N`이 **같은 자리**다 — 고정한 신규 친구는 핀만 보인다(정렬도 고정이 먼저라 맞췄다)
- 도시 표기: 시안 `seoul`(소문자 영문) vs 지금 각 언어 도시명 — 기존 안건 그대로
- 일본어판 그림 4장 추가(08 §0-1: `title_friends` · `button_friends_*` · `button_management`)

**함정**: #86 · #87

**파일**: 서버 `FriendController`·`FriendService`·`FriendMapper(.xml)`·`Friendship`·`FriendSummary`·`FriendDto`·
`FriendRequestDto`·`PostInfoService`·`application.yml`·`V27` / 앱 `friends_screen`·`friend_post_screen`(신규)·
`friend_request_screen`(신규)·`friend_art`(신규)·`talk_cell`(신규)·`request_popup`(신규)·`chat_rooms_screen`·
`received_request_screen`·`friend_models`·`friend_api`·`friend_provider`·`garden_api`·ARB 2벌 /
도구 `verify_friend.py`·`demo_friend.sql`·`make_seed_photos.py` / 문서 01·02·04·07·08·09

### 2026-09-19(8) — 포스트·달빛가든 리소스를 "같은 이름끼리" 재대조 — **변경 0장**

기획이 *"같은 이름으로 조금 바꾼 리소스가 있다"* 고 해서 다시 맞대 봤다. 지금까지는 "그 해시가 에셋 어딘가에
있나"로 대조했는데, 그 방식은 **같은 이름으로 내용만 바뀐 그림**을 못 잡을 수 있다 → 이름 대 이름으로 맞대는
`tools/spec/compare_ui_delivery.py`를 만들었다(09-14 들여오기 이름 규칙 그대로). 결과 **바뀐 것 0장**.
도구가 진짜 잡는지는 에셋 한 장에 초록 점 하나를 찍어 **잡히는 것을 본 뒤 되돌렸다.**

### 2026-09-19(7) — 대화방 손질 둘: 확인창 제거 · 받은 신청 팝업 스크롤 제거

실기기에서 만져 보고 나온 결정 둘이다.

**① 셀을 누르면 확인 없이 바로 채팅창**

(6)에서 기획서 260919 6-1대로 *"대화방으로 이동할까요?"* 확인창을 넣었는데 **안 하기로 했다.**
🚨 **기획서에는 아직 그 문장이 있지만 추후 지워질 예정**이다 — 기획서를 다시 읽고 되살리지 말 것.
`ConfirmDialog` 호출과 ARB 키(`chatRoomsMoveConfirm`)를 걷어냈다.

📌 **기획서 문장보다 사용자의 직접 결정이 앞선다.** 신뢰 순서(기획사항 > 기획서 > 이미지)의 맨 위에는
대화 중에 내려진 결정이 있다 — 기획사항 파일에 아직 안 적혔을 뿐이다.

**② 받은 신청 팝업이 위아래로 "울렁"거렸다 — 스크롤을 뺐다**

시안대로 쌓으면 **2344px**인데 폰(S24+)의 세로가 폭 기준으로 약 2340이라 **몇 픽셀 넘쳤고**,
그 몇 픽셀 때문에 스크롤뷰가 살짝 움직였다. 스크롤을 막기만 하면 아래 버튼이 잘린다 —
그래서 **사진 칸이 남는 높이를 차지**하게 바꿨다. 흰 패널·버튼은 시안 크기 그대로고,
글이 길어지면 그만큼 사진이 줄어든다. 테두리 그림이 세로로 늘거나 줄면 모서리가 타원이 되므로
사진 모서리도 **같은 비율의 타원**으로 자른다(삐져나오지 않게). 함정 #85.

**확인(에뮬레이터)**: 셀 → 바로 채팅창 ✅ · 팝업을 위로 끄는 **도중에** 찍은 화면이 끌기 전과
**픽셀까지 같다** ✅(움직이지 않는다) · 버튼이 홈 바 위로 온전히 들어온다 ✅.

⚠️ **곁가지 — 누군가 에뮬레이터를 만졌다.** 데모 신청(미유)이 16:10:53에 열리고 13초 뒤 **수락**돼 있었다.
그 시각에 이 세션은 에뮬레이터를 건드리지 않았다(명령 기록으로 확인). (6)에 적은 *"[원문보기]를 눌렀더니
팝업이 한 번 닫혔다(재현 안 됨)"* 도 **같은 이유였을 수 있다** — 코드 버그로 단정하지 말 것.
데모 데이터는 다시 채웠다.

**파일**: `chat_rooms_screen.dart` · `received_request_screen.dart` · ARB 2벌 · 문서 07·09

### 2026-09-19(6) — 대화방 UI 개편: 대화 목록 · 받은 신청 · 받은 신청 팝업 (**V26**)

**자료 셋이 왔다.** 신뢰 순서는 사용자가 정해 줬다 — **기획사항 > 기획서 > 이미지**.

| 자료 | 무엇 |
|---|---|
| `D:\Plan_Chat\기획서\2026-09-19 기획사항.txt` | 대화방 규칙 7줄 + **변경사항**(신청 한마디 100자 통일) |
| `D:\Plan_Chat\기획서\달빛톡 기획서_260919.docx` | 260906판과 diff하니 **6-1·6-2가 통째로 다시 쓰였고**(53줄) 그림은 image15·16 두 장만 바뀜 |
| `D:\Plan_Chat\UI\Scene_Talk\{Talk List, Application Received}` | 리소스 20장 + 예시·좌표 그림 6장 |

📁 기획서 폴더가 또 바뀌었다 — **`D:\Plan_Chat\기획서\`** 아래에 판별로 둔다(260906 · 260919 · 기획사항).

**① 모순이 난 자리와 고른 쪽**(전부 신뢰 순서대로)

| 자리 | 기획사항 | 기획서 | 이미지 | 구현 |
|---|---|---|---|---|
| 탭 빨간 점 숫자 | **99가 최대** | 99 넘으면 숫자 안 씀 | — | 99에서 멈춘다 |
| 화살표 | **"뒤로가기 말고는 없음!"** | — | 셀마다 `>` | `icon_next`는 **들이지도 않았다** |
| 접속 표시 | "접속중이라면 on" | 온라인일 때만 | `온라인`/`오프라인` 글자 | `ON` 그림, **온라인일 때만** |
| 셀의 미확인 | "레드닷은 확인 안 한 메시지가 있을 경우" | `N` 표시 | 좌표 그림은 `N`, 채운 셀은 `1` | 좌표가 있는 `N`(`icon_newmark`) |
| 받은 신청 번역 | **무조건 공짜** | 자동 번역 지원 | `[원문보기]` | 서버 scope **`REQUEST`**(쿼터 밖) |

**② 셀이 완전히 바뀌었다 — 상대 프로필 정보가 필요하다**

예전엔 한 줄 리스트(동그란 아바타)였는데 이제 **2열 카드**(`frame_list` 504×522)다.
상대의 **프로필 사진**(포스트 사진 아님) · 이름 · 나이 · 국기 · 마지막 대화 시각 · 글 25자 + `…`.
서버는 이미 대부분 주고 있었다(`partnerPhotoUrl`=프로필 사진 key). 바꾼 것은 둘뿐 —

- **미리보기는 마지막 "글"** — *"이미지 및 음성 대화는 제외"*. 음성이 마지막이면 그 전 글을 보여 준다.
  🚨 **시각은 종류와 무관하게 마지막 메시지**다(음성도 대화가 오간 시각). 두 값을 한 질의에서 **다른 조건**으로 뽑는다.
- **받은 신청의 `N`** — *"받은 신청의 화면 구성과 기능은 대화 목록창과 동일"*. 대화 목록의 미확인이
  "마지막 메시지를 확인 안 함"이니 신청에서는 **그 신청을 아직 안 열어 봄**이다. 칼럼이 없어 **V26
  `viewed_at`** 을 만들었고, **받는 사람이** [포스트 정보]를 열 때 찍힌다(보낸 사람이 열면 안 찍힌다 — 검증함).
  예전 안건 *"주황 N이 무조건 붙는다"* 가 이걸로 풀렸다.

**③ 받은 신청 팝업(= 기획서의 [포스트 정보])** — 새 화면 `received_request_screen.dart`.
위는 사진(좌우로 넘김, `frame_popup_top`), 아래는 **흰 패널이 글 길이만큼 늘어나고** `frame_popup_bottom`이 마개다.
`[대화하기]`는 수락에서 끝나지 않고 **새 채팅창을 바로 연다**(기획서 — "신규 채팅창 호출").

`[원문보기]` 동작은 두 자료를 합쳤다 — 기본은 **번역문만**(기획서 "자동 번역"), 누르면 **원문 위 · 구분선 ·
번역문 아래(파란 글)**(image16의 모양). 번역문이 원문과 같으면(같은 언어 · 공급자 꺼짐) **버튼을 감춘다** —
같은 말을 두 번 보여 줄 이유가 없다. ⚠️ 그래서 **개발 중엔 이 버튼이 안 보인다**(`provider: none`).
보려면 서버를 `APP_TRANSLATE_PROVIDER=mock`으로 띄울 것.

**④ ~~셀을 누르면 확인 후 채팅창~~** — ⚠️ **같은 날 뒤집혔다**: 확인창 없이 바로 들어간다(2026-09-19(7)).

**⑤ 빠진 것**(260906판에는 있고 260919판에는 없다)
- 셀 오른쪽 `[친구]`·`[친구 신청]`·`[신청 대기]` 버튼 → **걷어냈다**(`FriendRelationButton` 삭제)
- 프로필 사진을 누르면 [포스트 정보] → 셀 전체가 채팅창으로 간다
- 🚨 *나가기·신고·차단 시 삭제*, *받은 신청 14일 만료*, *[포스트 정보]의 신고·차단* 문장도 빠졌다.
  앞의 둘은 동작을 남겼지만, **셋째는 새 팝업 시안에 ⋮ 메뉴가 없어 받은 신청에서 신고·차단할 길이 사라졌다**
  ([프로필 보기]에도 그 메뉴가 없다 — 거절만 된다). 시안·기획서가 둘 다 뺀 자리라 임의로 되살리지 않았고,
  셋 다 문장을 한 줄로 합친 건지 폐지한 건지 모른다 — 안건으로 올렸다(함정 #84, [10 §0-2](10-open-questions.md))

**⑥ 변경사항 — 신청 한마디 100자 통일(V26)**

*"대화신청과 친구신청의 요청문구의 최대숫자는 100자로 변경 및 통일. 공백, 이모지, 특수문자까지 모두
문구로 취급. 줄바꾸기는 불가."* 오늘만 세 번째 값이다(200 → 150(V25) → **100**).

- 서버: 두 신청이 **한 규칙**(`common.text.RequestMessages`) — 줄바꿈은 **공백으로 바꾸고**(거절 안 함),
  코드포인트로 센다. 친구 신청도 이제 한도 숫자를 `field`에 싣는다(예전엔 `"message"`를 실었다).
- 클라: 🚨 **`maxLength`를 걷어냈다** — 글자 모양 단위라 `👍🏽`를 1로 센다(함정 #82). 코드포인트로 세고
  넘치면 **글자 모양 단위로** 자르는 규칙(`request_message_input.dart`)을 두 팝업이 같이 쓴다.
  엔터는 줄을 바꾸지 않는다(`TextInputAction.done`), 붙여넣은 줄바꿈은 공백이 된다.

**⑦ 검증**

| 무엇 | 결과 |
|---|---|
| `tools/verify/verify_talk_room.py`(새로 둠) | **23/23** — 100자(대화·친구) · 이모지/공백 · 줄바꿈 · `viewed` · 미리보기·시각 · 번역 무료 |
| 기존 `verify_moderation` / `verify_feed_block_page2` | 22/22 · 4/4(회귀 없음) |
| `test/request_message_input_test.dart`(새로 둠) | 5건 — 줄바꿈 · 코드포인트 · 결합 이모지 안 쪼갬 |
| 에뮬레이터(Pixel_10)에서 눈으로 | 탭 숫자 · `N` · 25자 `…` · 음성 뒤 글 미리보기 · 사진 없는 빈 칸 · 확인창 · 받은 신청 `N`이 열어 본 뒤 꺼짐 · 팝업 · `[원문보기]`(mock) · `[대화하기]` → 새 채팅창 |

⚠️ 에뮬레이터에서 `[원문보기]`를 눌렀더니 **팝업이 한 번 닫혔다.** 이후 다섯 번 눌러도 재현되지 않았고
로그에 예외도 없었다 — 원인 불명으로 남긴다(폰에서 또 보이면 알려 달라고 했다).
⚠️ **`ON` 표시는 눈으로 못 봤다** — 소켓이 붙어야 켜져서 데모 데이터로는 만들 수 없다(코드는 `N`과 같은 모양이다).

**데모 데이터를 저장소에 뒀다** — `tools/demo/demo_talk.sql`. [LINE] 목 로그인 계정에게 대화 3칸·신청 2칸을 넣는다
(전부 `demo-` 접두어, 다시 돌리면 먼저 비운다). 사진은 `server/server/uploads/seed/`를 쓰는데 이건 저장소에 없다(gitignore).

**아직 안 한 것**: 채팅창 자체(메시지 화면)는 **리소스가 안 와서 그대로**다 · 포스트·가든의 머리글을
공용 `ArtTopBar`로 옮기지 않았다(대화방만 먼저 씀).

**파일**: 서버 `V26` · `RequestMessages` · `ChatService` · `FriendService` · `ChatMapper(.java/.xml)` ·
`ChatRequestEntity/Dto` · `PostInfoService` · `TranslateScope` · `GardenService` · `application.yml` /
클라 `chat_rooms_screen.dart`(전면) · `received_request_screen.dart`(신규) · `talk_art.dart`(신규) ·
`art_top_bar.dart`(신규) · `request_message_input.dart`(신규) · `chat_request_dialog.dart` ·
`friend_request_dialog.dart` · `chat_models.dart` · `chat_provider.dart` · `garden_api.dart` · ARB 2벌 ·
에셋 20장(전달 21장 중 `icon_next` 제외) · `pubspec.yaml` / 도구 `verify_talk_room.py` · `demo/demo_talk.sql`

### 2026-09-19(5) — 🤖 봇 데이터 예고 + 가든 빈 상태는 **만들지 않기로** 확정

직전 작업에서 *"가든이 비면 안내가 아예 없는데 괜찮나"* 를 물었고, 답이 왔다.

**① 먼저 확인한 것 — 빈 상태는 원래부터 없었다**

내가 걷어낸 문구가 기획에서 온 것인지 되짚었다. **아니었다.**

| 어디 | 무엇이 있나 |
|---|---|
| 기획서 본문 4-1 | *"모든 포스트 사진 풀이 소진 되었을 경우, **다시 반복하여 출력**"* (일반·부스팅 각각) |
| 시안 31장 | 달빛가든은 image7·image8 둘뿐 — **둘 다 카드가 있는 정상 상태** |
| `gardenEmptyTitle`/`Detail` | **우리가 지어낸 문구**(커밋 `76e8f88`, 다국어 작업 때) |

즉 기획은 **비는 상황 자체를 상정하지 않는다** — 다 보면 다시 돌린다.
그 반복은 이미 구현돼 있다(`GardenService`: 후보가 바닥나면 스킵·15분 제외를 풀고 재조회).
그래서 진짜로 비는 것은 **"오늘 공유한 사람이 0명"** 인 경우뿐이고, 기획서에 답이 없던 자리다.

**② 결정: 빈 상태 화면을 만들지 않는다**

문구도 그림도 요청하지 않는다. [08](08-assets-checklist.md)에 올렸던 *"가든 빈 상태 배경"* 요청을 **철회**했다.

**③ 🤖 그 이유가 중요하다 — 봇 데이터가 예고됐다**

> *"추후 봇 데이터를 넣어서 만약 유저가 없다면 봇 데이터를 출력하게 할 것."*

🚨 **빈 상태를 안 만드는 결정은 이 예고에 묶여 있다.** 봇이 무산되면 **그 결정부터 되돌려야 한다** —
문서 세 곳(04 §4-0 · 09 §4-1 · 11 §2-3)에 그 의존을 적어 뒀다. 지금 구현할 것은 없지만,
**착수 전에 정해야 값이 싼 것들**이 있어 미리 남긴다.

| 정할 것 | 안 정하면 |
|---|---|
| **봇을 무엇으로 구별하나** | 🔴 이게 없으면 아래가 전부 불가능하다 |
| 봇에게 대화 신청·친구 신청이 가나 | 답이 없어 14일 만료로 사라진다 — **루나는 이미 나갔다** |
| 신고·차단 대상인가 / 통계에 섞이나 / 온라인으로 뜨나 | 전환율·부스트 효과 측정이 오염된다. 프레즌스는 소켓이 있어야 갱신된다 |
| "유저가 없다"의 기준(0명? N명 미만?) | 순서는 진입 시 한 번 정해지므로 **판정도 그때 한 번**이다 |

📌 **지금 구조가 이미 정해 놓은 것 둘**(설계할 때 공짜로 얻는 제약이다)

- **봇도 실제 표를 타야 한다.** 후보 조건이 `published_at` + **`EXISTS(post_photos)`** +
  `status='ACTIVE'` + 차단·신고 제외다. 봇용 별도 경로를 만들면 **조건이 두 벌이 되어
  한쪽만 늙는다** — 함정 #58이 정확히 그 사고였다.
- 🚨 **영업일마다 다시 만들어야 한다.** 후보는 `session_date = 오늘`이고 18:05 배치가
  **지난 영업일 사진을 지운다.** 한 번 넣어 두면 하루 뒤에 사라진다 — **생성 배치가 필요하다.**

📌 ARB 두 줄(`gardenEmptyTitle`/`Detail`)은 **지우지 않고 남겼다.** 봇이 늦어져 임시 안내가
필요해지면 되살리면 된다. 코드 주석에 *"일부러 안 쓴다"* 고 적어 뒀다.

**파일**: `garden_screen.dart`(주석) · 문서 04·07·08·09·11

### 2026-09-19(4) — 실기기에서 잡은 둘: 포스트 스크롤 · 가든 빈 카드

폰(Galaxy S24+)에 빌드해 올린 뒤 **직접 만져 보고** 나온 것 둘이다.
**둘 다 에뮬레이터와 코드만 봐서는 안 보였다.**

**① 포스트 화면이 스크롤되려 했다 — 스크롤할 것이 없는데**

카드 높이를 *남은 높이*로 계산해 **한 화면에 정확히 들어차는** 구성인데,
`AlwaysScrollableScrollPhysics`가 남아 있었다(당겨서 새로고침용). 그래서 위아래로 끌면
**안드로이드 12+의 stretch 오버스크롤로 화면 전체가 늘어난다** — 움직이는데 아무 데도 안 간다.

`NeverScrollableScrollPhysics`로 막았다. **위젯을 걷어내지 않은 이유**는 화면이 아주 짧은
기기에서 높이가 모자랄 때 **오버플로 줄무늬 대신 잘리게** 하기 위해서다.
⚠️ 대신 **이 화면의 당겨서 새로고침이 사라진다**(로딩·오류 화면에는 남아 있고, 본문은
낡으면 스스로 다시 읽는다). 함정 #79.

**② 🚨 달빛가든에 "빈 카드"가 떠 있었다 — 그리고 그건 빈 목록이 아니었다**

사용자는 *"필터를 전체로 두니 비어 있는 창이 뜬다"* 고 했다. 그런데 API를 찍어 보니
**목록은 비어 있지 않았다** — 항목이 17개 오는데 전부 이랬다:

```
nickname: null, age: null, photoUrls: [], totalPhotos: 0, interests: []
```

즉 **빈 상태가 아니라 "그릴 것이 없는 카드"** 였다. 후보 조건이
`published_at IS NOT NULL` 하나뿐이라 **사진 0장인 포스트가 후보로 들어온다.**

🚨 **이건 개발 데이터만의 문제가 아니다.** 공유는 사진 1장 이상이어야 하지만
**그 뒤에 지울 수 있고**(교체 3회), `deletePhoto()`는 `published_at`을 지우지 않는다.
→ 실사용자도 **마지막 사진을 지우면 남의 가든에 검은 칸으로 남는다.**
후보 조건에 `EXISTS (post_photos)`를 넣었다 — **두 쿼리 모두**에(#58). 함정 #80.

**실제로 그 17개를 만든 것은 우리 검증 스크립트였다.** `_common.py`의 `publish_post()`가
`posts`만 넣고 `post_photos`를 안 넣었다. 스크립트는 API를 거치지 않고 DB에 직접 쓰므로
**서버가 막는 조건을 그냥 통과한다.** 사진 행을 같이 넣도록 고쳤고, 남아 있던 20건은 지웠다. 함정 #81.

**③ 빈 목록일 때는 배경만 남긴다**

기획: *"원래 목록에 없다면 비어있다는 백그라운드만 보여야 한다."*
아이콘 + 문구 + `[다시 시도]` 패널을 띄우던 것을 걷어냈다.

⚠️ **다만 지금은 밤 배경만 남고 안내가 없다.** 포스트 화면은 빈 상태에 **글자가 구워진
그림**(`back_nopost.png`, 1022×1790)이 카드 자리를 채우는데 **가든에는 그 짝이 없다.**
안내가 필요하면 **그림을 받아야 한다**([08 §0](08-assets-checklist.md)에 올려 뒀다) —
여기에 ARB 문구를 얹으면 그림이 왔을 때 **같은 말이 두 번** 나온다(2026-09-06 선례).

**확인** — 고친 뒤 양쪽을 다 봤다(#62).

| 본 것 | 결과 |
|---|---|
| 사진 0장인 사람이 피드에서 빠지는가 | ✅ `{"items":[]}` |
| **사진 있는 사람은 그대로 뜨는가**(과하게 거르지 않았는가) | ✅ `verify_moderation` 22/22 — *"차단 전에는 A가 B의 가든에 뜬다"* 포함 |
| 캐시된 순서(2페이지)에서도 같은 조건인가 | ✅ `verify_feed_block_page2` 4/4 |

**파일**: `home_screen.dart` · `garden_screen.dart` · `GardenMapper.xml` ·
`tools/verify/_common.py` · 문서 07·08

### 2026-09-19(3) — 관심사 리소스 규칙 확정: **버튼·아이콘은 전부 이미지**

기획이 한 줄로 정리해 줬다 — *"관심사에 존재하는 버튼들, 아이콘들은 전부 이미지 파일이야.
코드가 그려내거나 텍스트로 하는 게 아니야."*

**이건 정정이다.** 직전 세션(§2026-09-19(2))에서 *"관심사 시트는 코드로 그리므로 새 그림이
필요 없다"* 고 기록했는데 **정반대**였다. 원인은 **"코드가 지금 그렇게 그린다"를
"그렇게 그리기로 되어 있다"로 읽은 것**이다. `Icons.*`는 화면을 멀쩡하게 만들어서
**완성된 자리처럼 보인다** — 실제로는 아무것도 안 온 자리다(함정 #78).

**지금 상태 — 37종 중 한 장**

| | 지금 |
|---|---|
| 관심사 칩 | `Interest_movie.png`(204×89) **한 장.** 나머지 36종은 `Icons.*` + `Container` |
| 그룹 아이콘 4 | 전부 `Icons.*`(취미·라이프스타일·문화/엔터·스포츠) |
| 시트 버튼 | 전부 `Icons.*` — `전체 초기화` · 칩의 `×` · 펼침/접힘 · `저장하기` |

🚨 **받은 한 장이 요청 규모를 정한다.** `Interest_movie.png`는 아이콘과 `영화` 글자가
**한 장에 같이 구워져 있다.** 글자가 들어간 그림이므로 [14 §2](14-ui-ground-rules.md)에 따라
**일본어판이 따로 필요하다** — 칩만 **37 × 2 = 74장**이 된다.
08 §0-1이 예전에 *"처음부터 한/일 두 벌로 받아야 74장을 두 번에 나눠 받지 않는다"* 고
적어 둔 것이 그대로 맞았다.

**같이 물어봐야 두 번 안 받는 것 셋**([08 §0-2](08-assets-checklist.md)에 정리)
1. 칩이 **[관심사 등록] 시트와 달빛가든 카드** 양쪽에 나온다 — 한 규격으로 둘 다 될까?
2. **선택/미선택 두 상태**가 그림으로 올까(시안은 고른 칩에 체크+보라 테두리), 코드가 얹을까?
3. 개수 표시 `(2/3)`는 **폰트가 맡는다**(14 §3 — 값이 변하는 것). 그림으로 만들지 말 것.

📌 **코드 쪽 준비는 이미 돼 있다.** `ProfileCatalog`의 `IconData` 표를 **코드 → 에셋 경로**로
바꾸고 `ArtImage`로 그리면 되고, `garden_screen.dart`에 있는 *"영화만 시안 그림이 있다"* 는
분기가 그때 사라진다. ⚠️ **ARB의 `interest*` 37키는 지우지 말 것** — 그림이 못 가는 자리에 남는다.

**파일**: `profile_catalog.dart`(주석) · `InterestsRequest`(주석) · 문서 07·08·09·10·14

### 2026-09-19(2) — 기획 답변 반영: **둘 다 본문이 맞았다** (관심사 3개 · 대화 신청 150자 **V25**)

앞선 대조에서 올린 안건 둘에 답이 왔다.

| | 본문 | 시안 | 답 | 반영 |
|---|---|---|---|---|
| 관심사 등록 | **3개** | "최대 8개" + `(3/8)` | **3개** | 상수 두 곳(8 → 3) |
| 대화 신청 한마디 | **150자** | `0/200` | **150자** | **V25** |

> 🚨 **뒤늦게 안 것: 이 둘은 새로 발견한 게 아니다.**
> [12 §5](12-plan3-diff.md)가 **2026-08-29에 둘 다 `🟡 코드 수정`으로 적어 뒀고**
> D1에 *"이미 8개 고른 사용자는 앞 3개만 남긴다"* 는 답까지 받아 뒀는데,
> **같은 줄의 댓글 50자만 반영되고 나머지 둘은 조용히 빠졌다.**
> V19는 오히려 시안(`0/200`)만 보고 **반대 방향**으로 갔다 — 12에 150이라 적혀 있는데도.
> 교훈을 함정 #71로 바꿔 적었다: **목록을 만들면 "했다"는 착각이 생긴다.**
> (D1의 마이그레이션은 필요 없었다 — 3개를 넘게 고른 사용자가 없었다)

> ⚠️ **이 항목은 한 번 잘못 적혔다가 고쳐졌다.** 처음 답을 받을 때 관심사를 *"8개 유지"* 로
> 옮겨 적고 그 위에 교훈까지 세웠는데(함정 #75 초판), 되물으니 **3개**였다. 지금 표가 맞다.

🚨 **관심사는 "고르는 개수"만 3이고 종류는 37종 그대로다.** 이걸 헷갈리면 카탈로그를 3개로
줄일 뻔한다 — 기획 문장도 *"[관심사 등록]은 최대 3개까지 **지정** 가능"* 으로, 목록이 아니라
**선택 한도**를 말한다.

**고친 곳은 상수 둘뿐이었다** — 서버 `InterestsRequest`의 `@Size`와 클라 `ProfileCatalog.maxInterests`.
📌 **문구는 하나도 안 고쳤다.** ARB가 `{max}`로 받아 조립하고 있어서
*"관심사는 최대 3개까지 선택할 수 있어요"* · `(2/3)` · `저장하기 (2/3)` 가 **저절로** 따라왔다.
②단계에서 세운 *"숫자를 문구에 굳히지 말 것"* 이 여기서 값을 했다 — 굳혀 뒀다면
한·일 ARB 두 벌에서 문장을 찾아 고쳐야 했고, 그중 하나를 빠뜨렸을 것이다.

🚨 **여기서 한 번 더 틀렸다 — "이 시트는 코드로 그리므로 새 그림이 필요 없다"고 적었는데,
기획은 그 반대였다**: *"관심사에 존재하는 버튼들, 아이콘들은 전부 이미지 파일이야.
코드가 그려내거나 텍스트로 하는 게 아니야."*(2026-09-19)

**코드가 지금 그렇게 그리고 있다는 것**과 **그렇게 그리기로 되어 있다는 것**을 혼동했다.
`Icons.*`로 멀쩡히 보이니 완성된 자리로 읽은 것인데, 실제로는 **아직 아무것도 안 온 자리**다
(37종 중 `Interest_movie.png` 한 장만 와 있다). 🚨 **머티리얼 아이콘은 결정이 아니라 자리 표시다**(함정 #78).

그래서 요청 규모가 생겼다 — 받은 한 장이 **아이콘과 `영화` 글자를 한 장에** 담고 있어
글자가 들어간 그림이고, [14 §2](14-ui-ground-rules.md)에 따라 **일본어판이 따로 필요하다**.
칩만 **37 × 2 = 74장**이고 그룹 아이콘·시트 버튼이 더 붙는다. 목록과 같이 물어볼 것은
[08 §0-2](08-assets-checklist.md)에 정리했다.

**기존 데이터는 건드릴 게 없었다** — 3개를 넘게 등록한 사용자가 없었다(6행/4명).
있었다면 줄이는 마이그레이션이 필요했을 자리다(V25의 컬럼 폭과 같은 성격).

**V25 — 좁히는 마이그레이션이라 조심할 곳이 있었다**

V19가 100 → 200으로 **넓힐 때** 스스로 적어 둔 문장이 그대로 맞아떨어졌다:
*"넓히는 방향이라 기존 행은 그대로 산다. 반대로 좁힐 때만 조심하면 된다."*

MariaDB는 150자를 넘는 행이 하나라도 있으면 `Data too long`(1406)으로 ALTER를 거부하고,
**Flyway가 실패하면 서버가 아예 안 뜬다.** 그래서 넘치는 행을 `LEFT(message, 150)`으로
**먼저 자르고** 폭을 줄인다. 자르는 것 자체는 마이그레이션 주석에 남겼다 — 출시 전이라
개발 데이터뿐이고, 150자를 넘는 행은 **잘못된 한도로 받아 놓은 것**이다(함정 #76).

**고칠 곳이 네 군데였다**(함정 #77) — 설정 `app.chat.request-message-max-length` ·
`@Value` 폴백 · 컬럼 폭 · **클라의 폴백 기본값**(`ChatRequestQuota.fromJson`).
클라는 서버가 준 `maxLength`를 쓰지만 못 받을 때의 기본값이 따로 있어서,
그것만 200으로 남으면 **입력칸이 200자를 받아 놓고 전송에서 거절당한다.**

**확인 — 경계를 양쪽에서**

| 본 것 | 결과 |
|---|---|
| Flyway가 V25까지 적용 | ✅ `now at version v25` |
| 컬럼이 실제로 좁혀졌는가 | ✅ `varchar(150)` + 주석 갱신 |
| 쿼터 응답의 `maxLength` | ✅ `150` |
| **150자**(경계) 전송 | ✅ 200, DB 저장 길이 150 |
| **151자** 전송 | ✅ 400 `VALIDATION_FAILED` + **`field: "150"`**(화면이 문구를 만들 수 있다) |

⚠️ 배치 엔드포인트를 켜려고 `--args`에 인자를 **둘** 넘겼다가 트랩 #42에 그대로 걸렸다 —
PowerShell `Start-Process -ArgumentList`가 공백에서 쪼개 `Unknown command-line option`이 났다.
이번엔 dev 엔드포인트가 필요 없어 인자 하나로 띄워 피했다.

**파일**: `V25__chat_request_message_150.sql` · `application.yml` · `ChatService` ·
`CreateChatRequestBody` · `chat_models.dart` · 문서 02·04·07·09·10·14

### 2026-09-19 — 전달본·기획서를 해시와 본문으로 재대조 (기획 충돌 2건 발견)

다른 기기에서 6커밋을 받고, `D:\Plan_Chat`이 **다른 기기와 같은 구조로 정리된 뒤**
*"어차피 다 작업된 부분이지만 한 번 더 확인"* 요청으로 처음부터 다시 맞춰 봤다.

**폴더가 평평해졌다** — `Plan_3`·`Plan_4`가 없어지고 기획서는 `D:\Plan_Chat` 바로 아래,
리소스는 `D:\Plan_Chat\UI\{Scene_Post,Scene_Garden}`이다. 옛 기록의 `Plan_4\...` 경로는
그때의 자리이니 그대로 찾으면 없다.

**① 리소스 69장 — 해시로 전량 대조, 빠짐없이 들어가 있었다**

| 확인 | 결과 |
|---|---|
| 전달본 69장이 저장소에 **내용으로** 다 있는가 | ✅ 전부 |
| 이름이 바뀐 것 | **13장** — `_jap` 12장 → `ja/`, `_kor` → 원문, `frame_post_album Pass`(공백) → `_pass` |
| 저장소 `scene_*` 중 전달본에 없는 것 | **없음** |
| 저장소에만 있는 그림 | 4장 — `login_bg.jpg`(막힌 것 C) + 온보딩 3장(옛 더미) |
| 전달본 안의 같은 그림 | `button_Pick.png` == `icon_pick.png` — **두 폴더로 같은 PICK 마크가 왔다**(의도) |

📌 **"69장 받음"과 "69장 적용됨"은 다른 말이다.** 이름이 13장이나 바뀌어 있어
파일명으로 세면 맞출 수 없다 — **해시로 갈라야** 빠진 것과 개명된 것이 구분된다(함정 #66의 반대 방향).

**② 🚨 기획서 본문에서 코드와 다른 수치 둘을 찾았다**

수치가 든 문단을 전부 뽑아 설정값과 하나씩 맞췄다. 사진 2/9장·삭제 3회·댓글 50자·
대화 신청 10회 무료·루나 5·음성 5회·대화방 번역 5개·친구 100명·지역 2곳·소개 50자·
한마디 100자·영업일 18시는 **전부 일치**했다. 어긋난 것은 둘이다 —

| | 본문 | 시안 | 코드 |
|---|---|---|---|
| 대화 신청 메시지 | **150자** | `0/200` | **200**(V19) |
| 관심사 등록 | **3개** | "최대 8개" + `(3/8)` | **8** |

**관심사는 본문이 시안을 잘못 읽은 것으로 보인다** — 시안에 *"최대 8개"* 가 글자로 박혀 있고
`3/8`은 그 화면에서 셋을 고른 상태다. 본문이 그 `3`을 한도로 옮겨 적었다.
둘 다 [10 §0](10-open-questions.md)에 적어 기획 확인 대상으로 올렸다.

🚨 **이건 "다 된 작업"을 다시 봤기 때문에 나왔다.** 앞선 세션들은 기획서가 갱신될 때마다
**바뀐 줄**을 쫓았는데(그래서 6-1·6-2를 놓쳤다가 찾았다), 이번엔 **안 바뀐 줄**에 있었다.
diff는 새로 생긴 어긋남만 보여 주고, **처음부터 어긋나 있던 것은 영영 안 보여 준다.**

**③ 검증 스크립트가 이 기기에서도 도는 것을 확인했다** — `verify_moderation.py` **22/22**,
`verify_feed_block_page2.py` **4/4**. Python이 없어 새로 설치했다(§2-1에 절차를 적었다).
⚠️ 설치해도 **열려 있던 셸에서는 안 잡힌다** — PATH는 새 셸부터고, 윈도우 스토어 별칭이
먼저 잡혀 *"Python was not found"* 가 뜬다. 절대경로로 부르면 된다.

**④ V24를 적용했다**(이 기기는 V23이었다). `flutter analyze` 무경고 · `flutter test` 18건 통과.

**파일**: 문서 07·09·10·14 · `tools/README.md`

### 2026-09-14(2) — 포스트 화면을 시안 좌표에 맞춤 (하트·말풍선·휴지통 자리)

전달본을 붙인 뒤 **시안과 한 번 더 대조**했다. 사용자가 *"말풍선·하트·휴지통은 위치가 변해야
할 것"* 이라고 짚어 줬고, 실제로 셋 다 어긋나 있었다.

**① 하트·말풍선이 아직 `Icons.*` 였다**

전달본에 `button_heart.png`(72×67)·`button_comment.png`(71×71)가 왔는데
코드 아이콘(`Icons.favorite`·`Icons.mode_comment_outlined`)이 그대로 남아 있었다.
그림으로 바꿨다 — **달빛가든과 같은 그림**이라 두 화면에서 달라 보이지 않는다.

**② 🚨 셋의 자리가 시안에 따로따로 박혀 있다 — 붙여 놓으면 안 된다**

| 요소 | 시안 | 그전 |
|---|---|---|
| 하트 | `64, 2137` | 카드 왼쪽에서 41 — 맞음 |
| 말풍선 | `324, 2133` | **하트 바로 옆**(한 Row에 붙여 둠) |
| 휴지통 | `903, 631` | **모서리(top 12, right 12)** — 배율도 안 걸림 |
| 공유 | `577, 2099` | 오른쪽 41(시안은 60) |
| PICK | `414, 527` | **[TOP] 바로 옆**(시안은 사이가 106) |

하트와 말풍선 사이가 **260이나 벌어져 있는 이유**가 있었다 — 그 틈이 **좋아요 수가 놓이는 자리**다.
붙여 놓으면 숫자가 들어갈 곳이 없어 넷이 다닥다닥 몰린다(실제로 그랬다).

📌 **시안이 좌표를 따로 준 것은 "각자 제자리가 있다"는 뜻이다.** Row로 묶어 간격으로 푸는 순간
시안과 달라지고, 그림 크기가 바뀔 때마다 또 어긋난다.

**③ 좌표를 카드 기준으로 환산해 상수로 박았다**

시안은 **화면 절대좌표**를 주는데 카드 높이는 기기마다 다르다. 카드 좌상단(23, 475)을 빼서
`PostArt`에 넣고, **위쪽 요소는 윗변·아래쪽 요소는 아랫변 기준**으로 잡았다.

**④ 🚨 컨트롤을 "사진 상자"가 아니라 "카드 상자"에 얹었다**

컨트롤들이 사진을 자르는 안쪽 `Stack`에 들어 있었다. 그 상자는 사진이 외곽선 밖으로 못 나가게
`photoInset`만큼 줄여 둔 것이라, 거기에 얹으면 **시안 좌표가 그만큼 밀리고
앨범패스 여부에 따라 밀리는 양까지 달라진다**(일반 4.9 · 패스 9.1). 바깥 `Stack`으로 옮겼다.

**⑤ 확인** — 에뮬레이터에 테스트 사진을 넣어 **사진이 있을 때만 보이는 것들까지** 봤다.
`adb push` → 미디어 스캔 → 앨범에서 선택. TOP·휴지통이 시안 자리에 들어갔고
삭제 확인 팝업("이 사진을 삭제할까요?")까지 정상. 확인 후 사진과 테스트 파일을 지워 원상 복구했다.

⚠️ **`adb push`에 `MSYS_NO_PATHCONV=1`을 쓰면 윈도우 원본 경로가 깨진다**(함정 #34의 이면) —
기기 경로는 변환을 막아야 하고 로컬 경로는 변환이 필요하다. 원본은 `C:/...` 형태로 넘길 것.

**⑥ 곁들여**: `dart format`을 돌렸다가 **되돌렸다.** 저장소가 미포맷 상태(103개 중 51개가
바뀐다)라 한 파일만 포맷하면 **491줄이 바뀌어 실제 변경이 묻힌다.** 들여쓰기만 손으로 맞췄다.

**파일**: `post_art.dart`(카드 기준 좌표) · `home_screen.dart`(컨트롤 층 이동·하트/말풍선 그림화) ·
문서 07·08·14

### 2026-09-14 — UI 전달본 적용(포스트·달빛가든·주메뉴) + 일본어 그림이 처음 켜졌다

**`Plan_Chat/UI`로 새 전달본이 왔다**(Scene_Post 12장 · Scene_Garden 57장).
여기서부터의 UI는 **라이브로 간다**는 전제로 작업했다([14](14-ui-ground-rules.md)).

**① 먼저 해시로 갈랐다 — 46장은 픽셀까지 같고 이름만 달랐다**

69장 중 **46장이 기존 에셋과 해시가 일치**했다. 즉 이번 전달본의 대부분은 **개명**이고,
진짜 새 그림은 **23장**이다. 이걸 먼저 갈라 두지 않았으면 "전부 새로 붙인다"고 착각해
바뀐 23장이 어디인지 못 봤을 것이다.

| 새로 온 것 | |
|---|---|
| **일본어 주메뉴 글자 10장** | `ja/` 장치가 **처음으로 실제 작동**했다 |
| 필터 **값** 칩 8장 | `여자`·`남자`·`10~40대`·`한국`·`일본` |
| 카메라 버튼 | 코드로 그리던 것이 그림으로 왔다 |
| `새 사진 등록하기`·`달빛 한마디`·국기 2장 | |

**② 에셋 폴더를 전달 폴더에 맞췄다**

`Scene_Post` → `scene_post/`, `Scene_Garden` → `scene_garden/`. **이름도 전달본 그대로.**
다음 전달본을 그대로 떨어뜨리면 되도록 한 것이다. 손댄 것은 둘뿐 —
경로에 공백이 있던 `frame_post_album Pass.png`와, `*_jap.png` → `ja/` 이동.

📌 **주메뉴 그림이 `scene_garden/`에 있다.** 모든 화면이 쓰는 것이지만 전달이 그쪽으로 왔다 —
받은 자리를 그대로 두고 각자 가리킨다. *"리소스는 한 화면 전용이 아니다"*(기획, 2026-09-14).

🚨 **경로를 이름으로 조립하지 말 것.** 전달본 이름이 규칙적이지 않다 —
대화방 아이콘은 `menu__room_icon_`(밑줄 둘), 친구는 `main_menu_icon_friend_`로 접두어와 어순이 다르다.
조립하던 코드를 **경로를 명시하는 방식**으로 바꿨다. 조립했으면 그 둘만 조용히 안 나왔을 것이다.

**③ 🚨 일본어 글자는 규격이 다르다 — 그리고 자리보다 넓었다**

| 탭 | 한국어 | 일본어 |
|---|---|---|
| 포스트 | 109 | 79 |
| 달빛가든 | 146 | **232** |
| 대화방 | 109 | 155 |
| 친구 | 72 | 80 |
| 프로필 | 107 | **234** |

*"같은 규격으로"* 를 그렇게 강조해 놓고, **첫 일본어 전달본부터 규격이 달랐다.**
그래서 `localizedAssets`를 **경로 → 일본어 규격** 지도로 바꿔 `ArtImage`가 언어에 맞는 크기로 그리게 했다.

그런데 그것만으로 부족했다 — **탭 한 칸이 206px인데 232·234가 왔다.**
일본어로 켜 보니 「月光ガーデン」과「チャット」가 겹치고 **「プロフィール」는 화면 밖으로 잘렸다.**
칸 안으로 **줄여 그리는** 쪽을 택했다(글자가 조금 작아지는 것이 겹치는 것보다 낫다).
규격이 맞는 그림이 오면 이 보정은 **저절로 안 걸린다**.

📌 **이건 화면을 열어 보지 않았으면 절대 못 찾는다.** 한국어로는 멀쩡했다.

**④ 필터 칩이 "값마다 그림"으로 돌아왔다**

전에는 라벨 그림 한 장에 고른 값을 **폰트로 덮어 그렸다.** 이제 값마다 칩이 한 장씩 와서
**아이콘까지 값에 맞게 바뀐다** — `여자`면 여성 아이콘, `한국`이면 태극기.
폰트로는 못 하던 것이고, 덮어 그리기 코드(`filterLabelLeft`·`filterChipFill`)를 걷어냈다.

🚨 **줄 폭을 상수로 굳히지 말 것.** 필터 줄이 시안의 `1031`로 박혀 있었는데
`달빛 한마디`가 330 → **335**로 커진 전달본에서 **줄이 1.9px 넘쳐 잘렸다.**
실제로 놓을 것들의 합으로 재도록 바꿨다 — 그림 규격이 또 바뀌어도 저절로 맞는다.

**⑤ 확인 — 에뮬레이터에서 눈으로**

| 본 것 | 결과 |
|---|---|
| 포스트 화면 전체 | 시안(`화면 확인 샘플.png`)과 일치 |
| **일본어로 전환** | 빈 상태 배경·주메뉴 글자가 일본어로 바뀜 ✅ |
| 일본어 주메뉴 겹침 | 고치기 전 재현 → 고친 뒤 해소 ✅ |
| 필터 값 3종 | `여자`·`20대`·`한국` — 아이콘까지 바뀜 ✅ |
| 필터 줄 오버플로 | 고치기 전 재현 → 고친 뒤 해소 ✅ |

일본어판이 없는 그림(타이틀·버튼 9장)은 **한국어가 그대로 나온다** — 의도한 폴백이다.
`flutter analyze` 무경고 · `flutter test` 18건 통과.

**파일**: `import`한 에셋 69장 · `pubspec.yaml` · `design_canvas.dart`(규격 지도) ·
`post_art.dart` · `garden_art.dart` · `main_bottom_nav.dart` · `home_screen.dart` ·
`garden_screen.dart` · `post_photo_viewer.dart` · `login_screen.dart` ·
`test/localized_assets_test.dart` · 문서 08·14

### 2026-09-06(4) — 받은 신청 14일 만료 + 신고·차단 정리 범위 확대 (**V24**)

**기획서가 또 갱신돼 있었다.** Plan_4의 정본 파일명이 `수정2`에서 **`달빛톡 기획서_260906.docx`**
로 바뀌었고, 직전 작업(16:50) **이후**에 들어온 판이었다. Plan_3 원본과 **본문 전문을 다시 diff**해
보니 앞선 기록의 "네 줄"이 아니라 **아홉 줄**이 달랐다.

| 늘어난 문장 | 상태 |
|---|---|
| 대화방 — "상대자 중 **어느 한쪽**이 나가기·신고·차단" | 이미 그렇게 동작 ✅ |
| 대화방 — "생성 후 **30일간 신규 메시지가 없을 경우** 삭제" | 2026-09-06(3)에서 구현 ✅ |
| 받은 신청 — 수락·거절 회신 시 삭제 | 이미 그렇게 동작 ✅ |
| 받은 신청 — **14일 무응답 시 삭제** | ❌ **없었다 → 이번에 구현** |
| 받은 신청 — 어느 한쪽이 **신고·차단** 시 삭제 | ❌ **없었다 → 이번에 구현** |
| [포스트 정보]의 프로필 보기·신고·차단 | 이미 있음 ✅ |

기획서 이미지 31장 중에서는 **`image4`(포스트 화면) 한 장만** 교체됐고, Plan_4 리소스로 이미
반영된 화면이라 화면 작업은 없었다. 리소스 48장은 원본과 **해시가 전부 일치**한다.

> 📌 **기획서를 새로 받으면 본문 전체를 옛 판과 diff할 것.** 화면과 이미지만 보면
> 문장 몇 줄이 조용히 늘어난 것을 놓친다. `word/document.xml`의 `<w:t>`만 뽑아 비교하면 몇 초다
> (⚠️ `<w:t[^>]*>`로 잡으면 **`<w:tblPr>`까지 매칭**돼 XML이 통째로 딸려 나온다 — `<w:t(?: [^>]*)?>`).

---

**① 14일 무응답 만료 — "만료는 거절이 아니다"**

가장 조심할 곳은 **어떤 상태로 만료시키는가**였다. `REJECTED`가 이미 있어서 그걸 쓰고 싶어지는데,
거절에는 **거절당한 쪽이 1일간 다시 신청할 수 없다**(V18)는 규칙이 딸려 있다.
그대로 쓰면 **내가 답을 안 했을 뿐인데 상대가 벌을 받는다.** `EXPIRED`를 새로 만들었다(**V24**).

같은 규칙인데 **두 도메인의 처리가 갈렸다** — 표 구조가 다르기 때문이다.

| | 대화 신청 | 친구 신청 |
|---|---|---|
| 처리 | `status = 'EXPIRED'` | **행 삭제** |
| 이유 | 목록 조회가 전부 `PENDING`이라 상태만 바꿔도 사라진다. 이력이 남는다 | `pair_key`가 **UNIQUE**라 만료 행을 남기면 **그 사람에게 다시 신청할 수 없다** |

기준 시각은 **신청이 온 시각**이다. "회신하지 않은" 것이 조건이라 회신 시각으로는 잴 수 없다.
배치는 18:10(`app.scheduler.request-expiry-cron`), 기간은 `app.chat.request-expire-days` /
`app.friend.request-expire-days`(둘 다 14). 수동 실행은 `POST /internal/scheduler/expire-requests`.

**② 신고·차단이 신청을 남겨 두고 있었다**

`ModerationService.severTies()`가 손대는 것이 **친구 관계와 대화방뿐**이었다.
그래서 **차단한 사람의 대화 신청 카드가 [받은 신청]에 그대로 남았다** — 차단해 놓고 그 얼굴을
계속 보게 되니 차단한 의미가 없다. 두 사람 사이의 `PENDING`을 **양방향으로 `BLOCKED`** 처리한다
(내가 보낸 것도 함께 닫힌다). 클라도 `receivedRequestsProvider`를 다시 읽게 했다 —
서버에서 지워졌는데 목록만 낡으면 **눌러도 열리지 않는 카드**가 된다.

**③ 🚨 진짜 구멍은 달빛가든에 있었다 — 차단해도 상대 화면에서 안 사라졌다**

"A가 B를 차단하면 B의 포스트 목록에서도 A가 사라져야 한다"를 확인하러 갔다가 찾았다.
후보 산정 질의(`selectFeedCandidates`)는 차단을 **양방향으로 잘 걸러 내고 있었다.**
문제는 그다음이다 —

> 순서는 **가든에 들어올 때 한 번** 정해지고 세션 동안 유지된다(FeedSessionStore).
> 그 뒤의 스크롤은 전부 **`selectCandidatesByIds`** 로 한 페이지씩 채우는데,
> **이쪽에는 아무 조건도 없었다.**

옛 주석은 *"조건은 순서를 산정할 때 이미 걸렀으므로 여기서는 id로만 뽑는다 —
**그 사이 차단이 생겨도 한 세션이면 지나간다**"* 였다. 실수가 아니라 **의식적으로 넘긴 것**이다.
하지만 차단은 "잠시 뒤에 반영되면 되는 일"이 아니다. 두 질의에 **같은 조건**을 넣었다
(차단·신고 양방향 + `status='ACTIVE'`). 읽어 오지 못한 id는 호출부가 조용히 건너뛰므로 그냥 사라진다.

**되돌려서 실패하는 것까지 확인했다.** 고친 코드로 통과하는 것만으로는 원래도 통과했을지 모른다 —
매퍼만 `git stash`로 되돌리고 서버를 다시 띄우니 **차단한 사람이 2페이지에 그대로 나왔다.**
그 뒤 복구하고 다시 통과시켰다.

**④ [포스트 정보]도 막았다.** 목록에서만 빼면 **낡은 목록·이미 떠 있는 화면**이 상세로 들어오는
통로가 된다. `TARGET_BLOCKED_OR_REPORTED`(409)로 막았다 — 선언만 되어 있고 아무도 던지지 않던
오류 코드였다. 누가 먼저 차단했는지는 알려 주지 않는다(신고 사실을 상대에게 알리지 않는 정책).

**⑤ 검증** — 로컬 서버 + 실제 DB로 22건. **스크립트를 저장소에 넣었다**(`tools/verify/`) —
`verify_moderation.py`(22건) + `verify_feed_block_page2.py`(캐시된 순서 회귀).

| 무엇 | 결과 |
|---|---|
| 15일·40일 지난 대화 신청 → `EXPIRED` / 13일짜리는 그대로 | ✅ |
| 이미 답한(ACCEPTED) 신청은 건드리지 않는다 | ✅ |
| **만료된 뒤 재신청이 막히지 않는다**(거절로 새지 않았는가) | ✅ |
| 20일 지난 친구 신청 → 행 삭제 / 3일짜리는 남음 / **성립된 친구(90일)는 무사** | ✅ |
| 차단 시 A→B·B→A 신청이 **둘 다** BLOCKED, 무관한 C→B는 PENDING | ✅ |
| 신고(report)도 같은 부수효과 | ✅ |
| 차단당한 B가 A의 [포스트 정보]를 못 연다(409) / 무관한 C는 200 | ✅ |
| **순서가 정해진 뒤 차단해도 2페이지에서 사라진다** (되돌리면 실패하는 것도 확인) | ✅ |

⚠️ 첫 배치 실행에서 예상 2건이 아니라 **5건**이 나왔다 — 개발 DB에 있던 **다른 계정의 35일 된
신청 3건**이 함께 정리된 것으로, 코드가 아니라 **내 검증 코드가 틀렸다**(전역 배치를 내 계정
기준으로 셌다). 배치 결과 수를 `==`로 단정하지 말 것(함정 #61).

**곁들여 정리한 낡은 문서 세 줄** — 01의 *"음성 무료 5회 제한은 아직 없다"*(⑦단계에서 구현됨),
01·02의 *"친구 방은 24시간 예외 · 메시지 1년 · 최대 친구 20/30"*(전부 폐지·통일됨),
`SchedulerService`의 *"17:00 개방 ~ 06:00 종료"* 클래스 주석.

**파일**: `V24__chat_request_expired.sql` · `SchedulerService`/`ScheduledJobs`/`SchedulerMapper(.xml)`/
`SchedulerDevController` · `ChatMapper(.xml)` · `ModerationService` · `GardenMapper.xml` ·
`PostInfoService` · `application.yml` · `moderation_provider.dart` · ARB 2벌 · 문서 01·02·04·07·09


### 2026-09-06(3) — 대화방 종료 규칙 (막힌 것 **B** 해소, 마이그레이션 없음)

**오래 막혀 있던 B에 기획 답이 왔다.** 규칙 자체는 한 줄이다 —
*"방 안에 채팅 로그가 하나도 남지 않으면 그 방은 사라진다."*
메시지가 30일 뒤 지워지므로 결국 **30일 무대화면 종료**다.

받은 답 다섯 줄:

| # | 기획 답변 | 반영 |
|---|---|---|
| 1 | 마지막 메시지 시각(없으면 **방 생성 시각**)이 보관 기간보다 오래되면 삭제 | `selectRoomsIdleSince` |
| 2 | **친구 방이라는 개념은 없다.** 친구와의 방도 때가 되면 사라지고, 필요하면 새로 만든다 | `ensureFriendRoom()` 신설 |
| 3 | 친구 방도 **똑같이 30일** | `retention-days-friend`(365) **제거** |
| 4 | 삭제는 **`ENDED`** 로 처리 | row 삭제 아님 |
| 5 | 무료 번역 자리는 **돌아오지 않는다** (평생 5개) | 세는 방식 교정 |

**① "로그가 없으면"을 그대로 구현하면 방이 태어나자마자 죽는다**

`COUNT(*) = 0`은 갓 만든 방과 로그가 다 지워진 방을 **구분하지 못한다**.
기획이 *"제일 처음 만들어질 때는 예외"* 라고 덧붙인 건 예외가 필요해서가 아니라
**기준이 틀렸다는 신호**였다 — `마지막 활동 시각(없으면 생성 시각)`으로 바꾸니
예외가 규칙 안으로 들어갔다(함정 #54).

```xml
COALESCE((SELECT MAX(m.created_at) FROM chat_messages m WHERE m.room_id = r.id),
         r.created_at) < #{before}
```

**② 친구 방을 닫았더니 친구와 대화를 못 걸게 됐다**

방을 만드는 곳이 **친구 수락 시점 하나뿐**이었다. 한 번 닫히면 친구 목록의
`roomId`가 영영 `null`이라 [대화하기]가 **아무 반응도 없다**(#40과 같은 조용한 죽음).
`ChatService.ensureFriendRoom()` + `POST /chat/rooms:with/{targetUserId}`를 새로 두고
[포스트 정보]의 [대화하기]가 부르게 했다. **친구가 아니면 만들지 않는다** —
모르는 사이의 방까지 열어 주면 대화 신청 절차와 루나 비용을 통째로 건너뛴다(함정 #55).

**③ 무료 번역 자리가 이미 풀리고 있었다**

`countActiveTranslateRooms`가 `status='ACTIVE'`로 세고 있었다. 방에 수명이 없을 땐
티가 안 났지만, 이번 규칙이 들어가는 순간 **방이 닫힐 때마다 자리가 돌아와**
평생 5개가 무의미해진다. 방 상태를 보지 않고 **켜 둔 이력의 수**를 센다 —
그래서 `translate_rooms` 행은 지우지 않는다(함정 #56).

덤으로 *"오늘의 무료 번역"* 이라는 낡은 문구도 걷어냈다(서버 메시지 + ARB 두 벌).
채팅 쿼터는 하루가 아니라 평생이다.

**④ 확인: 방 4개를 만들어 배치를 수동으로 돌렸다**

`POST /internal/scheduler/purge-messages` → `{"deleted":1,"closedRooms":2}`

| 방 | 상황 | 기대 | 결과 |
|---|---|---|---|
| 갓 만든 방 | 메시지 0건 | 살아 있음 | ACTIVE ✅ |
| 40일 무대화 | 마지막 메시지 40일 전 | 종료 | ENDED ✅ |
| 친구 방(40일) | FRIEND, 40일 전 | 종료 | ENDED ✅ |
| 100일 된 방 | 어제 대화함 | 살아 있음 | ACTIVE ✅ |

이어서 친구 방 재생성(`roomId: null` → 호출 → 새 방 등장)과
번역 쿼터(mock 공급자로 켬 — 이미 열어 둔 방은 ENDED여도 계속 되고,
새 방은 평생 5자리에서 막힘)까지 확인했다.

⚠️ **배치는 "메시지 삭제 → 방 종료" 순서로 불러야 한다.** 반대로 부르면
그 날 지워질 메시지가 아직 남아 있어 방이 안 닫힌다. 수동 확인용 엔드포인트도
**실제 잡과 같은 순서**로 묶어 뒀다.

**파일**: `SchedulerService` · `SchedulerMapper(.xml)` · `MessageRetentionPurger` ·
`ChatService`/`ChatController`/`ChatMapper(.xml)` · `TranslateAccessService` ·
`application.yml` · `chat_api.dart` · `post_info_screen.dart` · ARB 2벌

### 2026-09-06(2) — Plan_4 리소스 적용: 포스트·달빛가든 화면 전면 교체

**기획서가 `수정2`로 갱신되고 시안 리소스 46장이 왔다**(`D:\Plan_Chat\Plan_4`).
기획 본문 차이는 **네 줄뿐**이지만 리소스는 화면을 통째로 바꾼다.

**① 좌표 표기가 바뀌었다 — 이게 제일 먼저 알아야 할 것**
Plan_3은 `X*Y` 단위 쌍(1단위 ≈ 28.4px)이었는데 **Plan_4는 1080 캔버스 픽셀값을 그대로** 적는다
(`47, 106`). 변환이 없다. 함정 #48 — 같은 폴더의 `*_참고용.png`가 **옛 표기**라 섞어 읽으면 어긋난다.
공용 도구를 `shared/widgets/design_canvas.dart`로 뺐다(`DesignCanvas` + `ArtImage`).

**② 기획 본문 변경 4건** (Plan_3 전문 대조로 확인)

| 변경 | 처리 |
|---|---|
| `[메인]` → **`[TOP]`** | ARB 문구 교체 + 그림 두 벌(선택/비선택) |
| **삭제 확인 팝업** *"이 사진을 삭제할까요?"* | `ConfirmDialog` 신설(공용) |
| **공유 확인 팝업** *"예쁘게 완성된 포스트를 공유해 볼까요?"* | 같은 위젯 재사용 |
| 무료 번역 소진 안내 | **이미 있었다**(`translateCommentExhausted`) — 문구까지 기획서와 일치 |

> ⚠️ 공유 팝업 문구가 **본문과 시안 이미지가 다르다.** 본문은 *"예쁘게 완성된 포스트를
> 공유해 볼까요?"*, 시안 그림은 *"완성된 포스트를 공유할까요?"* — **본문을 따랐다.**

**③ 리소스 46장 적용**
- **하단 주메뉴가 이미지로 왔다** — 탭 5개 × (아이콘+글자) × (색상/흰색) 20장 + 외곽선.
  `Icons.*`와 `Text`가 전부 빠졌다. **라벨이 ARB가 아니라 그림 안에 있다**(UI 언어 두 번째 종류).
- **포스트**: 배경·타이틀·Prime·루나·앨범패스·부스트·TOP·PICK·삭제·공유·빈 상태 배경
- **달빛가든**: 배경·타이틀·필터 3칩·달빛 한마디·국기·PICK·취미·하트·말풍선·대화신청
- 공용(`common/`): Prime·루나·PICK — **두 화면의 상단이 같은 자리·같은 그림**이라 한곳에 뒀다

**④ 필터 칩 구조가 바뀌었다.** 전에는 값마다 그림이 따로였는데(`filter_female`·`filter_20s`…)
Plan_4는 **라벨 한 장씩**(`성별`·`나이`·`국가`)만 온다. 고른 값은 그림의 글자 자리를 덮고
**폰트로 그린다** — 칩 안쪽이 불투명 검정이라 같은 색으로 덮으면 이어져 보인다.
값이 늘어도 그림을 새로 안 받는 구조다. 에뮬에서 `성별` → `여자` 전환 확인.

**⑤ 포스트 카드에서 이름·나이·지역이 빠졌다.** Plan_4 좌표 시안과 완성 화면 둘 다
그 자리에 `[TOP]`과 PICK만 둔다. 내 포스트 화면에서 내 이름을 다시 보여줄 이유가 없다 —
이름이 필요한 건 남을 보는 달빛가든 카드 쪽이다. 달빛가든 부제도 Plan_4 시안에 없어 뺐다
(두 줄로 접히며 Prime 버튼 뒤로 넘어가 실제로 깨져 보이기도 했다). ARB 키는 남겨 뒀다.

**⑥ 카드 외곽선은 그림을 받았지만 쓰지 않았다.**
`포스트 외곽선_일반/앨범패스` 두 장이 왔는데 열어 보니 **둘 다 얇은 선 하나**다
(일반=흰 선, 앨범패스=무지개 그러데이션 선). 질감이 없다. 카드 높이는 기기마다 달라
원본 비율과 어긋나므로 늘이면 **굵기와 곡률이 찌그러진다**(함정 #31, 한 번 겪은 것).
→ **코드로 그리되 시안의 색·곡률을 옮겼다**(`GradientRing` / `Border.all`, radius 30).

**🚨 리소스 결함 — 빈 상태 배경이 일본어판뿐이다.**
`배경_등록 사진 없을때.png`에 *"今日のポストを始めるには…"* 가 **구워져 있다.**
한국어로 앱을 켜도 이 안내만 일본어로 남는다. 처음엔 그 위에 ARB 문구를 얹었다가
**같은 말이 두 번 나와서** 걷어냈다 — 그림이 메시지를 갖고 있으면 글자를 또 그리면 안 된다.
`login_bg.jpg`와 같은 종류의 결함이고 **한국어판(또는 글자 없는 판)을 받아야 한다.**

**⑦ 눈대중으로는 못 맞춘다 — 실측으로 잡았다.**
"조금 다른 것 같다"는 지적이 세 번 있었고 매번 원인이 달랐다. 화면 픽셀과 PNG 알파 채널을
**직접 재서**(PowerShell + .NET `System.Drawing`) 찾았다. 재보지 않았으면 못 찾았을 것들이다.

| 증상 | 실측으로 드러난 원인 |
|---|---|
| 카드가 주메뉴보다 좁다 | 포스트만 `AppDimens.pagePad`(24 **논리**px)를 썼다. 시안은 23 **디자인**px = 8.8 논리 — **배율이 안 걸려** 양쪽 15px씩 더 들어갔다(함정 #49) |
| 배경 사진과 버튼 사이가 벌어진다 | 시안의 타이틀 `y=106`이 **상태바 높이와 거의 같은데**, SafeArea 안에서 또 더해 **두 번 밀렸다** |
| 카드 아래에 빈 공간이 남는다 | 시안 `cardTop`(475)을 뺐는데 위 여백이 줄어든 만큼 카드도 짧아졌다 → 실제로 쌓인 높이를 빼도록 |
| 촬영 버튼이 잘못된 줄에 있다 | 시안은 촬영이 **한 줄 위 가운데**(1838), 좋아요·공유가 아랫줄(≈2201) |
| 끝 라인 셋이 제각각 | 주메뉴는 `Center`로 가운데 정렬돼 밀렸고(시안은 좌우 여백이 다르다), 버튼줄은 배율 되계산에서 반올림돼 어긋났다 → 주메뉴는 본문 폭에 맞추고, 버튼줄은 **`Spacer`로 양 끝 고정** |
| 사진이 외곽선을 넘는다 | **두 프레임 PNG의 여백이 다르다**(일반 0 / 패스 6~8px) + 곡률이 24인데 30을 썼다(함정 #51) |
| 달빛가든 카드만 크기가 다르다 | 아래 여백이 갈라져 있었고(함정 #49), **머리글 높이를 타이틀로 계산**했는데 실제로는 Prime 버튼(83)이 정한다(함정 #50) |

**두 화면의 카드는 같은 크기여야 한다** — 시안에서 둘 다 `23, 475`에 1032×1797이다.
그래서 카드 위 높이 계산을 `DesignCanvas.aboveCard()` **한 함수로 합쳤다.**
값이 갈라지면 같은 카드인데 화면마다 달라진다. 실측으로 확인: 포스트 1034×1731 · 가든 1034×1733
(2px는 타이틀 크기 차이에서 오는 반올림).

**사진이 외곽선을 넘지 않게 하는 법** — 곡률만 맞추면 계산이 정확할 때만 맞다.
**사진을 선 두께의 70%만큼 안으로 밀어 넣으면** 기기 비율이 달라져도 구조적으로 못 나간다.
(마스크 방식은 채워진 모양이 필요한데, 받은 그림은 **선만** 있어 쓸 수 없다)

**해상도가 달라지면?** 가로는 전부 `화면폭/1080` 배율을 타므로 안전하다. 세로는 카드가 늘거나
줄고 프레임도 같이 눌리는데, **자르는 반경도 같은 비율의 타원**이라 함께 변형된다.
완전히 안 눌리게 하려면 카드 비율을 시안(1032:1797)으로 고정해야 하지만,
그러면 화면이 짧은 기기에서 위아래가 남는다 — 지금은 **화면을 채우는 쪽**을 택했다.

**겪은 함정 여덟**(#46~53). `Center`가 최대 높이까지 늘어나 **하단 내비가 화면 중앙에 뜬** 건
오류도 경고도 없이 나타나 원인을 찾는 데 가장 오래 걸렸다.

**검증**: `flutter analyze` 무경고 · `flutter test` 10건 · 에뮬(Pixel_10)에서 두 화면·필터 값 전환·
외곽선 두 종류·모서리 4배 확대까지 확인. Plan_4 원본과 프로젝트 에셋을 **해시로 대조**해
빠짐없이 들어왔고 미사용 에셋도 없음을 확인했다.

---

### 2026-09-06 — 부스트 최우선권(B3) 구현 + SPOTLIGHT_BOOST 정리 (**V23**)

**막혀 있던 A(=[12](12-plan3-diff.md) §6 B3)에 기획 답변이 왔다.** 문구부터 정정됐다 —
*"구매 즉시 3회 노출 우선권"* 이 아니라 **부스트를 "사용했을 때"** 작동한다.

**규칙**

| 항목 | 확정 |
|---|---|
| 어디에 작동하나 | **부스트 풀 안쪽 정렬**. 일반 풀과의 6:4 믹싱은 건드리지 않는다 — 부스트 사용자끼리의 문제다 |
| 세는 단위 | 🚨 **노출 횟수가 아니라 "본 사람 수"**. 한 사람에게 세 번 보여도 1 |
| 재사용 | **사용할 때마다 새로 붙는다**(활성 단위) |
| 소진 후 | 부스트 풀 아랫층으로 내려올 뿐, 남은 1시간의 부스트 혜택은 유지 |
| 우선권자끼리 | **평소 스코어 그대로**. 별도 규칙을 두지 않는다 |
| 차감 시점 | 서버가 **노출 목록을 만들어 클라에 보낼 때** |

**새 테이블을 만들지 않았다.** `feed_exposures`가 `(본 사람, 보여진 사람)`을 PK로 두고
**마지막 시각만 덮어쓰는** 구조라 한 사람당 정확히 한 행이다 — 그래서 **행 수가 곧 사람 수**가 된다.
"같은 사람이 여러 번 봐도 1회"라는 규칙이 이미 있는 자료구조와 정확히 맞아떨어졌다.

```sql
SELECT COUNT(*) FROM feed_exposures
 WHERE target_user_id = <부스터> AND exposed_at >= <가장 최근 활성의 started_at>
```
기준 시각을 **살아 있는 활성 중 MAX(started_at)** 으로 잡으면 "다시 쓰면 새로 붙는다"가 공짜로 따라온다.

**⚠️ N=3은 체감상 거의 즉시 사라진다 — 알고 넣은 것이다.**
서버는 **카드를 목록에 실어 보낸 것**까지만 안다. 받은 사람이 스크롤해서 실제로 봤는지는 모른다.
그걸 알려면 클라가 "화면에 보였다"를 따로 알려줘야 하고, 그러면 통신이 하나 늘고 스크롤 이벤트를
어디까지 믿을지도 정해야 한다. **기존 노출 집계·15분 제외와 같은 기준**을 쓰는 쪽을 택했다(기획 확인).
그래서 **가든에 들어온 사람 수만큼** 줄어든다 — 혜택으로 안 느껴지면
`app.garden.boost.priority-viewers`를 올리면 된다(재배포 불필요).

**검증 — 점수가 낮은 쪽이 앞서는지 봤다.** "순서가 그럴듯하다"로는 확인이 안 된다.
유나(방금 공유 = Recency 30)와 지우(4시간 전 = Recency 10)를 두고, **점수가 낮은 지우에게만**
우선권을 남겼다. 설정만 바꿔 두 번 돌린 결과:

| `priority-viewers` | 부스트 풀 순서 |
|---|---|
| 0 (끔) | 유나 → 지우 — **점수 순** |
| 2 (켬) | **지우 → 유나** — 뒤집힘 |

**함께 정리 — `SPOTLIGHT_BOOST`(V23).** Plan_3에서 폐지된 상품인데 코드·설정·문구에서만 지워지고
**DB enum에는 남아 있었다.** 스키마를 읽는 사람이 "아직 파는 상품"으로 오해하고,
잘못된 코드가 그 값을 넣어도 **DB가 막아 주지 못한다.** `boost_inventory`·`boost_activations`
두 컬럼을 `ENUM('POST_BOOST')`로 좁혔다. 다른 사장된 테이블·컬럼도 훑었으나 없었다
(옛 이름 참조는 전부 지난 마이그레이션 안이라 정상).

---

> **싱크 요약 ⑥ — Plan_4 리소스 + 막힌 것 A·B 해소 + 260906판 신규 규칙** (`b01c08a` → `fc6d28e`, 2026-09-06)
>
> Plan_3 반영이 끝난 뒤의 하루. **기획 답변이 두 번, 리소스가 한 번, 기획서가 두 번** 들어왔다.
> 이 구간의 성격은 *"막혀 있던 것이 풀리는"* 쪽이다 — 남아 있던 다섯 중 **둘이 해소**됐고,
> 갱신된 기획서에서 **새 규칙 둘**이 더 나왔다.
>
> | # | 한 일 | 서버 | 커밋 |
> |---|---|---|---|
> | 44 | **부스트 최우선권(A 해소)** — "구매 즉시"가 아니라 **사용했을 때**. 세는 단위는 **본 사람 수** · 폐지된 `SPOTLIGHT_BOOST`를 DB enum에서 제거 | **V23** | `8467701` |
> | 45 | **Plan_4 시안 전면 적용** — 포스트·달빛가든·**하단 주메뉴가 그림으로** 교체(46장) · 좌표 표기가 1080 픽셀값으로 바뀜 · `DesignCanvas` 신설 | — | `45a4686` |
> | 46 | 카드 크기·배치 실측 교정 3연속 — 배율 누락 · 머리글 높이 오산 · 외곽선 PNG 여백 차이 | — | `2cbe04c`, `44e5a97`, `13ddb18` |
> | 47 | **대화방 종료 규칙(B 해소)** — **30일 무대화면 `ENDED`**, 친구 방도 예외 없음 · `ensureFriendRoom()` 신설 | 없음 | `2b0cf0b` |
> | 48 | 옛 게이트 잔재 제거 — `close-match-rooms`·`SYSTEM_CLOSE` 삭제, 문서를 확정 규칙으로 | — | `6817a17`, `ec75a9c` |
> | 49 | **기획서 260906판의 6-1·6-2 반영** — 받은 신청 **14일 무응답 만료**(대화·친구) · 신고·차단이 **신청까지 양방향 정리** · 🚨 **차단이 상대 가든에서도 즉시 반영** · [포스트 정보] 상세 차단 | **V24** | `fc6d28e` |
> | 50 | **검증·기획서 도구를 저장소에 넣음**(`tools/`) — 예전엔 `scratchpad/`에 두고 커밋하지 않아 다른 기기에서 실물이 없었다 | — | `fc6d28e` 이후 |
>
> **이 구간에서 가장 값진 교훈 다섯**
>
> 1. 🚨 **기획서를 새로 받으면 본문 전체를 옛 판과 diff할 것.** 파일명이 `수정` → `수정2` →
>    `260906`으로 계속 바뀐다. 260906판에서 **아홉 줄**이 달라졌는데 화면 위주로 본 세션은
>    **네 줄로 기록**했고, 6-1·6-2에 조용히 늘어난 다섯 줄을 놓쳤다.
>    이제 도구가 있다 — `tools/spec/diff_docx_text.py`.
> 2. 🚨 **상태값을 재활용하기 전에 거기 붙어 있는 부수효과를 셀 것.** 신청 만료를 `REJECTED`로
>    두려다 멈췄다 — 거절에는 **1일 재신청 금지**가 딸려 있어, **답을 안 한 내가 아니라
>    상대가 벌을 받는다.** 이름이 비슷하다고 뜻이 같지 않다(`EXPIRED` 신설).
> 3. 🚨 **캐시해 둔 순서로 무언가를 그린다면, 그리는 시점에도 자격을 다시 볼 것.**
>    가든 순서는 진입 시 한 번 정해지는데 페이지를 채우는 질의에 차단 조건이 없어,
>    **차단당한 쪽 화면에 차단한 사람이 계속 나왔다.** 옛 주석은 *"한 세션이면 지나간다"* 며
>    의식적으로 넘긴 것이었다 — 차단은 잠시 뒤에 반영되면 되는 일이 아니다.
> 4. 🚨 **"갓 만든 것"과 "다 사라진 것"은 DB에서 같은 모습이다.** 방 종료를 `COUNT(*)=0`으로
>    짜면 **만들자마자 닫힌다.** 기획이 "처음엔 예외"라고 덧붙였다면 그건 예외가 필요한 게 아니라
>    **기준을 잘못 잡았다는 신호**다(마지막 활동 시각으로 바꾸니 예외가 규칙 안에 들어갔다).
> 5. 📌 **눈대중으로 시안을 맞추려 하지 말 것.** "조금 다른 것 같다"가 세 번 나왔고 매번 원인이
>    달랐다(배율 누락 · 줄 높이 오산 · PNG 여백 차이). 화면 픽셀과 알파를 **직접 재면** 몇 분이다.
>
> **⚠️ 다른 기기에서 받을 때**: `git pull` 후 **서버를 한 번 띄워 V24까지 적용**하고
> `flutter pub get` → `flutter gen-l10n`. `assets/`가 크게 늘었으니 **완전 재빌드**할 것.
> 오래된 개발 데이터는 배치 한 번에 정리된다 — **30일 무대화 방은 `ENDED`, 14일 무응답 신청은 만료**.
> 검증은 `tools/verify/`([tools/README](../tools/README.md)), 기획서 비교는 `tools/spec/`.

> **싱크 요약 ⑤ — Plan_3 전량 반영 (①~⑦단계 + 화면 31장 대조)** (`a718c7f` → `b01c08a`, 2026-08-29~30)
>
> 기획서가 v3(Plan_3)로 바뀌면서 **야간 게이트가 폐지되고 영업일 경계가 KST 18시**가 됐다.
> 그 파장이 앱 전체에 미쳤고, 중간에 *"화면이 기획서와 다르다"* 는 지적이 나와
> **기획서 이미지 31장을 전부 대조**하는 작업(⑥-B)이 추가됐다.
>
> | # | 한 일 | 서버 | 커밋 |
> |---|---|---|---|
> | 31 | **Plan_3 전량 분석**(12 신설) + 확인 항목 15건 → 14건 확정 | — | `47175cd`~`7995a71` |
> | 32 | **① 게이트 폐지 + 영업일 KST 18시** · [보낸 신청] 탭·스포트라이트 제거 | **V10** | `b8c0ab4`, `6bbcf47` |
> | 33 | **② 포스트 메인 사진** — `posts.main_photo_id` | **V11** | `90f4088` |
> | 34 | **③ 가든 열람 제한 + 노출 알고리즘** — 무료는 메인 1장만(서버가 자른다) · Online+Recency+Engage · 부스트 **별도 풀 6:4 믹싱** · 순서는 진입 시 1회 산정 | **V12** | `91433fa` |
> | 35 | **④ 댓글 개편** — 3단계 · 이미지 1장 · 50자 | **V13** | `847f5d5` |
> | 36 | **⑤ 달빛 한마디**(신규 도메인, 화면 4개) — 댓글은 ④ 구조를 **그대로 재사용** | **V14** | `6509f25` |
> | 37 | 답글 자격 정정 — *"답글은 **부모를 쓴 사람의 상대**만 단다"* | — | `c1c611b` |
> | 38 | 사진 탭 → 원본 팝업(댓글·글 모두) · 가든 카드 **탭=사진 뷰어 / 스와이프=사람** | — | `213df8e`, `e6dfa1c` |
> | 39 | 포스트 화면을 시안(3-1)에 맞춤 · 좋아요 **하루 한 번** | **V15** | `7d2a952`, `648a3d3` |
> | 40 | **화면 감사(13 신설)** — 기획서 이미지 31장 대 실제 화면 | — | `337f14a` |
> | 41 | **⑥ [포스트 정보] 공통 화면** + 대화방·친구 개편 · 친구 신청 한마디 · 거절 1일 차단 · 마지막 접속 | **V16~V18** | `1d0795e` |
> | 42 | **⑥-B 남은 화면 맞춤** — 프로필 · 채팅창 · [프로필 보기] 신설 · 대화 신청 팝업 개편 · 친구 신청 팝업 2종 · **31장 전량 대조 완료** | **V19** | `a54f45d` |
> | 43 | **⑦ BM·쿼터 마무리** — 번역 쿼터 재정의 · 음성 평생 5회 · 프라임 신청 우선 노출 · 꾸미기 외곽선 · 이모지 | **V20~V22** | `b01c08a` |
>
> **이 구간에서 가장 값진 교훈 넷**
>
> 1. 🚨 **기능이 맞다고 화면이 맞는 게 아니다.** ②단계에서 포스트 *기능*만 보고 시안을
>    대조하지 않아 화면이 한참 어긋난 채 남아 있었다. 사용자가 짚어 줘서 알았다.
>    **단계 완료 기준에 "기획서 이미지와 대조했는가"를 넣지 않으면 이렇게 빠진다.**
> 2. 🚨 **값이 아니라 "무엇을 세는가"를 먼저 볼 것.** 무료 번역이 기획서와 달랐는데
>    숫자만 다른 게 아니었다 — "댓글창 **5회 호출**" vs "번역 **건수** 2",
>    "대화방 **5개**" vs "하루 **상대 수** 2". `2→5`만 고쳤다면 여전히 틀렸다.
> 3. 🚨 **화면이 숫자를 말해야 하면 서버가 그 숫자를 줘야 한다.** `대화 신청 (무료 2회)`를
>    적으려면 남은 횟수를 알아야 하는데 통로가 없으면 개발자는 코드에 숫자를 굳힌다.
> 4. 🚨 **화면 상태를 목록에서 들고 오지 말 것.** 목록은 낡는다 — 이미 수락한 신청에
>    [수락]이 다시 뜬다. 상세 화면은 들어올 때 서버에 묻고, **버튼도 그 답이 정한다**.
>
> **⚠️ 다른 기기에서 받을 때**: `git pull` 후 **서버를 한 번 띄워 V22까지 적용**하고
> `flutter gen-l10n`을 돌린다. 18시가 지나면 가든이 비는 게 정상이다(오늘 공유한 사람이 없어서).
> 번역 흐름을 보려면 `./gradlew bootRun --args='--app.translate.provider=mock'`(⚠️ 운영 금지).

> **싱크 요약 ④ — 달빛가든 시안 적용 + 갱신 방식 + 사진 UX** (`5dbb1b0` → `57549b2`, 2026-08-08)
> 기획이 준 **1080×2640 시안**을 화면에 실제로 앉힌 구간. 리소스를 붙이는 김에
> 피드가 비는 문제, 클라가 언제 다시 읽을지, 사진 버튼이 왜 안 눌리는지까지 같이 정리했다.
>
> | # | 한 일 | 서버 | 커밋 |
> |---|---|---|---|
> | 23 | **기획 답변 반영** — 한·일 **동시 오픈** 확정, 배경 원본 **1080×2640(세로)** | — | `5dbb1b0`~`71e9c2e` |
> | 24 | **달빛가든 시안 리소스(Plan_3) 적용** — 좌표계 해독(1단위 ≈ 28.4px), `GardenArt`/`ArtImage` 도입 | — | `1e62592` |
> | 25 | **스킵 복귀 정책** — 볼 게 떨어지면 스킵한 포스트를 다시 보여준다 | 변경 | `33f3c07` |
> | 26 | **갱신 감지로 스킵 해제** — 상대가 사진·프로필을 고치면 다시 노출 | **V8** | `8a1af32` |
> | 27 | **"낡았으면 다시 읽기"(기본 1분)** — `Freshness`/`RefreshOnVisible`, **앱 전반 공통 방식** | — | `11f4d1c` |
> | 28 | **필터 전 상태 이미지화** + 카드 외곽선 모서리 수정 | — | `aae7437`~`954a51c` |
> | 29 | **배경을 상태바까지 + 카드 폭을 하단 내비와 일치** | — | `5d6e233` |
> | 30 | **필터는 항상 하나 선택**(토글 → 직접 선택), 네 칩이 **한 줄에 딱** | — | `a964434`, `cfdd2e2` |
> | 31 | **촬영 버튼이 막힌 이유를 알려준다** — `canAddPhoto` bool → `addPhotoBlockedReason` 코드 | — | `6692c23` |
> | 32 | **시스템 바를 앱 다크 배경에 맞춘다**(안드로이드 15+ edge-to-edge) | — | `47cb751` |
> | 33 | **사진 선택 시트(앨범·촬영·제거)** + **프로필 사진 등록 경로 신설** + AuthedImage 수정 | — | `478e339` |
> | 34 | **V8 적용 확인 + 시안 실물 검증**, 그러다 발견한 **잘못된 요청 400·404**(전에는 500) | 변경 | `57549b2` |
>
> **이 구간에서 굳힌 원칙**
> - **UI의 언어는 두 종류다** — 폰트(ARB)와 **이미지(글자가 구워진 것)**. 이미지 속 한글은
>   "덜 옮긴 것"이 아니라 **의도된 상태**이고, 일본어판은 **일본어가 박힌 이미지를 따로** 받는다.
>   `GardenArt` 주석에 못박아 뒀다. 폰트로 대체하려 들지 말 것.
> - **막힌 버튼은 죽이지 말고 이유를 말한다.** 촬영 버튼이 조용히 안 눌려서 "고장"으로 보였다.
>   서버 `ErrorCode`와 **같은 이름의 코드**를 클라가 만들어 ARB 문구를 그대로 재사용한다 —
>   문구가 한곳에서 관리되고 일본어도 자동으로 따라온다. 시트의 앨범 줄도 같은 이유로 숨기지 않고 죽인다.
> - **얇은 선·단순 도형은 이미지로 받지 않는다.** 크기·비율이 기기마다 달라 래스터는 찌그러지고 번진다.
>   글자·질감이 있는 것만 그림으로(함정 #31).
> - **클라 갱신은 "낡았으면 다시 읽기".** 화면에 들어올 때마다 부르지도, 안 부르지도 않는다.
>   마지막으로 읽은 지 **1분**이 지났으면 읽는다 — 탭 재진입·앱 복귀에 걸린다.
>   **달빛가든만이 아니라 앱 전반의 방식**이다(소켓 화면 제외).
> - **서버 검사가 있어야 규칙이다.** 프로필은 게이트가 **없어서**(24시간) 사진을 언제든 바꿀 수 있다 —
>   화면이 아니라 `ProfileService`에 검사가 없다는 사실이 근거다(함정 #18의 반대 방향 확인).
>
> **⚠️ 다른 기기에서 받을 때**
> - **서버를 한 번 띄워 V8을 적용**해야 한다(`posts.content_updated_at`, `feed_skips` UPSERT).
> - ARB를 건드렸으므로 `flutter gen-l10n` 필요(함정 #28).
> - `pubspec.yaml`에 `assets/images/garden/`이 추가됐다 → `flutter pub get` 후 **완전 재빌드**(함정 #30).
> - **폰에서 볼 거면** 함정 #29의 `--dart-define`을 빼먹지 말 것.

> **싱크 요약 ③ — 다국어 전량 + 번역 BM 구멍 차단** (`60a48c6` → `23f3195`)
> 앱을 **한↔일 두 언어로 세운** 구간. 화면 문구부터 오류 문구까지 전부 ARB로 옮기고,
> 말만 있고 실체가 없던 번역 패스에 실제 혜택을 붙였다.
>
> **①단계 — 화면 전량 ARB 이전** (`60a48c6` → `d86e255`, 다른 기기 작업)
>
> | # | 한 일 | 커밋 |
> |---|---|---|
> | 15 | **l10n 뼈대 + 첫 슬라이스**(로그인·닉네임) — `l10n.yaml`, 원문=한국어, `L10n` 클래스 | `60a48c6`~`9c1a052` |
> | 16 | **화면 전량 6슬라이스**(홈·가든·대화방·친구/프로필·상점·팝업/탭) + `ProfileCatalog` 관심사 37종·지역 20곳 | `a3d2a41`~`4e13156` |
> | 17 | **회귀 테스트**(번역 누락·placeholder·카탈로그) + ②단계 착수점 정리 | `f2b108a`~`03b647b` |
>
> **②단계 — 오류 문구 + 번역 쿼터** (`048c1a5` → `23f3195`, 이 기기 작업)
>
> | # | 한 일 | 서버 | 커밋 |
> |---|---|---|---|
> | 18 | **서버 `ErrorCode` 세분화** — `VALIDATION_FAILED` 하나에 36곳이 뭉쳐 클라가 분기할 수 없었다. 62개 호출부에 `도메인_상황` 코드 부여 | 변경 | `048c1a5` |
> | 19 | **클라 오류 매핑 배관** — 프로바이더 7개 `Future<String?>`→`Future<ApiException?>`, 화면 25곳 | — | `2252841` |
> | 20 | **오류 문구 한·일 이전** — ARB `error*` 61키, 클라 자체 오류 5종 포함 | — | `2b14f6a` |
> | 21 | **서버 enum ↔ 클라 매핑 정합성 테스트** | — | `ca37824` |
> | 22 | **번역 무료 쿼터·패스 판정** — 댓글 2회/채팅 2명/프로필 무료, 패스·프라임 무제한 | **V7** | `23f3195` |
>
> **이 구간에서 굳힌 원칙**
> - **문구는 ARB 한곳에만.** 모델·enum(`StoreKind`·`ReportReason`·`ProfileCatalog`·`MainBottomNav`)에 박혀 있던
>   문구까지 전부 빼내 `L10n`을 인자로 받게 했다. **서버에 저장되는 건 전부 코드**라 기존 데이터는 영향이 없다.
> - **서버는 코드를, 클라는 문구를.** 서버 `message`(한국어)는 지우지 않고 **운영 로그 + 미매핑 폴백**으로 남겼다.
>   덕분에 서버에 코드가 새로 생겨도 앱이 깨지지 않는다 — 전부 한 번에 옮기지 않아도 되는 게 이 구조의 핵심이다.
> - **한 호출부가 두 문장을 내면 예외를 나눈다.** 사용자에게 다른 이야기면 코드도 달라야 번역이 가능하다(삼항 2곳 분리).
> - **숫자는 `field`로, 문장은 ARB가 조립.** `"친구는 최대 " + n + "명까지예요."` 같은 이어붙이기는
>   일본어(`友だちは最大N人までです。`)에서 어순이 달라 성립하지 않는다. ①단계의 placeholder 원칙과 같은 이유다.
> - **막기 전에 알려준다.** 번역 응답에 `remaining`을 실은 이유 — 다 쓴 뒤에 막고 안내하면 이미 늦다.
> - **못 세는 건 표를 만든다.** 채팅 번역 "2명"은 카운터로 셀 수 없어 상대를 행으로 남겼다(V7).
>
> **결과**: `app_ko.arb`/`app_ja.arb` 각 **441키**(화면 378 + 오류 61 + 번역 2). 기기 언어를 따르고
> 미지원 언어는 한국어 폴백. 에뮬 `ja-JP`에서 화면·오류 문구 모두 일본어 실확인.
>
> **두 작업이 이어져 있다**: 22에서 `ErrorCode` 2종을 추가하자 **21의 테스트가 곧바로 실패**했다.
> ARB·매핑을 채워야 통과한다 — 서버·클라가 어긋나는 걸 막는 장치가 실제로 작동한 사례다.
>
> **⚠️ 다른 기기에서 받을 때**: `git pull` 후 **서버를 한 번 띄워 V7을 적용**해야 한다(`daily_translate_targets`).
> ARB를 건드렸으므로 `flutter gen-l10n`도 필요하다(함정 #28). 자세한 절차는 §2-2.

### 2026-08-30(9) — **Plan_3 ⑦단계: BM·쿼터 마무리** (V20~V22)

마지막 단계. 새 화면이 아니라 **숫자와 권리**를 기획서와 맞추는 일이었다.

**🚨 무료 번역 쿼터 — 값도 단위도 달랐다** (V20)

기획서 원문을 다시 읽고서야 드러났다.

| 자리 | 기획서 | ⑦ 전 |
|---|---|---|
| 댓글창 | *"댓글창 **5회 호출**까지 무료"* | `free-comments-per-day: 2` = 번역 **건수** |
| 대화방 | *"**5개까지** 무료. **대화방 삭제 전까지** 계속"* | `free-chat-targets-per-day: 2` = 하루 **상대 수** |

- 댓글은 **창을 열 때** 한 자리를 쓴다. 그 안의 댓글은 몇 개든 번역된다 —
  요청마다 세면 **댓글이 열 개인 창 하나가 무료 다섯 자리를 다 먹는다**
- 대화방은 날짜가 아니라 **동시에 열어 둔 방의 수**다. `daily_translate_targets`는
  (user, 영업일, 상대)라 "삭제 전까지"를 표현할 수 없어 `translate_rooms`로 갈았다.
  개수는 행 수가 아니라 **살아 있는 방**을 센다 — 방이 끝나면 자리가 빈다
- 🚨 **공급자가 없으면 자리를 쓰지 않는다.** `provider: none`이면 번역해도 원문이
  그대로다 — 그 상태로 쿼터만 깎으면 사용자는 아무것도 못 받고 무료 횟수만 잃는다

**음성 메시지 — 평생 5회** (V21)

기획서: *"계정별 5회 무료. **초기화 되지 않음.**"* `daily_usage`로는 매일 되살아나므로
`lifetime_usage`를 새로 뒀다. ⚠️ **어떤 배치도 이 표를 지우지 않는다.**

**프라임 대화 신청 우선 노출** (V22)

*"받은 신청 목록에 1일간 최상단. 그 이후는 무료 사용자와 동일."*
`chat_requests.priority_until`에 **신청한 그때** 찍는다 — "지금 프라임인가"를 보면
구독이 끝나는 순간 옛 신청들이 한꺼번에 아래로 떨어진다.

**포스트 꾸미기 외곽선**

앨범 패스·프라임을 가진 사람의 포스트에 무지개빛 테두리(기획 화면 26·29).
**올린 사람**이 산 혜택이라 피드가 카드마다 판정해야 하는데, 한 명씩 물으면 한 페이지에
열 번 질의가 나간다 → `EntitlementService.userIdsWith()`로 한 번에 읽는다.
Flutter의 `Border`는 단색만 받아 `GradientRing`(CustomPaint)을 만들었다.

**BM 문구의 숫자를 서버에서**

`passAlbumBenefit1`이 *"포스트 사진 최대 **9장**까지 등록"*, 설명이 *"기본 **2장**에서"* 라고
**ARB에 굳어 있었다.** 카탈로그에 `maxPhotosFree`/`maxPhotosPass`를 실어 조립하게 했다.

**이모지 · GIF**

- 이모지: 기획서는 *"스마트폰 내장 기본 이미지 패널 호출"* 이라 했지만 **Flutter에서
  시스템 키보드의 이모지 탭만 따로 열 수는 없다.** 자주 쓰는 것만 담은 시트를 코드로 그렸다
  (전체를 나열하면 이 시트가 곧 키보드가 된다). 이모지는 **글자**라 텍스트로 그대로 나간다
- GIF: **넣지 않았다.** 검색 API 키가 없고, 기획서가 *"문제 있을 경우 **해당 기능 삭제**"*
  라고 이미 허락해 두었다. 자리만 비워 두면 눌러도 아무 일이 없는 버튼이 남는다

**개발용 mock 번역기**

쿼터는 **번역이 실제로 되는 상태에서만** 동작하도록 해 두었기 때문에, 공급자가 없으면
흐름을 확인할 방법이 없었다. `--app.translate.provider=mock`으로 띄우면 `〔ja〕원문`처럼
표시만 붙는다. ⚠️ 운영에서는 절대 켜지 말 것.

**곁다리로 잡은 버그** 🐛

`PostMapper.selectLikes`가 `SELECT COALESCE(likes, 0) FROM post_stats`였다.
COALESCE가 **안쪽**에 있어 컬럼 NULL만 막고, **행이 아예 없으면** 0행 → null → int로 받다가
`BindingException`. 통계 행은 첫 노출 때 생기므로 **공유 직후에는 늘 없는 상태**다 —
18시가 지나 새 영업일에 들어가자마자 포스트 화면이 통째로 실패했다.
`SELECT COALESCE((SELECT ...), 0)`로 고쳤다(같은 실수를 다른 두 곳에서도 확인 — 그쪽은 옳았다).

**얻은 것**

- 🚨 **값이 아니라 "무엇을 세는가"를 먼저 볼 것.** `2 → 5`만 고쳤다면 여전히 틀렸다.
  기획서의 "5회 호출"과 "5개 방"은 **단위가 서로 다르고** 둘 다 우리 구현과 달랐다.
- 🚨 **못 주는 것은 받지도 말 것.** 번역이 안 되는데 쿼터를 깎으면 사용자는 잃기만 한다.
  기능이 준비되지 않았을 때 **아무것도 소모하지 않는 것**이 옳은 기본값이다.
- **기획서가 허락한 삭제는 삭제해도 된다.** GIF는 *"문제 있을 경우 삭제"* 라고 적혀 있었다 —
  키 없이 죽은 버튼을 남기는 것보다 낫다.

**검증**: `verify_quota.py`(단위·공급자 없을 때 미소모·카탈로그 장수) ·
`verify_quota2.py`(호출 5회 소진 · 프로필 무료 · 프라임 최상단) 통과.
에뮬 5554에서 꾸미기 외곽선 · `[★ 번역|1일 15시간]`(댓글창·채팅창) · 이모지 시트 확인.

**⚠️ 다른 기기에서 받을 때**: `git pull` 후 **서버를 한 번 띄워 V22까지 적용**.
`daily_translate_targets`가 사라지고 `translate_rooms`·`lifetime_usage`가 생긴다.
프라임 플랜에 `TRANSLATE_PASS`가 들어가 **다음 구독부터** 번역 패스 권리를 함께 받는다.

### 2026-08-30(8) — **⑥-B: 남은 화면을 시안과 맞춤** (V19)

화면 감사(docs/13) 4~6번. **새 도메인이 아니라 순수 화면 작업**이었지만,
대조하는 과정에서 **동작하지 않던 것**과 **사실과 다른 문구** 몇 개가 함께 드러났다.

**프로필(img18)**

- 이름 줄에 `🟢 접속 중` — 내 화면이라 늘 접속 중이다. 프레즌스에 묻지 않는다
  (내 하트비트를 내가 확인하는 꼴이고, 소켓이 잠깐 끊긴 순간 "오프라인"이 떠 버린다)
- 카드 버튼을 연필 → **`+`**
- 🚨 **Prime 배너의 혜택 넷이 통째로 틀렸었다.** 매칭 부스트·무료 업로드·방문자 확인·광고 제거
  → **앨범 패스 / 포스트 부스트 / 대화 신청 무제한 / 자동 번역 무제한**.
  매칭 부스트는 Plan_3에서 사라졌고 나머지 셋은 **기획서 어디에도 없는 문구**였다.
  숫자(30일·10매)는 카탈로그가 준 값으로 조립한다

**채팅창(img11)**

- 상단 바를 시안대로: 이름 나이 국기를 **한 줄**로, `[⭐ 번역|N일]` 칩, ⋯ 순서
- 시스템 줄 아이콘을 자물쇠 → **달**(보안 안내가 아니라 매칭 인사다)
- **날짜 구분선**(`오늘`/`어제`/날짜)
- 🚨 **[프로필 보기]가 눌러도 아무 일도 하지 않았다** — 메뉴 항목만 있고 핸들러가 없었다.
  img12의 풀스크린([프로필 보기])을 만들어 연결했다

**대화 신청(img09) — 팝업을 통째로 다시 만들었다**

시안의 팝업은 상대 사진·지역·접속을 보여 주고, 버튼에 `대화 신청 (무료 2회)`라고
**남은 횟수**를 적고, 안내 상자에 "처음 10회 무료 · 이후 5 루나 · Prime 무제한"을 말한다.

- 🚨 이 값을 화면이 알 방법이 없었다 → **`GET /chat-requests/quota`** 를 새로 냈다.
  없으면 화면이 **숫자를 지어내거나** 아무 말도 못 한다
- 한마디 **100자 → 200자**(V19). 힌트 문구에 박혀 있던 "최대 100자"도 걷어냈다 —
  한도는 서버가 정하고 카운터가 이미 보여 준다
- 보낸 뒤 스낵바 → **안내 팝업**(img09 우측). 알려 줄 것이 결과가 아니라
  **다음 할 일**이기 때문이다("수락 여부는 대화방 > 받은 신청에서")

**친구 신청 팝업(img13)** — 신청/받은 신청 두 가지. 대화방 목록의 관계 버튼이
곧바로 보내지 않고 이 팝업을 거친다. 팝업에 넣을 사진·지역·접속을 다시 물으므로,
목록이 낡아 이미 수락된 신청에 [친구 수락]이 떠 있었더라도 여기서 드러난다.

**BM(img26~30)** — 구조는 맞았다. 다만

- 🚨 **프라임에 "자동 번역 무제한"이 목록에 없었다.** 번역은 예전부터 프라임에게
  무제한이었지만 `translate()`가 `isPrime`을 **따로** 보고 있어서였다 — 혜택 목록에
  없는 혜택이라 화면이 그릴 수 없었다. 설정의 프라임 플랜에 `TRANSLATE_PASS`를 넣어
  **데이터가 곧 화면**이 되게 했다

**그 밖에**

- 달빛가든 머리글의 `★` 알약에 **숫자가 없었다**(그림에 별만 있다). 보유 루나를 얹었다 —
  대화방·친구는 이미 그러고 있었다
- 로그인·온보딩은 시안과 맞다. 다만 **로그인 배경 그림에 *"밤에만 만나는 대화"* 가
  구워져 있다** — 야간 게이트는 폐지됐다. 그림이라 코드로 못 고친다(docs/08에 기록)

**얻은 것**

- 🚨 **화면이 숫자를 말해야 하면 서버가 그 숫자를 줘야 한다.** "무료 2회"를 적으려면
  남은 횟수를 알아야 하는데, 그 통로가 없으면 개발자는 결국 코드에 숫자를 굳힌다.
  ②단계의 "숫자를 문구에 굳히지 말 것"은 **오류 문구만의 이야기가 아니었다.**
- **메뉴 항목이 있다고 동작하는 건 아니다.** 채팅창 [프로필 보기]는 오래 죽어 있었다 —
  화면을 눈으로 대조하지 않으면 이런 건 영영 안 드러난다.
- **혜택 목록은 권리(엔티틀먼트)에서 나와야 한다.** 코드가 따로 봐주는 혜택은
  화면에 나타나지 않는다.

**검증**: `scratchpad/verify_chatreq.py`(쿼터 안내·200자·무료 차감) 통과.
에뮬 5554에서 프로필·채팅창·대화 신청 팝업·[프로필 보기]·BM 화면 확인,
5556으로 로그인 화면 확인.

**⚠️ 다른 기기에서 받을 때**: `git pull` 후 **서버를 한 번 띄워 V19까지 적용**.
프라임 플랜에 `TRANSLATE_PASS`가 추가돼 **이미 구독 중인 계정은 다음 갱신부터** 이 권리를 받는다
(과거 구독에 소급 지급하지 않는다 — 번역은 어차피 `isPrime`으로도 무제한이라 체감 차이는 없다).

### 2026-08-30(7) — **Plan_3 ⑥단계: [포스트 정보] 공통 화면 + 대화방·친구 개편** (V15~V18)

화면 감사(docs/13)가 짚은 1~3번을 한 번에 처리했다. 셋이 **같은 화면 하나**를 중심으로 얽혀 있어
따로 하면 세 벌이 조금씩 달라진다.

**만든 것**

| 무엇 | 어디 |
|---|---|
| `GET /users/:id/post-info` | `postinfo/` — 사진(제한 적용)·관심사·소개·지역·받은 신청·친구 관계를 **한 응답**으로 |
| [포스트 정보] 풀스크린 | `lib/features/postinfo/` — ⋮ 메뉴(프로필 보기·신고·차단·친구 해제) |
| 대화방 두 탭 | `[💬 대화]`(목록) / `[✉ 받은 신청]`(**2열 그리드**) |
| 친구 두 탭 | `[친구 목록]`(**3열 그리드**) / `[받은 신청]`(목록+한마디) |
| 공용 머리글 | `shared/widgets/night_header.dart` — `NightHeader`·`HeaderPills`·`PillTabs` |
| 관계 판정 한 벌 | `friend/service/FriendRelations` — NONE/REQUESTED/INCOMING/FRIEND + `pairKey` |

**마이그레이션 넷**

- **V15** `post_likes` — 좋아요 하루 한 번(사용자가 앱에서 여러 번 눌리는 걸 발견해 알려 줌)
- **V16** `users.last_seen_at` — 프레즌스는 **60초 TTL**이라 "1시간 전 접속"을 만들 수 없다.
  하트비트마다 쓰면 접속자 수만큼 초당 UPDATE가 나므로 **사람당 5분에 한 번**만 쓴다(`LastSeenService`)
- **V17** `friendships.message`(25자) — 친구 신청 한마디
- **V18** `chat_requests.responded_at` — 거절 후 1일 차단. `created_at`으로 재면
  **사흘 전에 보낸 걸 오늘 거절해도 이미 하루가 지난 것**이 된다

**얻은 것 셋**

1. 🚨 **화면 상태를 목록에서 들고 오지 말 것.** 감사 문서에는 "부르는 곳에 따라 하단 버튼이
   다르다"고 적혀 있었는데, 부르는 쪽이 지정하면 **목록이 낡았을 때 이미 수락한 신청에
   [수락]이 다시 뜬다.** 상세 화면은 들어올 때 서버에 묻고, **버튼도 그 답이 정한다.**
2. 🚨 **우리가 지어낸 문구를 상대의 말인 척 두지 말 것.** 친구 신청에 한마디가 없던 시절
   받은 신청 카드가 *"친구 요청을 보냈어요"* 를 채워 넣고 있었다 — 읽는 사람은 **상대가 한 말**로 본다.
   V17로 진짜 한마디를 받고, 없으면 **아무것도 쓰지 않는다.**
3. **같은 규칙은 같은 함수를 부를 것.** 열람 제한을 [포스트 정보]에 다시 구현하지 않고
   `GardenService.canViewAllPhotos()`를 public으로 열어 그대로 불렀다. 두 벌이 되면
   한쪽만 고쳐진 채 남는다(함정 #18).

**정리한 것**: `FriendPostSheet`(친구 카드의 오늘의 포스트 팝업)를 지웠다 —
[포스트 정보]가 그 일을 대신하고, 시안이 카드에 붙인 것도 이 화면이다.

**검증**: `scratchpad/verify_postinfo.py`(열람 제한·신청 방향·25자 제한) ·
`verify_rooms_friends.py`(거절 1일 차단·목록 필드·가든 지역) 모두 통과.
에뮬 5554에서 대화방·친구·[포스트 정보]·⋮ 메뉴·가든 지역 줄을 눈으로 확인.

**⚠️ 다른 기기에서 받을 때**: `git pull` 후 **서버를 한 번 띄워 V18까지 적용**.
`flutter gen-l10n`도 필요하다(ARB 키 추가). `last_seen_at`은 **소켓이 붙어야** 채워진다 —
REST만 두드리면 계속 null인 게 정상이다.

### 2026-08-30(6) — 포스트 화면을 시안(3-1)에 맞춤

**사용자 질문에서 드러난 구멍** — "포스트 등록 UI가 기획서와 많이 다른데 추후 작업인가, 확인 안 한 건가?"
**확인하지 않은 것이었다.** ②단계에서 포스트는 **기능만** 봤고(메인 지정·9장·삭제 3회),
화면 배치는 Plan_2 때 만든 그대로였다. ①~⑦ 단계 목록에도 *"포스트 화면을 시안에 맞추기"* 가 없었다.

#### 무엇이 달랐나

시안은 **모든 것이 사진 위에 얹힌 한 장**인데, 우리는 "카드 + 바깥 정보 줄들"이었다.

| 요소 | 시안 3-1 | 고치기 전 |
|---|---|---|
| 앨범패스 | 상단 **버튼** `포스트 앨범 패스 \| 구매/4일` | 사진 위 배지(누를 수 없음) |
| 부스트 | 상단 **버튼** `부스트 \| 구매/가능/45분` | 카드 밖 아래 줄 |
| 이름·나이·국기·**PICK** | 카드 안 좌상단 | 카드 밖, PICK 없음 |
| **지역**("한국, 서울") | 이름 아래 | 없음 |
| [메인]·`1/9`·삭제 | 카드 안 **우**상단 | 메인 좌상단·삭제 좌하단·눈금 |
| 좋아요·댓글 | 카드 안 좌하단, **누르면 댓글 화면** | 카드 밖, **수치 미연결·무반응** |
| [포스트 공유하기] | 카드 안 우하단 | 카드 밖 전체폭 |
| "오늘의 달" 카드 | **없음** | 있었다(Plan_2 잔재) |

#### 고치면서 필요했던 서버 변경

좋아요·댓글 수가 `GET /posts/me`에 없어 화면이 `–`로 비어 있었다 →
`MyPostResponse`에 `likes`(post_stats)·`comments`(공용 댓글 표) 추가.

#### 레이아웃에서 걸린 것 둘

- **카드가 화면을 안 채웠다.** `AspectRatio(0.86)` 고정이라 아래가 텅 비었다 →
  `LayoutBuilder`로 **남은 높이를 채우게** 바꿨다(작은 기기용 최소 높이 유지).
- **공유 버튼이 촬영 버튼을 가렸다.** 셋을 각각 `Positioned`로 두니 글자가 길어지자 겹쳤다
  (`공유됨 · 다시 공유하기`) → **한 `Row`로 묶어** 자리를 나눠 갖게 하고 라벨도 `다시 공유`로 줄였다.

> 📌 **교훈**: 기능이 맞다고 화면이 맞는 게 아니다. 단계를 나눌 때 *"이 화면의 시안을 대조했는가"* 를
> 완료 기준에 넣지 않으면 이렇게 빠진다. ⑥⑦ 완료 기준에 **시안 대조 항목**을 넣었다.
>
> 이어서 **나머지 화면 전체를 대조**해 [13 화면 감사](13-screen-audit.md)에 남겼다 —
> 대화방·친구·프로필·채팅창이 모두 시안과 다르고, 그 중심에 **[포스트 정보] 공통 화면**이 있다.

#### 아직 안 한 것(⑦단계)

- **포스트 앨범 구매 후 포스트 외곽선 변경**(3-1) — "외곽선 꾸미기"와 같은 항목이라 ⑦로 넘겼다.

---

### 2026-08-30(5) — 정정: 가든 카드의 두 제스처(스와이프 = 사람 / 탭 = 사진 뷰어)

**기획 확인으로 바로잡은 스펙.** 지금까지는 카드 안에서 **좌·우 절반을 탭해 사진을 넘겼는데**,
맞는 동작은 이렇다.

| 제스처 | 결과 |
|---|---|
| 카드 **좌우 스와이프** | **사람**을 넘긴다(다음 카드) — 이건 그대로였다 |
| 카드 **탭** | 그 사람의 **사진 뷰어**가 뜬다 |
| 뷰어 안 **좌우 스와이프** | 그 사람의 사진을 넘긴다(무료 2장 / 앨범패스 9장) |

**왜 창으로 뺐나** — 한 화면에 좌우 제스처가 두 뜻을 가지면 어느 쪽인지 알 수 없다.
사진 넘기기를 창 안으로 옮기면 바깥은 "사람", 안은 "사진"으로 층이 갈린다.

**탭은 `onTapUp`(누르고 뗌)으로 받는다.** 사용자가 짚어 준 부분이고 맞는 판단이다 —
손가락이 닿자마자 열면 스와이프하려던 손짓이 창을 열어 버린다.
탭 인식기는 손가락이 조금이라도 밀리면 스스로 물러나므로 두 제스처가 부딪히지 않는다.

#### 함께 정리된 것

- **카드는 메인 한 장만** 보여준다. 우상단 인디케이터를 **눈금 → `1/N` 숫자 표기**로 바꿨다(시안 4-1).
  ⑥단계 항목이었는데 여기서 자연스럽게 처리됐다.
- **[사진 등록 안내창]이 뷰어 안으로 들어갔다.** 잠긴 사진 자리에 **한 페이지로** 붙어,
  넘기면 자물쇠와 [내 포스트 등록하기]가 나온다. 카드 하단에 얹던 방식보다
  "여기 사진이 더 있는데 잠겼다"가 훨씬 분명하다.
- 열람 제한 자체는 ③단계 그대로다 — **서버가 URL을 잘라 보낸다.**
  잠긴 사진을 흐릿하게라도 보여주지 않는 이유가 그것이다.

#### 검증

에뮬(무료 계정)에서 **카드 탭 → 뷰어(메인 1장, `1/2`) → 스와이프 → `2/2` 잠금 안내**까지 확인.
카드 좌우 스와이프가 여전히 사람을 넘기는 것도 확인.

---

### 2026-08-30(4) — 사진 원본 팝업: 댓글 사진과 글 사진 모두

**사용자 확인 요청에서 출발했다** — "댓글 이미지 첨부는 잘 되나? 누르면 원본이 팝업으로 떠야 하고,
**글에 올라온 이미지도 마찬가지**다."

#### 첨부는 되고 있었지만, 누르는 건 안 되고 있었다

API로는 ④단계에서 검증했지만(업로드·키 등록·URL 응답) **누르는 동작은 확인한 적이 없었다.**
그리고 실제로 안 먹었다 — **함정 #38과 같은 구조**였다:
`GestureDetector(child: ClipRRect → SizedBox → AuthedImage)`에서 기본값 `deferToChild`는
`Image`가 자기를 히트테스트하지 않아 탭이 들어오지 않는다.

**세 번째 재발이라 공용 위젯으로 모았다** — `shared/widgets/image_viewer.dart`의
`TappableImage`(항상 `HitTestBehavior.opaque`)와 `showOriginalImage()`.
앞으로 사진을 누르는 자리는 이걸 쓴다. 같은 실수를 손으로 반복하지 않게 하는 게 목적이다.

#### 글 사진에도 붙였다

달빛 한마디 **상세의 메인 이미지**도 누르면 원본이 뜬다(기획 8-2의 댓글 사진과 같은 동작).
목록의 썸네일은 그대로 뒀다 — 거기서 카드를 누르면 **상세로 가는 것**이 기획 8-1이다.

> ⚠️ **달빛가든·포스트 사진에는 붙이지 않았다.** 그쪽은 좌우 탭이 **사진을 넘기는 동작**이라
> (기획 4-1) 팝업과 충돌한다. 거기도 원본 보기가 필요하면 **길게 누르기** 같은 다른 제스처가 맞다.

#### 팝업 닫기 버튼

원본 위에 얹히는 버튼이라 **밝은 사진에서 흰 아이콘이 묻혔다**(첫 확인에서 실제로 안 보였다).
어두운 원을 깔아 어떤 사진에서도 보이게 했다. 배경을 눌러도 닫힌다.

---

### 2026-08-30(3) — 답글 자격: 스레드는 두 사람의 1:1 대화다

**사용자가 앱에서 직접 확인해 알려 준 결함** — 자기 답글에 자기가 답글을 달 수 있었다.

#### 규칙(기획 확인)

한 스레드는 **글쓴이**와 **그 스레드를 시작한 사람**, 두 사람의 대화다. 답글은 **번갈아** 달린다.

```
A가 글을 올림
→ B가 댓글(1단계)     스레드 시작 = B
→ A가 답글(2단계)
→ B가 답글(3단계)     여기까지
```

- **자기 댓글에 자기가 답글을 달 수 없다.**
- **제3자 C는 끼어들 수 없다.** 대신 **1단계 댓글로 새 스레드**를 열면 A와 C의 대화가 된다.

#### 어떻게 막았나

세 조건을 따로 넣지 않고 **한 문장으로 줄였다** —
**"답글은 부모를 쓴 사람의 *상대*만 단다"**(상대 = {글쓴이, 스레드 시작자} 중 부모 작성자가 아닌 쪽).
이 한 줄이 *자기 답글에 자기가 달기*와 *제3자 난입*을 **동시에** 막는다.
조건을 셋으로 나눠 두면 나중에 하나가 빠져도 티가 안 난다.

`CommentService`에 `ownerId`를 넘기게 바꿨고, 호출부가 각자의 글쓴이를 준다
(포스트 = 포스트 주인 / 달빛 한마디 = 한마디 작성자). **포스트 댓글에도 같은 규칙**을 적용했다 —
④단계에서 한 벌로 합친 이유가 규칙이 같아서였다.

클라는 같은 규칙으로 **[답글] 버튼을 숨긴다.** 이건 방어가 아니라 **헛걸음을 막는 것**이고,
판정은 서버가 다시 한다(`COMMENT_REPLY_NOT_ALLOWED` 403).

#### 검증

정상 흐름(B→A→B 3단계) + **막혀야 할 넷**(B가 자기 댓글에 · A가 자기 답글에 ·
C가 B의 스레드에 · C가 A의 답글에) + 4단계 차단 + **허용돼야 할 것**(C가 새 스레드를 열고
A가 거기 답글) + B가 C의 스레드에 못 끼어드는 것까지 확인.
에뮬에서는 **제3자로 스레드를 열었을 때 [답글] 버튼이 하나도 안 보이는 것**을 확인했다.

> 📌 **두 기기(또는 세 계정)로 봐야 보이는 종류의 결함이다**(함정 #33과 같은 줄기).
> 한 계정으로 만들고 한 계정으로 보면 "내 글에 내가 답글" 상황 자체가 안 만들어진다.

---

### 2026-08-30(2) — **Plan_3 ⑤단계: 달빛 한마디** (V14)

매일 질문 하나에 **한마디(100자) + 사진 1장**으로 답하고 서로 보는 신규 도메인.
화면 넷(타이틀·목록·상세·작성) + 가든 필터 줄의 진입 버튼.

#### 댓글을 만들지 않았다 — 표를 공용으로 넓혔다

기획서 8-2·8-3의 댓글 규칙이 4-2와 **문장까지 같다**(3단계·50자·이미지 1장·번역).
표를 하나 더 만들면 규칙이 두 벌이 되어 언젠가 갈라진다 → `post_comments`를
**`comments(target_type, target_id)`** 로 넓히고 판정을 `CommentService`로 뽑았다.

- 화면도 한 벌이다. 시트가 `CommentTargetKind`만 받아 포스트/한마디 양쪽에서 그대로 뜬다.
- ⚠️ **`posts` FK가 사라졌다.** 대상이 두 종류면 한 컬럼으로 FK를 걸 수 없다 →
  **지난 영업일 정리 배치가 주인 없는 댓글을 지운다.**
- 회귀 확인: **포스트 댓글이 그대로 동작하는지**를 검증 항목에 넣었다(공용 전환의 유일한 위험).

#### 질문은 "처음 들여다본 사람"이 만든다

오늘 질문이 없으면 후보(`daily_question_bank`)에서 하나 꺼내 그 자리에서 만든다.
**배치로 미리 만들지 않는 이유** — 배치가 한 번 실패하면 그날 이벤트가 통째로 비어 버린다.
동시에 들어와도 `session_date` 유니크 + `INSERT IGNORE`가 하나만 남긴다.

⚠️ **질문 본문은 한·일 두 벌로 뒀다.** 화면 문구(ARB)와 달리 질문은 **콘텐츠**라 ARB에 넣을 수 없는데,
한·일 동시 오픈이라 한 벌로는 한쪽이 읽지 못한다. 기획서에 없는 판단이라 여기 남긴다.

#### 남은 시간은 서버가 준다

`remainingSeconds`를 서버가 계산해 주고 화면은 1초씩 깎기만 한다.
**기기 시계로 18시까지를 직접 계산하면** 시계가 틀어진 기기에서 사람마다 다른 시간이 보인다.

#### 그 밖의 판단

- **하루 한 사람 한 글** — 서비스가 먼저 걸러 주고 `UNIQUE(question_id, user_id)`가 최종 방어선이다.
- **좋아요는 카운터가 아니라 행**(`daily_answer_likes`) — 누가 눌렀는지 알아야 두 번 세지 않고
  눌린 상태도 보여줄 수 있다.
- **인기순 = 좋아요 + 댓글 합**(기획 8-1). 댓글은 공용 표에서 센다.
- 작성 화면은 **이미지 1장**이다 — 기획서 이미지엔 썸네일이 셋 보이지만 **본문이 "최대 1장"**
  이라고 못박았고, 본문을 따랐다.

#### 검증

서버로 **12가지** — 질문 생성·언어 분기 · 작성(이미지 포함) · **하루 두 번 차단** ·
101자 거절(`field=100`) · **남의 업로드 키 403** · 참여 인원·answered · **좋아요 두 번 눌러도 1** ·
댓글 3단계와 4단계 차단·51자 차단 · **인기순 정렬** · [내 한마디] 있음/없음 ·
**포스트 댓글 회귀**. 에뮬로 진입 버튼 → 타이틀(카운트다운 03:14:49) → 목록 → 상세 →
**같은 댓글 시트가 뜨는 것**까지 확인.

`flutter analyze lib test` 0건 · `flutter test` 10건 통과 · 서버 `compileJava` 성공 · V14 적용 완료.

---

### 2026-08-30 — **Plan_3 ④단계: 댓글 개편** (V13)

3단계 대댓글 · 이미지 1장 · 50자. **⑤단계(달빛 한마디)가 이 구조를 그대로 쓴다** —
기획서 4-2와 8-2·8-3의 댓글 규칙이 **문장까지 같아서** 한 번 만들어 두 곳에서 쓰기로 한 것이다.

#### 스키마(V13)

`post_comments`에 `parent_id` · `depth` · `image_key`를 더하고 `body`를 25 → **50자**로 넓혔다.

- **`depth`를 따로 두는 이유** — "3단계까지"를 한 줄로 판정하기 위해서다. `parent_id`만 있으면
  깊이를 알려고 매번 조상을 거슬러 올라가야 하고, 그 판정이 빠지는 순간 4단계가 조용히 생긴다.
- **`parent_id`에 FK를 걸지 않았다** — V11과 같은 이유다. InnoDB는 **자기 참조 캐스케이드가
  기대대로 동작하지 않을 수 있다.** 게다가 필요도 없다: `post_id → posts`의 CASCADE가
  포스트를 지울 때 댓글 트리를 통째로 지운다.

#### 목록은 서버가 트리 순서로 준다

부모 바로 뒤에 그 답글이 오도록 **평탄화해서** 내려보낸다. 클라는 `depth`만큼 들여쓰기만 하면 되고
재귀 조립을 하지 않는다. SQL로 하려면 경로 컬럼이나 재귀 CTE가 필요한데 **깊이가 3까지뿐이라**
서비스에서 한 번 도는 편이 단순하고 정확하다.

#### `@Size`를 걷어냈다

처음엔 `@Size(max = 50)`으로 막았는데, 검증에서 51자가 **`VALIDATION_FAILED`** 로 떨어졌다.
기획서가 지정한 *"댓글은 50자까지 입력할 수 있어요"* 를 만들 수 없다. 원인은 두 가지다 —
애노테이션에는 **상수만** 쓸 수 있어 50이 코드에 굳고 설정(`app.comment.max-length`)과 따로 놀며,
걸렸을 때 나가는 코드도 일반 코드다. 길이 판정을 서비스로 옮겨 **`COMMENT_TOO_LONG` + `field`**
로 바꿨다(②단계에서 얻은 "숫자를 문구에 굳히지 말 것"과 같은 줄기다).

#### 화면

시트에 **답글 배너**(누구에게 쓰는 중인지 + 취소), **50자 카운터**, **사진 첨부**(등록 전에 미리 올려
두고 키만 들고 있다), **첨부 사진 원본 팝업**을 붙였다. 3단계 댓글에는 `[답글]`이 아예 안 보인다.

#### 검증

서버로 **10가지** — 1·2·3단계 생성 · **4단계 차단**(`field=3`) · 트리 순서(새 스레드는 뒤에) ·
51자 거절 / 50자 통과 · 이미지 URL 응답 · **남의 업로드 키 403** · 없는 부모 404 ·
Engage 집계가 답글까지 셈. 에뮬로 시트 렌더(↳ 들여쓰기·첨부 사진·카운터)와
**앱에서 단 답글이 부모 아래 2단계로 들어가는 것**까지 확인.

`flutter analyze lib test` 0건 · `flutter test` 10건 통과 · 서버 `compileJava` 성공 · V13 적용 완료.

#### ⚠️ ⑦단계로 넘긴 것

기획서 4-2·8-2가 번역 무료를 *"댓글창 **5회 호출**까지"* 라고 적었다. 지금 우리는
`free-comments-per-day: 2`이고 **번역 건수**를 센다 — **값도 다르고 세는 단위도 다르다.**
값만 5로 바꾸면 절반만 맞는 것이라 손대지 않고 ⑦단계로 넘겼다.

---

### 2026-08-29(7) — 정정: `[달빛 한마디]` 버튼의 자리를 되찾음

**기획서 4-1 이미지를 다시 보니 필터 줄은 네 칸이었다.** 폐지된 스포트라이트 칩 자리에
**같은 크기(334×94)로 `[달빛 한마디]` 버튼**이 들어가 있고, 주석에 *"데일리 참여 이벤트"* 라고 붙어 있다.

**무엇을 놓쳤나** — [12 §2-1](12-plan3-diff.md)에 *"달빛가든 상단의 [달빛 한마디] 버튼으로 들어간다"* 라고
**이미 적어 두고도** ①단계에서 스포트라이트를 지울 때 그 칸을 **빈 자리로 처리**했다.
`filterRowScale`을 3칩 기준으로 바꿔 남는 폭을 비워 뒀고, [08](08-assets-checklist.md)에는
**"3칩 기준으로 요청할 것"** 이라고 반대로 적었다 — 그대로 뒀으면 디자이너에게 잘못된 요청이 나갔다.

**교훈**: **삭제와 빈자리는 다르다.** 무언가를 걷어낼 때 *"이 자리에 다른 게 들어오나"* 를
기획서 이미지로 확인할 것. 텍스트만 읽으면 "상단 버튼"이 어느 칸인지 알 수 없다.

**고친 것**
- `filterRowScale`을 **네 칸 기준으로 되돌렸다.** 칩 셋이 시안과 같은 크기로 그려지고
  오른쪽에 버튼 자리만큼 여백이 남는다 — ⑤단계에서 채우면 레이아웃이 그대로다.
- `GardenArt.filterDailyQuestionSize = Size(334, 94)` 상수로 규격을 박아 뒀다.
- 08(리소스 요청 기준) · 12 §2-1(진입점) · 09 ⑤단계 줄 정정.

**함께 확인된 것**: 버튼을 누르면 **오늘의 질문 화면**(질문 + 참여 인원 + **남은 시간 카운트다운** +
`[참여하기]`)이 먼저 뜨고 목록으로 이어진다. 화면에 *"매일 저녁 6시에 새로운 미션이 열려요"* 가 있어
**영업일 18시 경계와 같은 시계**를 쓴다. 가든 카드의 사진 인디케이터는 시안이 `1/8` 같은 **숫자 표기**다
(지금은 눈금) — ⑥단계 [포스트 정보]와 함께 볼 것.

---

### 2026-08-29(6) — **Plan_3 ③단계: 달빛가든 열람 제한 + 노출 알고리즘** (V12)

지금까지 중 가장 큰 덩어리. **BM 장치 하나(열람 제한)와 정렬 로직 전체(노출 알고리즘)** 를 함께 갈아엎었다.

#### ⓐ 열람 제한 — 자르는 일은 반드시 서버가 한다

무료 사용자는 상대의 **메인 사진 1장만** 본다. 오늘 자기 포스트에 사진을 올리고
**[공유하기]까지** 해야 열린다(올리기만 한 상태는 안 열린다 — docs/12 §6 B1).

> 🚨 **화면에서 가리지 않았다.** `photoUrls`를 서버가 1장으로 잘라 보내고, 잠긴 사진의 URL은
> **응답에 아예 담기지 않는다.** 클라가 가리기만 하면 API를 직접 부르는 것으로 뚫린다(함정 #18).
> 대신 `photoLocked`·`totalPhotos`를 함께 줘서 "몇 장이 더 있다"는 안내가 가능하게 했다.

②단계에서 `selectPhotoKeys`가 **메인을 첫 장**으로 주게 해 뒀으므로, 앞에서 1장 자르면 그게 곧 메인이다.

#### ⓑ 노출 알고리즘 — 공식이 통째로 바뀌었다

`Post Score = Online + Recency + Engage`. **Pick Point(부스트 가점 50)가 사라졌다** —
부스트의 혜택은 점수가 아니라 **풀을 나누는 것**이다. 일반 풀과 부스트 풀을 각각 정렬해
**6:4로 섞는다**(부스트 풀이 더 크면 비율이 뒤집힌다). 부스트 풀이 작을수록 그 안의 포스트가
자주 뽑히는 게 상품의 실체이고, 광고의 "10배"는 계산식이 아니다.

| 새 규칙 | 어떻게 |
|---|---|
| **노출 순서 고정** | `FeedSessionStore`(인메모리, 기본 30분). 커서가 없으면 새로 산정, 있으면 그 순서를 이어서 자른다 |
| **15분 노출 제외** | `feed_exposures`(V12). 스킵과 **다른 개념** — 넘기지 않고 지나간 상대도 잠시 안 나온다 |
| **풀 소진 시 반복** | 끝까지 보면 순서를 버리고 다시 산정. 후보가 비면 스킵·15분을 모두 풀고 채운다 |
| **Recency 기준** | 공유 시각과 **사진 갱신 시각 중 나중**("사진 갱신 시에도 적용") |
| **Engage 분자** | 댓글이 새로 들어왔다(×2) → `post_stats.comments` 신설(V12) |

#### ✅ 피드 부채가 닫혔다

[§5-2](#5-미뤄-둔-기술-부채-사용자가-늘면-드러난다)는 **요청마다 셔플해서 페이지가 어긋나던** 문제였다.
"진입 시 1회 산정"이 그 답이라 **부채가 기능 요구사항으로 해결됐다.**
§5-1(후보 전체를 메모리에 올림)도 **페이지마다 → 세션마다**로 줄었다. 페이지를 넘길 때는
`selectCandidatesByIds`로 10건만 읽는다. 완전히 없어진 건 아니라 부채 항목은 남긴다.

#### 설계 판단 둘

- **`FeedSessionStore`를 메모리에 뒀다.** 피드 순서는 몇 분이면 의미가 없어지는 값이라 DB에 남길
  이유가 없다. 서버가 재시작되면 다음 진입에서 새로 산정될 뿐이고, 사용자에겐 "가든에 다시 들어간 것"과 같다.
  프레즌스와 같은 성격이며 **인스턴스를 늘릴 때 함께 Redis로 옮긴다.**
- **"스킵·좋아요도 1회 노출로 산정"은 카드를 내보낼 때 한 번만 센다.** 스킵·좋아요는 **이미 보여준**
  카드 위에서 일어나므로 거기서 또 세면 같은 한 번의 노출이 두 번 잡혀 분모가 부푼다.
  "동일인 검색"은 다시 내보내는 것이므로 자연히 다시 세어진다.

#### 🐛 이 작업이 드러낸 오래된 버그

**달빛가든에서 좌우를 눌러 사진을 넘기는 기능이 한 번도 동작한 적이 없었다.**
가독성용 그라데이션 `DecoratedBox`가 카드 전체를 덮고 있는데, `RenderDecoratedBox`는
**자기 자신을 히트테스트한다** — 그래서 아래 사진의 탭을 전부 삼키고 있었다.
③단계에서 그 탭이 "안내창을 띄운다"는 눈에 보이는 일을 하게 되면서 드러났다.
`IgnorePointer`로 감쌌고, 겸사겸사 `GestureDetector`에 `HitTestBehavior.opaque`도 넣었다
(`Image`는 기본값 `deferToChild`로는 탭을 못 받는다). **함정 #38.**

증상이 "아무 일도 안 일어남"이라 눈으로는 못 찾았고, **핸들러에 `debugPrint` 한 줄을 넣어**
호출 자체가 오지 않는다는 걸 확인하고서야 원인에 닿았다.

#### 검증

서버로 **12가지** 확인 — 열람 제한 3가지(잠김·공유 전·공유 후) · 15분 제외(안 본 사람이 먼저) ·
풀 소진 폴백 · 페이지 겹침 0 · 같은 커서 재요청 동일 · 필터 변경 시 재산정 ·
**6:4 믹싱(부스트가 정확히 6~9번 자리)** · PICK이 부스트에만 · 스코어 30(Recency만).
에뮬 2대로 **무료 계정에서 메인 1장만 오는 것**과 안내창 → 포스트 탭 이동까지 눈으로 확인.

`flutter analyze lib test` 0건 · `flutter test` 10건 통과 · 서버 `compileJava` 성공 · V12 적용 완료.

---

### 2026-08-29(5) — **Plan_3 ②단계: 포스트 메인 사진** (V11)

달빛가든에 내보낼 **대표 사진 한 장**을 고르는 기능. ③단계의 열람 제한
(*"무료는 상대의 **메인 사진** 1장만"*)이 이 값 위에 얹히므로 가든보다 먼저 만들었다.

#### 왜 `is_main` 플래그가 아니라 `posts.main_photo_id` 인가

플래그로 두면 **"한 포스트에 메인은 하나"를 DB가 못 지킨다** — 부분 유니크 인덱스가 필요한데
MariaDB에 없다. 컬럼 하나에 id를 담으면 **구조상 둘이 될 수 없고**, 승계도 UPDATE 한 번이다.

**FK는 걸지 않았다.** `post_photos.post_id → posts.id`가 이미 `ON DELETE CASCADE`인데
반대 방향까지 걸면 **두 테이블이 순환 참조**가 된다. InnoDB에서 순환 캐스케이드는 동작이
보장되지 않아(탈퇴로 `posts`가 지워질 때 터질 수 있다) 무결성은 서비스가 지킨다:

| 시점 | 규칙 |
|---|---|
| 등록 | 메인이 없으면(또는 떠 있으면) 새 사진이 메인 |
| 삭제 | 지운 게 메인이면 **이웃 슬롯이 승계** — 다음 슬롯, 마지막이었다면 직전 슬롯 |
| 조회 | 저장값이 실제 목록에 없으면 **첫 슬롯으로 대신**(화면에서 메인이 비지 않는다) |
| 배치 | 지난 영업일 사진을 지울 때 `main_photo_id`도 함께 비운다 |

읽는 쪽이 방어하므로 값이 떠 있어도 화면은 멀쩡하다. 그래도 배치에서 비우는 이유는
**③단계가 이 컬럼을 조인에 쓰기 시작하면 떠 있는 값이 곧 버그**가 되기 때문이다.

#### 표시 순서를 뒤집었다

Plan_3 §3-1이 *"신규 사진은 등록 시간순 슬롯(**1번이 최신**)"* 이라 `selectPhotos`를
`ORDER BY order_idx DESC`로 바꿨다. **번호를 다시 매기지는 않는다** — `order_idx`는 등록 순서대로
증가하는 값 그대로 두고 정렬만 뒤집으면, 삭제가 있어도 순서가 흐트러지지 않는다.

가든 카드도 **메인이 첫 장**으로 오게 했다(`(ph.id <=> p.main_photo_id) DESC, ph.order_idx DESC`).
`<=>`는 NULL 안전 비교라 메인이 없는 포스트도 그냥 최신순으로 나온다.

#### 한도 문구에서 숫자를 걷어냈다

ARB에 **"최대 8장"·"하루 2장"·"하루 20장"**이 박혀 있었다. 값은 설정(`app.post.*`)인데
문구는 코드라 ①단계에서 9장으로 바꾼 순간 **문구가 거짓말이 돼 있었다.**
`FRIEND_LIMIT_EXCEEDED`와 같은 방식으로 바꿨다 — 서버가 `field`에 숫자를 싣고 ARB가 조립한다.
클라가 직접 만드는 사전 안내(촬영 버튼을 눌렀을 때)도 같은 자리에 값을 넣어 문장이 같아진다.
굳어 있던 "8장" 3곳(`profilePrimeBenefits`·`passAlbumBenefit1`·`Desc`)도 9장으로 고쳤다.

#### 검증

서버에 실제로 붙여 **8가지**를 확인했다 — 첫 사진 자동 메인 · 새 사진이 1번 슬롯 ·
메인 지정 · **메인 삭제 시 승계** · 전부 지우면 메인 없음 · 교체 4회째 차단(`field=3`) ·
3장째 등록 차단(`field=2`) · **남의 사진 지정 403**.
가든은 *"메인을 바꾸면 카드 첫 장도 바뀐다"* 를 확인했다.
에뮬레이터에서도 배지(`★ 메인`) → 지정 버튼(`☆ 메인으로`) → 승계까지 눈으로 확인.

`flutter analyze lib test` 0건 · `flutter test` 10건 통과 · 서버 `compileJava` 성공 · V11 적용 완료.

---

### 2026-08-29(4) — **Plan_3 ①단계 완료: 게이트 폐지 + 영업일 18시** (V10)

**앱의 전제가 바뀐 작업이다.** 야간 운영시간(17~06시)이 없어져 **24시간 열려 있고**,
"하루"의 경계가 **KST 18시**가 됐다. 대부분이 삭제라 코드는 오히려 줄었다.

#### 걷어낸 것 — 게이트

| 대상 | 결과 |
|---|---|
| 서버 판정 | `requireGateOpen()` **10곳**(chat 3 · garden 4 · post 3) 제거 |
| API | `/system/gate` · `GateState` 삭제 |
| 클라 | `GateClosedView` · `GateBanner` · 카운트다운 · `gateProvider` 삭제 |
| 배치 | 17시 개방 / 06시 종료 cron 삭제 |
| 설정 | `app.gate.open-hour` · `close-hour` → **`app.session.rollover-hour: 18`** |

> ⚠️ **`GateService`는 지우지 않고 `SessionTimeService`로 이름만 바꿨다.**
> `currentSessionDate()`·`nowKst()`가 그 안에 있고 **영업일 계산은 없어진 게 아니라 기준만 바뀌었다** —
> `posts`·`daily_usage`·`feed_skips`·`daily_translate_targets`·`boost_activations`·`post_stats`
> **6개 테이블**이 이 한 메서드에 매달려 있다. 통째로 지웠으면 전부 따라 깨졌다.

#### 함께 정리한 것 (기획서에 없어진 것들)

- **포스트 등록 창(1시간)** — `posts.window_started_at`, `app.post.upload-window-minutes`, 홈의 "남은 시간"
- **하루 한 마디** — `posts.one_liner`, 홈 입력창, `OneLinerRequest`
- **[보낸 신청] 탭** — 대화방 탭, `GET /chat/rooms/sent`, `sentStatusLabel`
- **스포트라이트 부스트** — 상품 2종, 가든 필터 칩, 프로필 바로가기, 프라임 혜택 분기
- ARB **30키 삭제**(459 → **429키**, 한·일 양쪽)

#### 값만 바꾼 것

`max-photos-pass` 8→**9** · `replace-limit-free`/`pass` 2·20→**3/3**(키는 둘 다 유지) ·
`friend.max-count`/`max-count-premium` 20·30→**100/100**(프리미엄 분기 제거) ·
`chat.free-requests-per-day` 2→**10**

#### 뜻밖에 드러난 것

- **`posts.one_liner`를 가든·친구 카드도 쓰고 있었다.** 지우면 카드 문구가 빈다.
  Plan_3 §4-1이 *"관심사와 자기소개 문구를 랜덤하게 출력"*이라 **`user_profiles.intro`로 갈아끼웠고**
  DTO 필드 이름도 `oneLiner` → `intro`로 바꿨다(옛 이름을 남기면 옛 규칙이 따라온다).
- **06시 종료 배치가 사라지면 매칭 방이 자동으로 안 닫힌다.** Plan_3에 종료 규칙이 없다.
  기능(`closeMatchRooms()`)은 남기고 dev 엔드포인트를 `gate-close` → **`close-match-rooms`** 로 개명해 뒀다.
  **기획 확인 대기** — 지금은 신고·차단·나가기로만 닫힌다.
- **V6의 `ENUM('POST_BOOST','SPOTLIGHT_BOOST')`는 건드리지 않았다.** 이미 들어간 행이 있을 수 있는
  enum을 좁히는 건 위험한데 얻는 게 없다. 코드·설정에서 안 쓰면 그만이다.
- 잘못된 JSON을 보냈더니 **500 INTERNAL_ERROR**가 났다. `HttpMessageNotReadableException` → 400,
  `NoResourceFoundException` → 404 핸들러를 추가했다(내 셸 인코딩 문제가 진짜 결함을 드러낸 사례).

#### 함정 2건 추가

**#36**(정규식으로 여러 줄 프로바이더 삭제 → 안쪽 `});`에 걸림),
**#37**("N개가 한 줄에 딱 맞게"식 배율은 개수가 줄면 확대됨) — §3 참조.

**검증**: `flutter analyze lib test` 0건 · `flutter test` 10건 통과 · 서버 `compileJava` 성공 · V10 적용 완료.

---

### 2026-08-29(3) — Plan_3 반영 준비: 문서 전체를 새 기준으로 맞춤

착수 전에 **흩어져 있던 기준을 Plan_3로 통일**했다. 코드 변경은 없다.
다른 기기가 `git pull` 후 어느 문서를 열든 **같은 이야기를 보게** 하는 것이 목적이다.

| 문서 | 무엇을 고쳤나 |
|---|---|
| **09 인수인계** | 다음 작업을 **다국어 ③단계 → Plan_3 ①단계(게이트 폐지 + 영업일 18시)** 로 교체. 걷어낼 것·바꿀 것·같이 정리할 것·값만 바꿀 것을 나눠 적고 완료 기준까지 |
| **07 §1 스냅샷** | 기획 기준이 **Plan_2로 남아 있었다** → Plan_3가 정본이고 **코드는 아직 Plan_2 기준**임을 명시 |
| **04 §3 미결정** | 영업일 경계(18시)·게이트 폐지·친구 100명을 **확정 항목으로 추가**. 결제 정책에 스포트라이트 폐지 반영 |
| **04 §4** | 예고 4건이 **전부 현실화**됐음을 표시하고 이력으로 내림. 정본은 12 |
| **10** | 친구 9항목 중 **7개가 Plan_3에서 답이 났다** — 남은 미결은 ④(수락 시 방 승격)·⑧(보관 1년) 둘 |
| **11 영향 지도** | Plan_3로 바뀔 설정값을 미리 표시. **번역 채팅 쿼터는 값이 아니라 구조가 바뀐다**는 점도 |

**작업하다 발견한 것 둘** — 09에 경고로 남겼다.
- **`GateService`를 통째로 지우면 안 된다.** `currentSessionDate()`·`nowKst()`가 그 안에 있고
  영업일 계산은 **없어지는 게 아니라 기준만 바뀐다**. 게이트 판정만 걷어내고 시각 유틸은 남긴다.
- **06시 종료 배치가 사라지면 매칭 방이 자동으로 안 닫힌다.** Plan_3에 방 종료 규칙이 따로 없어서,
  신고·차단·나가기로만 닫히게 된다. **기획 확인이 필요할 수 있다.**

### 2026-08-29(2) — Plan_3 확인 항목에 답 수령 (B3만 미결)

[12 §6](12-plan3-diff.md)에 올려 둔 15가지 중 **14가지에 답을 받았다.** 이제 착수해도 되는 상태다.

**스키마를 정하게 해 준 답 넷**
- 대화 신청 **10회 무료는 하루 단위** → 설정 한 줄. 누적 카운터 테이블이 필요 없어졌다.
- 번역 무료 **"대화방 5개"는 동시 5개** → **"지금 번역이 켜진 방" 목록**을 들고 있어야 한다.
  방을 지우면 자리가 빈다. 누적 카운터로는 표현이 안 된다.
- **하루 한 마디는 삭제**되고 달빛 한마디가 그 자리를 대신한다.
- **[보낸 신청] 탭은 없다** — 대화 신청·친구 신청 **둘 다**. 화면이 맞고 본문이 틀렸다.

**로직 셋**
- 가든 열람 조건은 **[포스트 공유하기]까지 해야** 완성 → 판정 기준이 `posts.published_at`이다.
  사진만 올려 둔 사람은 통과하지 않는다.
- Engage의 **분자·분모가 모두 18시 초기화** → 전환율이 0에 수렴하는 문제는 없다.
- 사진 삭제는 **일단 3회로 통일하되 변수는 나눠 둔다** — `replace-limit-free`/`pass` 두 키를 유지한 채
  값만 3/3. *"추후 무료·유료 구분이 또 있을 수 있으니"*. 설정으로 빼 둔 게 여기서 값을 했다.

**⏳ 미결 하나 — 부스트 "구매 즉시 3회 노출 우선권"**
부스트의 본체는 확인됐다: 1매 = 1시간, 혜택은 **별도 풀 + 6:4 믹싱**이고
**스코어 공식은 양쪽에 똑같이 적용**된다(점수를 더 주는 게 아니라 풀을 나눈다).
*"10배"는 이론상 최대 노출 배수를 말하는 **광고 문구**이니 로직에 10을 넣지 말 것.*
"3회 우선권"만 1시간과의 관계가 불명확해 확인 대기 중이다. **첫 덩어리(게이트·영업일)는 이것 없이도 간다.**

**앞으로 계속 쓸 원칙 둘**
1. **기획서에 없으면 사라진 것으로 본다.** 재활용은 "비슷해 보여서"가 아니라 **규칙이 실제로 같을 때만**.
   *"안 그러면 그냥 새로 다 지우고 다시 만드는 게 낫다."* — 비슷해 보이는 옛 코드를 끌어다 쓰면
   **옛 규칙이 조용히 따라온다.**
2. 🚨 **콘텐츠 이름은 언제든 바뀔 수 있다** — 달빛우편 = 달빛 한마디였다.
   **이름을 식별자로 쓰지 말 것.** 테이블·컬럼·enum·API 경로·ARB 키에 콘텐츠 이름을 박지 말고
   `daily_question` 처럼 **역할로 짓는다.** 이름이 바뀌면 ARB 문구만 고치면 되게. (함정 #25와 같은 줄기)

**D2("전환 시점에 걸친 데이터")를 다시 설명하고 답을 정했다** — [12 §6-1](12-plan3-diff.md).
영업일 경계를 06시→18시로 옮기면 **이미 저장된 행은 옛 기준으로 찍혀 있어** 두 기준이 한 테이블에 섞인다.
지금은 개발 DB를 비우면 되고, **출시 후에는 반드시 경계 시각(18시)에 배포**해야 겹침이 없다.
데이터가 쌓인 뒤에는 되돌리기 어려운 종류의 실수라 규칙으로 남겼다.

### 2026-08-29 — 새 기획서 Plan_3(v2.0) 분석

`D:\MyProject\Plan_Chat\Plan_3\달빛톡 기획서_수정.docx`(문서 버전 2.0, 2026-08-19)를 받아 전량 분석했다.
코드 변경은 없다. **분석 결과는 [12](12-plan3-diff.md)에 있다.**

**어떻게 읽었나** — pandoc·LibreOffice가 이 PC에 없어 직접 뜯었다.
- 본문: `word/document.xml`을 파싱해 문단·표를 텍스트로(175줄).
- 화면 31장: DrawingML `blip`이 아니라 **Visio 도면 OLE의 EMF 미리보기**(VML `v:imagedata`)라
  일반적인 이미지 추출로는 0장이 나온다. `v:imagedata`의 `r:id` → `document.xml.rels` → `word/media/*.emf`로
  따라가고, **Pillow가 win32에서 EMF를 연다**는 점을 이용해 PNG로 변환했다. 절 제목과 매핑해 전부 확인.

**핵심 세 가지**
1. **야간 게이트(17~06)가 사라졌다.** 24시간 열리고, **"하루"의 경계가 KST 18시**가 됐다
   (모든 초기화가 18시 기준. 화면에도 "매일 저녁 6시에 새로운 미션이 열려요").
   우리 `session_date`는 06시 기준이고 **6개 테이블**이 이걸 쓴다 → 🔴
2. **달빛 한마디 이벤트가 신설**됐다 — 매일 질문 하나에 한마디+사진으로 답하고 목록·댓글·좋아요.
   **완전한 신규 도메인**이다.
3. **달빛가든에 열람 제한**이 생겼다 — 무료는 상대 메인 사진 1장만, 전부 보려면 **매일 내 새 사진 1장 등록**.
   포스트 등록률을 끌어올리는 장치다.

**예고돼 있던 변경 셋이 모두 현실화됐다** — 게이트 폐지(§4-1), 친구 제한 통일(§4-2 → **100명**),
대화 신청 수락 흐름 변경(§4-4 → 받은 신청이 그리드 카드가 되고 수락/거절이 **[포스트 정보] 화면**으로 이동).
미리 적어 둔 영향 범위가 그대로 쓰였다.

**우리에게 반가운 것 하나** — [§5-2 페이징 부채](#5-미뤄-둔-기술-부채-사용자가-늘면-드러난다)의 답이 기획서에 있다.
*"[달빛가든] 화면 진입 시 포스트 노출 순서를 1회 산정, 산정된 순서는 해당 세션 동안 순서 유지"* —
우리가 "시드를 고정해야 한다"고 적어 둔 것과 같은 결론이다.

**⚠️ 기획서 안에서 어긋나거나 불명확한 것 15가지**를 찾아 [12 §6](12-plan3-diff.md)에
**A(스키마가 갈림) / B(로직) / C(화면·상품) / D(기존 데이터) / E(오탈자)** 로 나눠 정리했다.

특히 **A 4개는 답이 없으면 스키마를 못 정한다** — 대화 신청 "10회 무료"의 기준(하루/계정 누적),
번역 무료 "대화방 5개"의 뜻(동시/누적), 하루 한 마디의 행방, [보낸 신청] 탭의 존재.

B에는 처음 훑을 때 놓쳤다가 나중에 찾은 것들이 있다 —
**가든 열람 조건의 "신규 사진 1장 등록"이 등록인지 공유인지**(우리 모델은 둘이 분리돼 있다),
**Engage Point의 분모(총 노출)도 18시에 초기화되는지**(분자만 초기화되면 전환율이 0에 수렴해 지표가 죽는다),
**부스트 "3회 우선권"과 "1시간"의 관계**(상점은 1시간, 가든은 3회라고 적혀 있다).

### 2026-08-23 — 음성 메시지 (V9)

기획서 전체는 아직이지만 **먼저 할 수 있는 것**으로 받은 작업. 대화방에서 녹음해 보내고 받아서 듣는다.
**무료 5회 제한은 일부러 뺐다** — 요청이 "기능 자체만"이었고, 횟수 정책은 [예고된 변경](04-progress-and-roadmap.md)에
얹힐 수 있어 지금 넣으면 두 번 일한다.

**만든 것**

| 층 | 내용 |
|---|---|
| DB | **V9** — `chat_messages`에 `type(TEXT/VOICE)` · `audio_key` · `audio_duration_ms` |
| 서버 | `POST /chat/rooms/{id}/voice:upload-url`, 소켓 `CHAT_SEND`에 `type=VOICE` 분기 |
| 클라 | `record`(녹음) · `just_audio`(재생) · `path_provider`. 녹음 바 3단 + 음성 말풍선 |

**정한 것과 그 이유**

- **텍스트와 같은 테이블에 담았다.** 나누면 대화 순서를 맞추려고 매번 합쳐야 하고,
  읽음 처리·보관 만료(FIFO)도 두 벌이 된다. 보관 정책이 그대로 적용되는 것도 이득이다.
- **바이트는 소켓을 지나지 않는다.** 사진과 같은 이유 — 소켓으로 파일을 보내면 그동안
  그 연결의 읽음·수신 패킷이 밀린다. REST로 올리고 **key만** 소켓으로 보낸다.
- **길이를 DB에 저장한다.** 파일을 받기 전에도 말풍선 크기와 시간을 그려야 해서다.
- **`storageKey`에 보낸 사람 id를 넣고 서버가 확인한다.** 업로드와 전송이 나뉘어 있어
  남의 key를 실어 보내는 게 가능한 구조인데, 경로 접두사 검사로 막았다.
- **길이 검사에 1초 여유를 뒀다.** 클라가 30초에 멈춰도 인코더가 마지막 프레임을 채우며
  몇십 ms 넘긴다. 칼같이 자르면 정상 녹음이 거부된다.
- **재생은 대화방에서 하나만.** 말풍선마다 플레이어를 두면 여러 개가 동시에 울린다.
  컨트롤러 하나가 "지금 재생 중인 messageId"를 들고 있는 모양으로 만들었다.
- **파일은 받아서 로컬로 재생한다.** `/files`에 인증이 걸려 있어 플레이어에 URL만 넘길 수 없다.
  `DioClient.getBytes()`를 새로 두고 임시 파일에 캐시한다.
- **경과 시간은 시작 시각과의 차이로 센다.** 타이머 콜백을 누적하면 콜백이 밀릴 때 실제보다 짧게 나온다.

**⚠️ 파형은 실제 오디오가 아니다.** 진짜 파형은 파일을 PCM으로 디코딩해야 나오는데 말풍선마다
그 비용을 치를 이유가 없다. **메시지 id로 만든 고정 난수**를 쓴다 — 메시지마다 모양이 다르고
같은 메시지는 늘 같은 모양이다. 녹음 중 파형만 실제 입력 크기(`onAmplitudeChanged`)를 쓴다.

**검증**(에뮬레이터 + 로컬 서버)
- 녹음 시작 → 파형·경과 시간 표시, 상태바 마이크 표시등 점등
- **30초 자동 정지 확인**(정지 버튼을 안 눌렀더니 30초에서 스스로 멈췄다)
- 미리듣기 → 올리기 → DB에 `type=VOICE`, `audio_duration_ms=30000` 저장
- 말풍선 재생 — ExoPlayer 로드, 일시정지 전환·남은 시간 감소·파형 진행 표시
- **상대 계정으로 조회**하니 `type`·`audioUrl`·`audioDurationMs`가 내려오고,
  그 URL로 249KB짜리 정상 m4a를 받았다(수신 경로 확인)

**두 기기로 실제 주고받기 확인**(emulator-5554 Nari ↔ 5556 Suho, 같은 로컬 서버)
- A → B: B가 방을 열자 A의 음성 두 건이 상대 말풍선으로 보였다
- **B → A 실시간**: A 화면을 **전혀 건드리지 않았는데** B가 보낸 0:04 음성이 즉시 나타났다(소켓 `CHAT_RECV`)
- A에서 그 음성을 재생 — 일시정지 전환·남은 시간 감소·파형 진행 확인
- DB에 세 건 모두 `type=VOICE`, 길이(30000·3245·4005)와 발신자가 맞게 저장됨

**고친 것 2건**
1. 정지 버튼이 흰 배경 + 흰 아이콘이라 빈 동그라미로 보였다.
2. **대화방 목록 미리보기가 "대화를 시작해보세요."로 나왔다** — 두 기기 테스트에서 드러났다.
   미리보기가 `body`를 쓰는데 음성은 본문이 없어서다. 방금 보낸 게 사라진 것처럼 보인다.
   → `ChatRoomDto`에 `lastMessageType`을 더하고 클라가 **ARB 문구**("음성 메시지")로 그린다.
   서버가 표시 문자열을 만들지 않은 이유는 늘 하던 대로다 — **서버는 코드, 클라가 문구**.

**남은 것**
- **무료 5회 제한**(계정별, 초기화 없음) + 소진 시 PRIME 안내 문구 — 기획 확정 후
- **스토리지 파일 정리** — 메시지가 보관 만료로 지워져도 음성 파일은 남는다.
  업로드만 하고 안 보낸 고아 파일도 마찬가지. 배치 항목이 하나 더 필요하다.
- 이모지·GIF 버튼은 이번 범위가 아니다(기획 화면에는 있다).

### 2026-08-09 — 기획 수치를 설정으로 + 변경 영향 지도 (`11` 신설)

기획이 크게 바뀐다는 예고를 받고 **대응 비용을 미리 낮춘** 작업. 기능 변화는 없다.

**① BM 수치를 코드 상수 → 설정으로**

`app.store.*`(가격·구성)는 진작 설정화했는데, **정작 제일 자주 바뀔 무료 횟수·제한 수치는
`private static final`이었다.** 값 하나 바꾸는 데 코드 수정과 재배포가 필요했다.

| 옮긴 것 | 새 설정 키 |
|---|---|
| 대화 신청 무료 2회 · 루나 5 | `app.chat.free-requests-per-day` · `request-luna-cost` |
| 포스트 사진 무료 2 / 패스 8 | `app.post.max-photos-free` · `max-photos-pass` |
| 사진 교체 무료 2 / 패스 20 | `app.post.replace-limit-free` · `replace-limit-pass` |
| 무료 등록 창 1시간 | `app.post.upload-window-minutes` |
| 무료 번역 댓글 2 · 채팅 2명 | `app.translate.free-comments-per-day` · `free-chat-targets-per-day` |
| 피드 스코어 가중치(PICK 50 · 접속중 10) | `app.garden.score-pick` · `score-online` |

기본값을 기존 상수와 같게 둬서 **동작은 그대로**다. 검증도 두 번 했다 —
기본값으로 띄워 `maxPhotos`·`replaceRemaining`·`remainingUploadSeconds`가 이전과 같은지 보고,
`--app.post.max-photos-free=5`로 덮어 띄워 **실제로 5로 바뀌는지** 확인했다(주입이 되는지가 핵심).

**일부러 안 뺀 것**
- `MIN_AGE = 18` — 법적 기준이라 손쉽게 바꿀 값이 아니다.
- `GardenService.PAGE_SIZE` — [§5](#5-미뤄-둔-기술-부채-사용자가-늘면-드러난다)의 페이징 부채와 얽혀 있어
  지금 건드리면 혼란만 는다.
- **Bean Validation `@Size`** — 애노테이션 값은 컴파일 타임 상수여야 해서 **`@Value`를 못 쓴다.**
  메시지 100자·댓글 25자·소개 50자 등이 여기 해당한다(11 §3에 목록).

**② `docs/11` 변경 영향 지도 신설**

"이거 바꿀 수 있어요?"에 **그 자리에서 🟢/🟡/🔴을 답하기 위한 표**다.
[10](10-open-questions.md)이 기획 종속이라 답이 오면 버려지는 것과 달리, **이건 기획이 어떻게 바뀌든 쓴다.**

- §1 = **설정으로 이미 빠진 것 전부**(즉답 가능 목록). §2 = 도메인 8개별 지도. §3 = 설정으로 **못** 빼는 것.
- ⚠️ **문서에 값을 안 적었다.** 값을 복제하면 코드와 어긋나 오히려 해가 된다 —
  이 문서는 "어디에 있나"만 말하고, **값의 정본은 `application.yml`**이다.

### 2026-08-08(5) — 기획 측 예고 변경 3건 공유

코드 작업은 없다. **앞으로의 방향**이 전달돼 기록만 남긴다. 전문은 [04 §4](04-progress-and-roadmap.md).

| # | 내용 | 확실성 |
|---|---|---|
| 1 | **운영시간(17~06) 폐지** → 하루 종일 열림 | 가능성 |
| 2 | **친구 제한을 과금과 무관하게 통일** | 가능성 |
| 3 | **폰트 UI를 이미지로 전환** | 그렇게 가는 쪽 |

**영향 범위를 코드로 확인해 두었다**(추측이 아니라 실측)
- 게이트: `requireGateOpen()` 호출 **10곳**, 판정을 끄는 건 설정 한 줄(`open-hour=0`, 개발용으로 이미 쓰는 값).
  **진짜 비싼 건 영업일(`session_date`)** — 6개 테이블이 이 기준으로 묶여 있어 "하루"의 경계를 새로 정해야 한다.
- 친구: 프리미엄 분기는 `requireFriendSlot()` **한 곳**뿐. 숫자 통일은 싸지만 **프라임 혜택 구성**이 흔들린다.
- 이미지 전환: **placeholder가 들어가는 56키는 이미지로 못 옮긴다**(값을 끼울 수 없다).
  사용자 입력·오류 문구 61종·긴 안내문도 폰트로 남아야 한다. 이미지가 될 수 있는 건 고정된 짧은 라벨뿐이다.

**여기서 나온 실무 결론** — 🚨 **일본어 검수를 449키 전량으로 발주하면 낭비가 난다.**
1이 실현되면 게이트 문구 14키가 사라지고, 2면 친구 문구가 바뀌고, 3이면 상당수가 ARB가 아니라 이미지 원고가 된다.
그렇다고 미룰 수도 없다(한·일 동시 오픈 = 출시 블로커). **흔들리지 않는 범위부터 나눠 돌린다** — 04 §4-5 표.

### 2026-08-08(4) — V8 적용 확인 + 시안 실물 검증 + 잘못된 요청 400 (`57549b2`)

다른 기기에서 받아 **실제로 도는지 확인한** 구간. 확인하다 서버 오류 처리에서 결함 하나가 나왔다.

**받고 나서 한 것**
- 서버를 띄워 **Flyway V8 적용**(`posts.content_updated_at`, `feed_skips`). 8개 마이그레이션 전부 success.
- `flutter clean` → `pub get` → `gen-l10n` → **완전 재빌드**. `assets/images/garden/` 22개가
  번들에 들어갔는지가 관건이었다(함정 #30).
- 에뮬레이터에서 달빛가든 실물 확인 — 배경이 상태바까지, 필터 칩 4개가 한 줄에, 카드의
  닉네임·국기·사진 인디케이터·하트/댓글·대화신청 버튼까지 전부 에셋으로 렌더된다.

**피드가 비어 카드를 못 보는 문제**
내 포스트는 내 피드에 안 나온다. 카드 시안을 보려면 **다른 계정의 오늘 포스트**가 필요하다.
API로 만들었다: `dev-kakao` 로그인 → `/posts/photos:upload-url` → `PUT /internal/files` →
`POST /posts/photos` → `PUT /posts/one-liner` → `POST /posts:publish`.
- ⚠️ `PUT /internal/files`도 **인증이 필요하다**(인터셉터가 `/ws/**`만 제외). 처음에 401이 났다.
- 확인 후 시드 포스트와 업로드 파일은 지웠다.

**발견한 결함 — 잘못된 요청이 500으로 나간다**
시드를 넣다가 셸이 한국어를 CP949로 보내 `PUT /posts/one-liner`가 `INTERNAL_ERROR`(500)를 냈다.
같은 원인으로 **오타난 URL도 500**이었다(`/garden/feed`를 잘못 불렀을 때).

| 상황 | 전 | 후 |
|---|---|---|
| 본문 인코딩 깨짐 · JSON 문법 오류 | 500 `INTERNAL_ERROR` | **400 `VALIDATION_FAILED`** |
| 없는 경로 | 500 `INTERNAL_ERROR` | **404 `NOT_FOUND`** |

`GlobalExceptionHandler`가 `HttpMessageNotReadableException`·`NoResourceFoundException`을
따로 잡지 않아 최종 `Exception` 핸들러로 흘러가고 있었다.

**왜 500이면 안 되나** — 둘 다 **보낸 쪽 잘못**이다.
- 클라가 500을 보면 "서버가 죽었다"로 읽고 **재시도까지 한다.** 400이면 재시도가 무의미함이 명확하다.
- 스택이 `error` 레벨로 쌓여 **진짜 장애를 덮는다.** 로그를 `warn` 한 줄로 낮췄다.

**새 `ErrorCode`는 안 만들었다.** 기존 `VALIDATION_FAILED`/`NOT_FOUND`를 그대로 쓴다 —
②단계에서 **최후 폴백으로 남겨 둔 자리가 정확히 이런 경우**다. 덕분에 클라 매핑도, ARB도, 정합성 테스트도
건드릴 필요가 없었다.

**남겨 둔 것**: 달빛가든 서브타이틀("달빛 아래, 우리의 하루를 나누는 공간 ✨")이 **두 줄로 넘쳐**
배경 이미지 하단 경계에 닿는다. 시안 의도를 확인해야 고칠 수 있고, **일본어는 더 길어질 수 있어**
③단계 검수 때 함께 볼 자리다.

### 2026-08-08(3) — 사진 선택 시트 + 프로필 사진 등록 경로 (`478e339`)
**"카메라 버튼이 안 눌린다"에서 시작해 세 가지가 나왔다.**

**① 포스트 카메라** — 고장이 아니라 **등록 창(1시간)이 만료**된 상태였다. 게이트(운영시간)는
열려 있었다. 둘은 별개 조건이라 게이트만 보고 판단하면 틀린다. 눌러도 아무 반응이 없어
고장으로 보였던 게 진짜 문제라 **막힌 이유를 말해 주도록** 고쳤다(`6692c23`).

**② 프로필 카메라** — 이쪽은 **정말로 미구현**이었다. 서버는 처음부터 완성돼 있었는데
(`POST /me/profile-photo:upload-url` → `PUT /me/profile-photo`, 이전 파일 삭제까지)
**클라 `ProfileApi`에 대응 메서드가 없었고**, 버튼은 `onTap` 없는 `Container`+`Icon` 장식이었다.
화면 주석에도 "사진/관심사/소개/지역 편집은 서버 엔드포인트는 있으나 아직 화면 미구현"이
남아 있었는데, 그 사이 나머지 셋만 채워지고 **사진만 빠진** 상태였다.

> 처음엔 제거용 `DELETE /me/profile-photo`를 새로 만들었다가 **되돌렸다.**
> `RegisterProfilePhotoRequest`에 이미 "storageKey가 없으면(null) 제거"라고 적혀 있었고
> 기존 서비스가 그 경로를 제대로 처리하고 있었다 — **문서·DTO를 먼저 읽었으면 안 만들었을 API**다.

**③ 올렸는데 안 보인다** — 업로드는 성공했는데(`photo_key`가 DB에 있었다) 화면은 계속
"프로필 사진을 등록해 주세요"였다. 앱의 다른 화면은 전부 `AuthedImage`를 쓰는데
**프로필만 맨 `Image.network`** 였다. 서버 이미지 URL은 상대경로 + JWT 필요라 항상 실패하고
`errorBuilder`가 조용히 플레이스홀더로 되돌린다 → **등록이 안 된 것처럼 보인다**(함정 #10 재발).

**시트 도입** — 기획 시안대로 사진 버튼을 누르면 **앨범·촬영(·제거)** 중 고르는 시트를 띄운다.
포스트와 프로필이 **같은 시트**를 쓰되, 시트는 무엇을 할지 고르기만 하고 실행은 부르는 쪽이 한다.

| | 앨범에서 선택 | 카메라 촬영 | 프로필 사진 제거 |
|---|---|---|---|
| 포스트 | **앨범 패스 보유 시만**(기획서 3-1) | ○ | — |
| 프로필 | 항상 | ○ | 사진 있을 때만 활성 |

시안은 밝은 배경이지만 앱은 **다크 고정**이라 구성만 따르고 색은 앱 팔레트로 맞췄다.
문구는 ARB 한·일 양쪽에 넣었다(`photoSheet*`·`photoSource*` 8키 → **449키**).

**폰 실기기(SM-S926N, Android 16) 확인**: 프로필 시트(제거 비활성) → 포스트 차단 안내 →
앨범 패스 부여 후 포스트 시트(앨범 활성)까지 전부 눈으로 확인.

---

### 2026-08-08(2) — 달빛가든 시안 마감 + 시스템 바 (`aae7437`~`47cb751`)
리소스를 붙인 뒤 실제로 보면서 어긋난 곳을 잡은 구간.

- **카드 모서리가 잘려 보임** — 원인이 둘이었다. 테두리 이미지가 `ClipRRect` **안**에 있는데
  반경이 서로 달랐고, `BoxFit.fill`이 비율을 뭉갰다. `centerSlice`로 고치려다 **선이 ~90px로
  굵어졌다** — 코너는 스케일을 안 받고 원본 픽셀로 그려지기 때문(함정 #31).
  결국 **PNG를 지우고 `Border.all`로 코드로 그렸다**(`954a51c`).
- **배경이 상태바까지 안 올라감** — `MediaQuery.viewPaddingOf`를 썼는데 0이 왔다.
  `SafeArea`가 `viewPadding`까지 지우기 때문(함정 #32) → `MediaQueryData.fromView(View.of(context))`.
  카드 폭도 하단 내비와 맞췄다(`5d6e233`).
- **필터가 아무것도 선택 안 된 상태가 됨** — 토글이라 두 번 누르면 해제됐다.
  **직접 선택**(null = 전체)으로 바꿔 항상 하나가 잡히게 했다(`a964434`).
- **스포트라이트 칩이 삐져나가 스크롤** — 화면 폭 기준 고정 배율이라 간격이 시안보다 컸다.
  **남은 폭을 네 칩이 나눠 갖도록** 배율을 되계산(`filterRowScale`)해 한 줄에 맞췄다(`cfdd2e2`).
- **내비게이션 바만 밝은 회색** — 원인 세 개(SystemChrome 미설정, values가 Light 테마,
  그리고 진짜 원인인 **targetSdk 36의 3버튼 내비 대비 스크림**). 함정 #33 참고(`47cb751`).

---

### 2026-08-08 — 달빛가든 시안 리소스 + 스킵 정책 + 갱신 방식 (`5dbb1b0`~`11f4d1c`)

**기획 답변 반영**(`5dbb1b0`~`71e9c2e`) — 오픈은 **한·일 동시**, 배경 원본은 **1080×2640(세로)**.
배경 잘림 안내를 정정했다: `BoxFit.cover` + `Alignment.topCenter`는 **아래만 잘린다**(위아래 균등이 아님).
세이프에리어(카메라홀·제스처바)는 잘림과 **별개 개념**이다.

**시안 좌표계 해독**(`1e62592`) — 기획이 준 `달빛가든 화면 이미지 좌표.png`의 빨간 숫자는
`X*Y` 쌍이고 **1단위 ≈ 28.4px**(1080 캔버스, 요소 좌상단 기준). 여러 요소로 교차 검증했다.
`GardenArt`(에셋 경로 + 원본 규격 상수)와 `ArtImage`(원본 크기를 적어 두고 화면 폭에 맞춰 축소)를
도입해, **일본어판 이미지로 교체할 때 코드를 안 고쳐도 되게** 했다.

**스킵 복귀 정책**(`33f3c07`, `8a1af32`, **V8**) — 기획 4-1: 스킵한 포스트는 우선순위에서 빼되
**① 풀이 소진됐거나 ② 상대가 사진·프로필을 갱신했으면** 다시 보여준다.
①은 후보가 0이면 스킵 제외 조건을 풀어 재조회, ②는 `posts.content_updated_at`과
`user_profiles.updated_at`을 스킵 시각과 비교한다(둘 중 **나중 것** 기준).
관심사·지역은 별도 테이블이라 `ON UPDATE`로 안 잡혀 `touchUpdatedAt()`을 명시 호출한다.

**"낡았으면 다시 읽기"**(`11f4d1c`) — ②를 클라가 어떻게 아느냐는 질문에서 나왔다.
상대의 갱신은 **클라가 알 수 없다.** 그래서 **마지막으로 읽은 지 1분이 지났으면 다시 읽는다**로 정했다.
요청 **횟수는 그대로**고 서버가 응답 내용만 바꾼다. `Freshness` + `RefreshOnVisible`로 만들어
탭 재진입·앱 복귀에 걸리며, **달빛가든만이 아니라 앱 전반의 갱신 방식**이다(소켓 화면 제외).

---

### 2026-08-03(2) — 번역 무료 쿼터·패스 판정 (V7)
**BM 구멍을 막은 작업.** `TRANSLATE_PASS`를 800루나에 팔면서 **혜택이 아무것도 없었다** —
`GardenService.translate()`가 `userId`조차 받지 않아 쿼터도 패스도 판정하지 않았다.

**한 일**
- `POST /translate`에 **`scope`(COMMENT/CHAT/PROFILE)** 추가. 자리마다 무료 범위가 다르다 —
  댓글 **하루 2회**, 채팅 **하루 2명**, 프로필 보기는 **항상 무료**.
- `TRANSLATE_PASS` 또는 프라임 보유 시 **무제한**(쿼터를 아예 세지 않는다).
- 응답에 `unlimited`/`remaining`을 실었다. **다 쓴 뒤에 막고 안내하면 늦어서** — 클라가 소진 전에 패스를 권할 수 있다.
- 신규 `ErrorCode` 2종(`TRANSLATE_QUOTA_EXCEEDED`·`TRANSLATE_TARGET_REQUIRED`) + 한·일 문구.

**설계 판단 — 채팅이 "2회"가 아니라 "2명"인 것**
`daily_usage`는 `(user, date, kind)`에 `used_count` 하나뿐이라 **횟수는 세도 누구와 했는지는 기억하지 못한다.**
한 대화를 번역해 놓고 이어지는 말마다 쿼터가 깎이면 기능 자체를 쓸 수 없으므로,
상대를 행으로 남기는 **`daily_translate_targets`(V7)** 를 뒀다 — 행 수가 곧 사용한 사람 수다.
한 번 연 상대와는 그날 계속 무료. 동시 요청으로 사람 수가 두 번 늘지 않도록 `INSERT IGNORE`.
댓글은 순수 횟수라 기존 `daily_usage`를 그대로 쓴다.

**검증**(로컬 서버 + curl): 댓글 1→0→409 · 채팅 상대A→A(무료 유지)→B→A(여전히 무료)→C에서 409 ·
`targetId` 누락 400 · 쿼터 소진 상태에서 `TRANSLATE_PASS` 부여하자 즉시 `unlimited:true`.
클라: `analyze` 무경고, `test` 10건 — ②단계의 정합성 테스트가 신규 코드 2종을 자동으로 요구했다(장치가 실제로 작동).

**남은 것**: 공급자 연동(API 키 발급 후)과 **클라 번역 버튼**. 지금 버튼을 붙이면 패스스루라
"번역했는데 원문 그대로"로 보이므로 **공급자와 같이** 붙이는 게 낫다.

### 2026-08-03 — 다국어 ②단계: 오류 문구 다국어화 (`048c1a5`~`ca37824`)
일본어로 앱을 켜면 **버튼은 일본어인데 오류 스낵바만 한국어**였다. 서버가 사람이 읽는
한국어 문장을 내려주고 클라가 그대로 뿌렸기 때문이다. [09](09-next-task-handoff.md)의 설계대로 5단계로 나눠 진행했다.

| # | 한 일 | 커밋 |
|---|---|---|
| 1 | **서버 `ErrorCode` 세분화** — 62개 호출부에 `도메인_상황` 코드. 메시지는 그대로 두어 앱 동작 무변화 | `048c1a5` |
| 2 | **클라 매핑 배관** — 프로바이더 7개 `Future<ApiException?>`, 화면 25곳. 매핑은 비운 채 폴백만 | `2252841` |
| 3-4 | **ARB 한·일 `error*` 61키 + 매핑 완성** + 클라 자체 오류 5종 | `2b14f6a` |
| 5 | **서버 enum ↔ 클라 매핑 정합성 테스트** | `ca37824` |

**설계 판단**
- **서버 `message`는 지우지 않았다.** 운영 로그용이자 미매핑 코드의 폴백이라, 서버에 코드가
  새로 생겨도 앱이 깨지지 않는다. 전부 한 번에 옮기지 않아도 되는 게 이 구조의 핵심이다.
- **삼항으로 두 문장을 내던 호출부 2곳은 예외 자체를 나눴다** — 친구 요청(이미 친구 / 응답 대기),
  사진 교체(한도 소진 / 무료 한도). 사용자에게 다른 이야기면 코드도 달라야 한다.
- **`FRIEND_LIMIT_EXCEEDED`는 숫자를 `field`에 실어 보낸다.** 서버가 `"친구는 최대 " + n + "명까지예요."`로
  이어 붙이고 있었는데, 일본어는 `友だちは最大N人までです。`라 조각 순서가 다르다 → ARB placeholder로 조립.
- **테스트가 서버 `ErrorCode.java`를 직접 읽는다.** 서버가 별도 프로젝트라 enum을 공유할 수 없어,
  파일을 파싱해 비교하는 게 두 쪽이 어긋나는 걸 잡는 유일한 방법이었다.

**검증**: `analyze` 무경고 · `test` 10건 · 임시로 매핑 없는 코드를 넣어 테스트가 실제로 잡는 것까지 확인 후 되돌림 ·
에뮬 `ja-JP`에서 「ルナが足りません。」(루나 부족) · 「月光ガーデンはまだ開いていません。」(가든 게이트) 실확인.

**남은 것**: ③단계 일본어 마감(원어민 검수·폰트·로그인 배경 이미지) — [09](09-next-task-handoff.md).

> **싱크 요약 ② — 잔여 화면 마무리** (`1362fc1` → `a12a4db`)
> 신고·차단부터 시간 게이트까지, **기획서 화면 1~30을 전부 끝낸 구간.**
>
> | # | 한 일 | 서버 | 커밋 |
> |---|---|---|---|
> | 11 | **신고·차단 팝업 + moderation 도메인** — 사유 7종(기타는 상세 필수), 차단은 멱등 | **신규**(테이블만 있고 도메인 없었음) | `1362fc1` |
> | 12 | **관심사·지역·소개 편집** — 관심사 4그룹 37종(최대 8), 지역 한/일 탭(최대 2곳), 소개 50자 | 기존 API 사용 | `b5f76fb` |
> | 13 | **친구 오늘의 포스트 팝업** — 카드 탭 시 포스트, 메시지 버튼으로 대화방 | **신규** `GET /friends/:id/today-post` | `b99045f` |
> | 14 | **시간 게이트 화면 분기** — 가든 전체 안내, 포스트·대화방 배너, 친구는 24시간 예외 | 기존 게이트 사용 | `a12a4db` |
>
> **이 구간에서 굳힌 원칙**
> - **문구가 아니라 코드로 저장한다** — 신고 사유(`ABUSIVE`), 관심사(`TRAVEL`), 지역(`KR_SEOUL`). 문구를 다듬거나 일본어를 붙여도 저장값이 흔들리지 않는다.
> - **권한 검사는 식별자 설계로 유도한다** — 친구 포스트 API의 `:id`를 userId가 아니라 **friendshipId**로 받아, "내 친구 관계인가" 검사가 자연스럽게 붙게 했다.
> - **신고와 차단의 부수효과를 동일하게** — 친구 해제 + 방 종료. 신고했는데 대화가 이어지면 신고한 의미가 없다.
> - **게이트 조회 실패 시엔 열린 것으로 본다** — 못 읽었다고 잠그면 서버가 허용하는 동작까지 막는다. 차단은 서버가 하고 클라는 안내만.
>
> **서버가 없어서 같이 만든 것 2개**: moderation 도메인, 친구 오늘의 포스트 API. 둘 다 01 문서에만 있고 미구현이었다.

### 2026-08-02(16) — 다국어 ①-2: 화면 전량 이전 완료 (ARB 378키)

첫 슬라이스(로그인·닉네임) 이후 남은 화면을 **6개 슬라이스로 나눠** 커밋했다.
한 번에 하지 않은 이유는 (15)에 적어 둔 그대로 — 회귀가 나면 어느 화면인지 바로 좁히기 위해서다.

| 슬라이스 | 대상 | 커밋 |
|---|---|---|
| ① | 달빛가든 · 댓글 시트 · 게이트 안내(`GateClosedView`/`GateBanner`) | `feat(l10n): 달빛가든…` |
| ② | 대화방 목록 · 채팅창 | `feat(l10n): 대화방 목록…` |
| ③ | 친구 · 오늘의 포스트 시트 · 프로필 · 편집 시트 3종 | `feat(l10n): 친구·프로필…` |
| ④ | 상점 6화면(루나상점·부스트·앨범/번역 패스·프라임·충전) | `feat(l10n): 상점 6화면…` |
| ⑤ | 신고·차단 팝업 · 하단 5탭 · 신청 상태 문구 | `feat(l10n): 신고·차단 팝업…` |
| ⑥ | `ProfileCatalog` 관심사 37종 · 지역 20곳 | `feat(l10n): ProfileCatalog…` |

**결과**: `app_ko.arb` / `app_ja.arb` 각 **378키**(양쪽 동수). `flutter analyze lib` 0건, 테스트 통과.

**모델·enum에 박혀 있던 문구를 어떻게 뺐나** — 이번 작업에서 제일 손이 많이 간 부분이다.
문구를 들고 있던 자료구조들은 `BuildContext`를 알 수 없으니, **호출하는 화면이 `L10n`을 넘겨주는** 모양으로 바꿨다.

| 대상 | 전 | 후 |
|---|---|---|
| `StoreKind` | `label(kind)` / `description(kind)` | `label(l10n, kind)` / `description(l10n, kind)` |
| `LunaProduct` | `String get optionLabel` | `String optionLabel(L10n)` |
| `ReportReason` | `enum illegalAd('ILLEGAL_AD', '불법 광고…')` | `enum illegalAd('ILLEGAL_AD')` + `label(L10n)` |
| `ChatRequest` | `String get sentStatusLabel` | `String sentStatusLabel(L10n)` |
| `InterestItem` / `InterestGroup` | `(code, label, icon)` / `(title, icon, items)` | `(code, icon)` / `(code, icon, items)` |
| `MainBottomNav.items` | `static const <(IconData, String)>[…]` | 아이콘 const 리스트 + `_labels(L10n)` |

**서버에 저장되는 값은 전부 코드**(`ReportReason.code`, `user_interests.code`, `user_regions.code`)라
문구만 떼어내도 **기존 데이터에 아무 영향이 없다.** 처음부터 코드로 저장해 둔 게 여기서 값을 했다.

**겪은 것들**
- `const` 맵/레코드는 `invalid_constant`가 아니라 **`non_constant_map_key` / `non_constant_record_field`** 로 뜬다.
  자동 스크립트가 `invalid_constant`만 보고 있어서 이 둘은 손으로 풀어야 했다(가든 필터 맵, 하단 탭 리스트).
- `_preview`·`_timeAgo`·`_benefits`·`_discountBadge` 같은 **static/헬퍼 메서드**도 `L10n`을 인자로 받게 바꿨다.
- `interests_edit_sheet`의 펼침 상태 `Set`이 **그룹 제목 문자열을 키로** 쓰고 있었다. 제목이 언어를 타면
  언어를 바꿀 때 펼침이 초기화되므로 `group.code`로 바꿨다.
- 스타일이 다른 `TextSpan`으로 쪼개진 문구는 합칠 수 없어 prefix/suffix 키로 남겼다
  (`"지금 접속 중 " + "N명"`, `"{국가}" + "의 주요 지역"`, `"루나 " + "N" + " 개"`).
  셋 다 한·일 어순이 같아 문제가 없음을 확인하고 둔 것이다. **어순이 다른 문구였다면 placeholder로 합쳐야 한다.**

**아직 한국어로 남은 것** — 의도적으로 남긴 것과 ②단계 대상이 섞여 있다.
- 그대로 둘 것: 국기 이모지(`🇰🇷`/`🇯🇵`), `—`, ` · ` 구분자, `debugPrint` 로그(개발자용)
- ②단계 대상: **프로바이더·네트워크 계층의 에러 문구 9개**
  (`dio_client` 4, `chat_provider` 2, `onboarding_provider` 2, `session_provider` 1).
  이 계층은 `BuildContext`가 없어 `L10n.of(context)`를 쓸 수 없다. 억지로 전역 인스턴스를 두기보다,
  **프로바이더는 코드를 반환하고 화면이 문구로 바꾸는** 정공법으로 간다 — 서버 `ErrorCode` 세분화와 같은 작업이라 ②단계에서 함께 처리한다.

**검증**
- `test/l10n_test.dart` 신설 — 화면을 띄우지 않고 `L10n.delegate.load()`로 두 언어를 만들어 검사한다.
  대표 25개 키가 **한·일이 같지 않은지**(같으면 번역이 빠져 폴백된 것), placeholder가 실제로 값을 끼워 넣는지,
  모델·enum 라벨이 언어를 따라가는지, 카탈로그 **전 항목**에 일본어가 있는지, 모르는 코드가 와도 코드 그대로 보여주는지.
- 에뮬레이터를 `ja-JP`로 놓고 실제 확인 — 로그인·홈·게이트 배너·하단 5탭·프로필 모두 일본어.
  프로필의 관심사 칩이 서버가 준 코드(`PHOTO`/`TRAVEL`)를 `写真`/`旅行`으로 그리는 것까지 확인해
  **ProfileCatalog 이관이 실제로 동작함**을 봤다.

⚠️ **로그인 배경 이미지에 한국어가 구워져 있다.** 로고 아래 두 줄("밤에만 만나는 대화 / 오늘, 당신의 밤을…")이
그림의 일부라 일본어로 켜도 한국어로 남는다. 코드로는 못 고친다 — [08 체크리스트](08-assets-checklist.md)에
"글자 없는 배경으로 받을 것"으로 적어 뒀다.

**일본어 번역 품질**: 전부 초벌이다. 매칭 앱 문구는 뉘앙스가 매출로 이어지므로 **원어민 검수 전에는 확정이 아니다.**

### 2026-08-02(15) — 다국어 ①: l10n 뼈대 + 첫 슬라이스
**정한 것**
- **서버 메시지는 A안** — 서버는 코드만 주고 클라가 번역한다. (②단계에서 `ErrorCode` 세분화 예정)
- **언어는 기기 설정을 따른다.** 앱 안에서 고르는 설정은 아직 없다(필요해지면 `MaterialApp.locale`에 주입하면 되도록 자리만 열어 둠).

**뼈대**
- `flutter_localizations` + `intl` + `generate: true`, `l10n.yaml`(template = `app_ko.arb`, 클래스명 `L10n`).
- 원문은 **한국어**. `app_ja.arb`에 키가 없으면 한국어로 폴백되므로 번역이 덜 끝나도 앱이 안 깨진다.
- ⚠️ **지원하지 않는 언어(영어 등)가 일본어로 떨어지는 함정** — 기본 동작이 `supportedLocales.first`인데 그게 알파벳순이라 `ja`였다. 영어 기기 사용자가 일본어를 보게 된다. `localeResolutionCallback`으로 **한국어 폴백**을 못박았다(함정 #22).

**첫 슬라이스**: 로그인 + 닉네임 화면(문구 14개). 뼈대가 실제로 도는지 확인하는 용도.
- 옮기면서 걸리는 건 대부분 `const` — `const Text('...')`가 `Text(l10n.x)`가 되면서 상위 `const`를 풀고 하위에 다시 붙여야 한다. 기계적이지만 파일마다 손이 간다.
- 기존 위젯 테스트가 한국어 문자열을 직접 검사하는데, **폴백 검증 역할을 겸하게** 두고 주석으로 의도를 남겼다.

**검증**: 에뮬 앱별 언어를 일본어로 바꿔(`cmd locale set-app-locales`) 실제 전환 확인 — 옮긴 문구는 일본어, 아직 안 옮긴 문구는 한국어로 남아 진행 상황이 눈에 보인다.

**남은 규모**: 클라 462개 중 14개 완료. 서버 54개는 ②단계.

**정한 작업 방식**(이후 슬라이스에 계속 적용)
- **화면 단위로 나눠 커밋한다.** 한 번에 하면 diff가 수천 줄이라 회귀가 나도 원인을 못 찾는다.
- **치환 변수는 문자열 이어붙이기 대신 ARB placeholder로.** 일본어는 어순이 달라(`남은 3일` → `残り3日`) 조각으로 나누면 번역이 불가능해진다.
- **국기 이모지·`—` 같은 기호는 그대로 둔다.** 언어 중립이라 번역 대상이 아니다.
- **`const` 손질은 스크립트로.** `build` 본문에 `l10n` 참조가 있으면 지역변수를 넣고,
  analyze의 `invalid_constant` 위치에서 위로 올라가며 가장 가까운 `const`를 지운다.
  `const` 제거는 컴파일을 깨지 않아 반복해도 안전하다. (홈 화면에서 37개 오류가 한 번에 정리됨)
- **`build`가 아닌 메서드에도 `l10n`이 필요할 수 있다**(다이얼로그를 띄우는 `_edit` 등). 스크립트가 못 잡으므로 analyze 오류로 확인해 수동 삽입.
- **`ProfileCatalog`의 데이터 라벨(관심사 37종·지역 20곳)도 ARB에 넣는다.**
  UI 문구가 아니라 데이터 라벨이라 `InterestItem.labelJa` 필드를 더하는 선택지도 있었지만,
  **번역 자원이 두 곳으로 갈라지는 걸 막는 쪽**을 택했다. 나중에 서버 카탈로그 API로 옮기게 되면 그때 함께 이동하면 된다.

### 2026-08-02(14) — 시간 게이트 화면 분기 (기획서 화면 전부 완료)
서버는 이미 막고 있었지만 클라는 **에러 메시지로만** 알려주고 있었다. 이제 화면이 상태를 설명한다.

**막히는 범위가 기능마다 달라 두 가지 모양을 썼다.** 서버 코드를 확인해 실제 차단 지점에 맞췄다.
| 탭 | 서버가 막는 것 | 화면 |
|---|---|---|
| 달빛가든 | **피드·좋아요·스킵·댓글 전부** | 전체를 안내 화면으로 대체 + 카운트다운 |
| 포스트 | 사진 등록·공유만(하루 한 마디는 허용) | 배너 + 촬영 버튼 비활성(`canAddPhoto`에 `gateOpen` 포함) |
| 대화방 | 대화 신청·수락·**MATCH 방 전송만** | 배너 — "친구와의 대화는 언제든 가능해요" |
| 친구·프로필·상점 | 없음(24시간) | 그대로 |

**설계 판단**
- **게이트 판정은 서버에만 묻는다**(`/system/gate`). 기기 시계가 틀릴 수 있어서다(01 공통 규약).
- **조회에 실패하면 열린 것으로 본다.** 게이트를 못 읽었다고 화면을 잠그면 서버가 허용하는 동작까지 막힌다. 실제 차단은 어차피 서버가 하므로 클라는 안내 역할만 한다.
- **개방 시각에 스스로 다시 물어본다.** 앱을 켜 둔 채 17시를 맞아도 화면이 따라오도록 `nextOpenAt`에 타이머를 걸었다(서버 시계와 몇 초 어긋날 수 있어 여유를 둠).

**검증**: 개방 시각을 23시로 미뤄 게이트를 닫고(`--app.gate.open-hour=23`) 확인 — 가든 안내 화면 + **"3시간 54분" 카운트다운**, 포스트 배너 + PASS 표시 유지 + 촬영 버튼 비활성, 대화방 배너, **친구 탭은 배너 없음**.

### 2026-08-02(13) — 친구 오늘의 포스트 팝업
**서버도 없었다** — `GET /friends/:id/today-post`는 01 문서에만 있고 미구현이었다.

- **`:id`를 friendshipId로 잡았다.** `DELETE /friends/:id`와 같은 규칙이고, 무엇보다 **친구 관계 당사자인지 확인하는 검사가 자연스럽게 붙는다** — userId를 받으면 남의 포스트를 임의로 들여다볼 수 있는지 따로 막아야 한다.
- 응답은 피드 카드와 같은 재료(사진·하루 한마디·좋아요·댓글·PICK·접속)로 구성. 조회는 가든의 `selectPhotoKeys`·`countComments`를 재사용하고, 포스트 본문만 `FriendMapper.selectTodayPost`를 새로 만들었다(`published_at IS NOT NULL`이라 **공유한 것만** 보인다).
- 클라: 친구 카드를 누르면 **대화방 대신 포스트 팝업**이 뜨고, 그 안의 메시지 버튼으로 대화방에 간다. 공유 전이거나 오류일 때도 메시지 버튼은 남긴다(대화는 여전히 걸 수 있어야 하므로).

**검증**(API 4케이스 + UI): 정상 조회 · 친구가 아직 공유 전 404("친구가 아직 오늘의 포스트를 공유하지 않았어요") · 없는 friendshipId 404 · **남의 친구관계 id로 조회 403**. 에뮬에서 카드 탭 → 팝업(닉네임·나이·국기·한마디·좋아요/댓글·메시지) 확인.

### 2026-08-02(12) — 관심사·지역·소개 편집
**서버는 이미 다 있었다** — `PUT /me/interests` `/me/intro` `/me/regions`가 온보딩 때 만들어져 있었고, 클라에만 호출부와 화면이 없었다.

- **관심사 시트**(화면 22) — 4그룹 37종, 접이식. 최대 8개, 선택 칩·그룹별 개수 배지·전체 초기화.
- **지역 시트**(화면 24) — 한/일 국가 탭으로 목록을 바꾸고 **선택은 국가를 넘나들며 누적**된다(최대 2곳). 시안은 국가 하나를 고르는 흐름처럼 보이지만 저장 구조가 2곳이라 이렇게 풀었다.
- **소개 한마디**(화면 23) — 50자 다이얼로그.
- 프로필 섹션의 `+` 아이콘을 **연필로 바꾸고** 각 편집에 연결했다(추가가 아니라 교체이므로).

**설계 판단**
- 관심사·지역도 **코드로 저장**한다(`TRAVEL`, `KR_SEOUL`). 신고 사유와 같은 이유 — 문구가 바뀌거나 일본어가 붙어도 저장값이 흔들리지 않는다. 지역 코드에 국가 접두사를 둬서 목록을 국가별로 나눌 수 있게 했다.
- 카탈로그는 **클라 상수**(`ProfileCatalog`)로 뒀다. 서버가 아직 목록을 안 내려주고, 선택지가 자주 바뀔 성격이면 나중에 API로 옮겨도 저장된 코드는 그대로 쓸 수 있다.
- 프로필 칩은 이제 코드가 아니라 **표시명**을 그린다. 카탈로그에 없는 코드는 코드 그대로 보여준다(구버전 데이터 대비).

**검증**(에뮬): 관심사 2종 선택 → 저장 → DB에 `TRAVEL`/`PHOTO`, 프로필에 "사진·여행" 표시. 소개 50자 카운터 동작 후 저장. 지역은 한국 서울 + 일본 도쿄를 고르고 **3번째 선택이 최대 2곳 제한으로 막히는 것**까지 확인, DB에 `KR_SEOUL`/`JP_TOKYO` 저장.

### 2026-08-02(11) — 신고·차단 팝업 + moderation 도메인
**서버가 아예 없었다.** 테이블(`reports`/`blocks`)만 V1에 있고 도메인은 미구현이었다(`existsBlockOrReport`로 읽기만 하고 있었음). 그래서 서버부터 만들었다.

- `POST /reports` — 사유를 **코드**로 받는다(`ILLEGAL_AD`/`ROMANCE_SCAM`/`SEXUAL_DEEPFAKE`/`ABUSIVE`/`COERCION`/`PRIVACY_LEAK`/`OTHER`). 화면 문구가 바뀌어도 저장값이 흔들리지 않게 하려는 것. `OTHER`는 상세를 필수로 받아 `reason: detail`로 합쳐 저장.
- `POST /blocks` — `INSERT IGNORE`로 **멱등**. 이미 차단한 상대여도 성공으로 처리하고 부수효과만 다시 보장한다.
- **신고와 차단의 부수효과를 동일하게** 했다 — 친구 해제 + 살아있는 방 종료(MATCH·FRIEND 모두) + 상대에게 소켓 통지. 신고했는데 대화가 계속 이어지면 신고한 의미가 없기 때문.

**클라**: 신고 팝업(사유 7종, 기타 선택 시 상세 입력이 나타나고 비어 있으면 버튼 비활성), 차단 팝업(효과 2가지 안내). 채팅창 메뉴의 항목만 있던 두 개를 연결하고, 성공하면 방이 종료되므로 화면을 닫는다.

**검증**
- API: 자기 자신 신고 400 · 신고 후 친구 0·방 0 · 신고한 상대에게 대화 신청/친구 요청 차단 · 중복 차단 200.
- UI(에뮬): 사유 7종 표시 → 선택 시 버튼 활성 → "기타" 선택 시 상세 입력 등장 → 신고 실행 후 채팅창 닫히고 목록에서 사라짐. DB에 `ABUSIVE` 코드 저장 확인. 차단도 동일 확인.

**메모**: 팝업에서 뒤로가기를 누르면 키보드가 아니라 다이얼로그가 닫힌다(Android 기본 동작). 상세 입력 중 키보드를 닫으려면 화면 빈 곳을 눌러야 한다 — 추후 다듬을 여지.

> **싱크 요약 ① — friend 도메인 ~ 인수인계 정리** (`0b928b0` → `1271318`)
> 이날 커밋 `0b928b0` → `1271318` 사이에 **남아 있던 서버 도메인과 화면을 모두 끝냈다.**
>
> | 순서 | 한 일 | 커밋 |
> |---|---|---|
> | 1 | 문서 체크박스 정리(실제보다 뒤처진 항목 정정) + **friend 도메인 + 친구 탭**(V5 양방향) | `57411f6` |
> | 2 | **스케줄러 1차** — 게이트 개폐 · 지난 영업일 정리 · presence 청소 | `b9bd426` |
> | 3 | **채팅 보관 정책 확정 + 메시지 FIFO 삭제**(매칭 30일 / 친구 1년) | `b5f2e08` |
> | 4 | **채팅 시간 게이트 서버 강제**(친구 방은 24시간 예외) | `8143c52` |
> | 5 | **store(BM) 도메인 + V6** — 상점·구독·엔티틀먼트·부스트 | `a574706` |
> | 6 | 미사용 더미 리소스 정리 + **리소스 체크리스트(08)** 신설 | `2bb3d4c` |
> | 7 | **BM 화면 6종(25~30)** + 서버 시각 파싱 버그 수정 | `9cf3dec` |
> | 8 | **포스트 등록창 BM 연동 + 홈 PASS** | `1271318` |
>
> **이날 확정된 정책**: 채팅 보관 = 방 타입 기준(매칭 30일 / 친구 1년, 끊은 친구 방도 FRIEND 기준) ·
> `ended_at+30분`은 삭제가 아니라 표시 규칙(현재 미구현) · 운영시간은 서버가 강제.
>
> **이날 잡은 큰 버그 3건**: 채팅 시간 게이트 누락(낮에도 방 생성됨) ·
> 서버 시각을 기기 로컬로 해석해 9시간 밀림(채팅 시각도 영향) · 릴리즈 APK 인터넷 권한 누락.

### 2026-08-02(10) — 릴리즈 APK 인터넷 권한 수정 + 인수인계 문서 정리
- **`INTERNET` 권한을 main 매니페스트에 추가**. Flutter 템플릿이 debug/profile에만 넣어 주기 때문에, 그대로 두면 **릴리즈 빌드만 네트워크가 전부 막힌다**(디버그로는 멀쩡해서 안 드러남). 릴리즈 APK를 실제로 빌드해 병합 매니페스트에 권한이 들어간 것까지 확인했다.
- 인수인계 문서 보강: **§2-4 낮에 개발할 때**(게이트 우회·배치 수동 실행·결제 mock), **§2-5 실기기에서 확인하기**(USB adb reverse / LAN IP + 방화벽) 절 신설.
- 함정 #18~21 추가 — 서버측 검사의 필요성, 릴리즈 인터넷 권한, MariaDB 다중테이블 DELETE + LIMIT 불가, `@Transactional` self-invocation.

### 2026-08-02(9) — 포스트 등록창 BM 연동 + 홈 PASS 표시
**한 일**(기획서 화면 6 기준)
- 상단: **Prime 배지**(누르면 프라임 화면) + **실제 루나 잔액**(누르면 루나상점). 잔액은 그동안 `—`로 비어 있었다.
- 사진 위 **앨범 패스 배지** — 남은 기간과 "최대 N장 등록 가능". 보유 중일 때만 뜬다.
- **부스트 버튼** — 평소엔 보유 매수, 사용 중이면 `부스트 사용 중 59:54`처럼 **1초 단위 카운트다운**. 누르면 부스트 화면.
- 등록 남은시간 **"PASS"** 표시는 이미 `uploadUnlimited` 기준으로 있었고, 서버 판정이 엔티틀먼트로 바뀌면서 자동으로 정확해졌다.

**연결 하나 추가**: 앨범 패스를 사면 등록 규칙(사진 장수·시간 제한)이 달라지는데 판정은 서버가 한다. 그래서 홈에서 `walletProvider`를 지켜보다 **패스 보유 여부가 바뀌면 포스트 상태를 다시 읽는다**. 안 그러면 패스를 사고도 화면이 예전 규칙 그대로였다.

**검증**(에뮬): Prime 배지 · 루나 920 · 등록 남은시간 **PASS** · 앨범패스 배지(60일 남음 · 최대 8장) · 부스트 보유 13매 → 사용 후 **부스트 사용 중 59:54** 카운트다운 정상.

### 2026-08-02(8) — BM 화면 6종(25~30) + 서버 시각 파싱 버그 수정
**한 일**
1. **기획서 실제 가격표를 서버 설정에 반영** — 지금까지 `app.store.*`는 잠정값이었다. Plan_2 화면 25~30을 읽어 그대로 옮겼다.
   - 부스트: 포스트 5매 400 / 10매 640, 스포트라이트 5매 500 / 10매 800 (1매 = 1시간)
   - 패스: 앨범·번역 각 7일 250 / 30일 800
   - 충전팩: 200 / 1000(900+100) / 5000(4250+750) / 10000(8000+2000) / 25000(17500+7500)
   - 프라임: 1개월 30일 · 6개월 180일, 혜택 = 앨범패스 + 포스트부스트 10매 + 스포트라이트 5매 + 대화신청 무제한
2. **화면 6종** — 파일은 5개다. 부스트(28)는 포스트/스포트라이트가 같은 구조라 `kind`로, 패스(29·30)도 문구만 달라 한 화면을 공유한다.
3. **프로필에 진입점** — 보유 루나 + 루나상점 버튼 + 부스트 바로가기 2개. 프리미엄 배너의 "자세히 보기"가 프라임 화면으로 연결된다.

**설계 판단**
- **화면에 가격을 적지 않았다.** 전부 `GET /store/products`에서 온다. 할인 배지(`20% 할인`)도 하드코딩이 아니라 **단가를 비교해 계산**하므로 가격이 바뀌면 배지도 따라간다.
- 시안은 라이트 테마지만 앱이 **다크 고정**이라 톤만 옮겼다(프로필 화면과 같은 판단 — 04 미결 #4).
- 충전팩·프라임의 **현금 가격은 표시하지 않는다.** 스토어 SDK가 주는 현지 가격이 권위인데 계정이 없어 아직 못 받는다. 자리만 비워 뒀다.

**발견·수정한 버그(앱 전체 영향)**
부스트 "1시간 남음"이 **"9시간 32분 남음"**으로 표시됐다. 서버는 **KST 기준 naive ISO-8601**(`2026-08-02T14:44:32`, 오프셋 없음)을 주는데, `DateTime.parse`가 이를 **기기 로컬 시간대**로 해석한다. 에뮬레이터가 GMT라 9시간이 그대로 밀렸다.
→ `core/util/server_time.dart`의 `parseServerTime()`으로 **오프셋이 없으면 KST로 못박아 해석 후 로컬 변환**. 채팅 시각·구독 만료·패스 잔여기간 등 **모든 파싱 지점**에 적용했다(채팅 메시지 시각도 같은 이유로 어긋나 있었다 — BM 이전부터 있던 문제).

**검증**(에뮬): 루나 부족 시 구매 실패 → 충전(320→1320) → 부스트 구매(1320→920, 보유 13매) → 사용 중 **29분 남음** 정상 · 앨범 패스 이용 중/남은 61일/연장 버튼 · 프라임 현재 적용 중(남은 29일, 갱신 안 함) + 혜택 4종.

**남은 것**: 실제 스토어 결제창(`in_app_purchase`) 연동은 계정 발급 후. 지금은 개발용 `dev-` 토큰으로 서버 검증을 태운다.

### 2026-08-02(7) — 미사용 더미 리소스 정리 + 리소스 체크리스트
- 참조가 끊긴 더미 이미지 6장 삭제(`avatar1~3`, `garden_sample`, `post_sample`, `profile_photo`). 정적 UI 시절 넣었던 것으로, 해당 화면들이 서버 실데이터로 전환되며 안 쓰이게 됐다. 736KB → 440KB.
- 남은 4장(로그인·온보딩 배경)도 **기획서에 딸려온 임시본**이라 교체 대상이다.
- [08 리소스 체크리스트](08-assets-checklist.md) 신설 — 앱 내 이미지·아이콘·스플래시·BM 화면용·스토어 등록용을 **규격까지 적어** 디자이너에게 그대로 전달할 수 있게 했다.
- 확인된 미비: **앱 아이콘이 Flutter 기본 그대로**, 스플래시 없음, 빈 상태 일러스트 없음, 국기는 이모지 렌더링.
- ⚠️ 남은 4장은 출처가 불명확하다 → **출시 전 라이선스 확인 또는 교체 필요**.

### 2026-08-02(6) — store(BM) 도메인 + V6
**한 일**
1. **V6 마이그레이션** — `subscriptions`(부분 유니크로 ACTIVE 1개 보장) · `user_entitlements` · `boost_inventory` · `boost_activations` · **`store_purchases`(설계엔 없던 표 — 영수증 멱등의 저장소)**. `luna_transactions.reason`에 `BUY_BOOST/BUY_ALBUM_PASS/BUY_TRANSLATE_PASS` 추가.
2. **store 도메인** — 카탈로그 / 지갑 / 루나 개별구매 / 부스트 사용(1시간) / 프라임 구독 / 영수증 검증 / 자동갱신 해지.
3. **혜택 판정 일원화** — `EntitlementService`를 만들어 post·garden·chat이 쓰던 **임시 `users.is_premium` 판정을 교체**. 가든 Pick Point는 이제 `boost_activations` 기준, 포스트 무제한은 앨범패스, 대화신청 무제한은 `UNLIMITED_CHAT_REQ`.
4. **스케줄러 3차** — 만료된 구독·엔티틀먼트·부스트 정리(10분 주기).

**설계 판단**
- **가격·구성은 전부 설정**(`app.store.*`)에 뒀다(01 §1.8 "코드 하드코딩 금지"). BM 최종안이 오면 yml만 바꾼다.
- **`user_entitlements`는 (user_id, kind) PK**로 잡았다. 02 문서는 id를 PK로 그렸지만 "같은 kind 활성 1개"라는 제약을 구조로 보장하려면 이쪽이 맞다. 연장은 UPSERT — 살아 있으면 남은 기간에 더하고, 만료됐으면 지금부터 다시 센다.
- **`store_purchases`를 새로 만들었다.** 01 문서가 "purchaseToken 저장 → 중복 지급 방지"를 요구하는데 저장할 표가 설계에 없었다. 토큰이 길어 인덱스가 안 걸리므로 SHA-256 해시에 유니크를 건다.
- **웹훅은 받되 상태를 바꾸지 않는다.** 서명 검증 키가 없는데 본문을 믿으면 아무나 남의 구독을 조작할 수 있다. 200으로 받고 로그만 남긴다(스토어 재전송 방지).
- 영수증 실검증은 `MockReceiptVerifier`(local 전용, `dev-` 토큰만 통과)로 대체 — MockAuthProvider와 같은 패턴.

**검증**(API 14케이스 + 도메인 연동 3건)
- 카탈로그/지갑 · 루나 부족 시 구매 실패 · **같은 영수증 재전송에도 루나 550 유지(멱등)** · 위조 영수증 400 · 부스트 구매/사용/중복사용 409/재고없음 409 · 프라임 구독 시 권리 4종+부스트+보너스 루나 지급 · **중복 구독 409** · 앨범패스 연장(9/1 → 10/1) · 자동갱신 해지 후 `prime=true, autoRenew=false`.
- 만료 배치: 부스트 1→0, 만료 권리 4→3, 유효 구독 유지.
- 연동: 부스트 켠 사용자만 **`pick=true`, score 80**(Pick 50+Online 10+Recency 20), 나머지 20. 프라임 계정은 무료 쿼터를 넘겨 3건을 신청해도 **루나 320 → 320(무차감)**.

**남은 것**: 영수증 실검증·웹훅 서명(스토어 계정 필요), 구독 자동갱신, BM 화면 6종.

### 2026-08-02(5) — 채팅 시간 게이트 서버 강제
**배경**: post·garden 서비스에는 `requireGateOpen()`이 있는데 **chat에만 빠져 있었다**(설계가 아니라 누락). 클라가 화면을 가리는 것만으로는 규칙이 아니다 — API를 직접 호출하면 그만이라 **낮에도 대화 신청→수락으로 방이 만들어졌다**. 06시 일괄 종료가 뒤늦게 치워주기 때문에 겉보기엔 정상처럼 보였다.

**적용 지점** (친구는 24시간 예외)
| 동작 | 게이트 |
|---|---|
| 대화 신청 / 수락 | 막음 |
| 메시지 전송 | **MATCH만** 막음, FRIEND는 허용 |
| 거절 · 나가기 · 읽음 · 목록/친구 조회 | 막지 않음 — 이미 벌어진 일을 정리하는 동작이라 시간과 무관해야 한다 |

**검증**(낮 13시, 게이트 닫힘 상태에서): 대화 신청 409 · 목록/친구 조회 200 · **친구 방 전송 `CHAT_SENT_ACK`** · **매칭 방 전송 `ERROR`**. 매칭 방은 이제 API로 못 만들어 DB로 심어 확인했다.

**남은 것**: 클라 화면 분기(운영시간 밖 안내 화면·버튼 비활성). 지금은 서버가 막고 클라는 에러 메시지로만 보여준다.

### 2026-08-02(4) — 채팅 보관 정책 확정 + 메시지 FIFO 삭제
**정한 것** (미결로 남아 있던 두 건)
1. **보관 기간은 방 타입 기준** — 매칭 30일 / **친구 1년**. 친구를 끊어 `ENDED`가 된 방도 `type=FRIEND`라 1년을 그대로 받는다. 상시 대화방인데 한 달 만에 사라지면 취지와 어긋나고, 무기한 보관은 용량이 무한히 늘고 보관 기간을 개인정보처리방침에 못 쓴다 → 중간값.
2. **`ended_at+30분`은 표시 규칙이지 삭제가 아님** — docs/02 §4 문구가 잘못이었다(§1.5가 이미 "별개"라고 못박고 있었음). `chat_messages`가 `chat_rooms`에 `ON DELETE CASCADE`라 방을 지우면 메시지까지 사라져 보관 정책과 충돌한다. **30분 잔류 UX는 미구현**(목록 쿼리가 `ACTIVE`만 봐서 즉시 사라짐)으로 명시하고 넘어감.

**구현**: `app.chat.retention-days: 30` / `retention-days-friend: 365` / `retention-batch-size: 1000`. 06:20 배치.
- 다중 테이블 DELETE는 MariaDB에서 LIMIT을 못 쓰므로 **id를 먼저 뽑아(오래된 순) 나눠 삭제**한다.
- `@Transactional`은 프록시라 같은 빈 안에서 호출하면 안 먹는다 → 배치 단위를 `MessageRetentionPurger`로 분리.

**검증**: 매칭 방에 20/40일, 친구 방에 40/200/400일 메시지를 심고 실행 → 매칭 40일과 친구 400일만 삭제(2건), 나머지 유지. **ENDED 친구 방**에 100/400일을 심고 재실행 → 400일만 삭제(1건)로 **끊은 친구 방도 1년 기준** 확인.

**문서**: 01 헤더 · 02 §1.5/§1.6/§4 · 04 미결표 · 05 배치표 갱신.

### 2026-08-02(3) — 스케줄러 1차
**한 일**
1. **17:00 개방 / 06:00 종료** — 종료 시 매칭 대화방을 일괄 `ENDED` 처리하고 참여자에게 `ROOM_STATE(ended)`, 접속자 전체에 `SYSTEM_CLOSE` 브로드캐스트. **친구 방(`type=FRIEND`)은 제외**.
2. **06:05 지난 영업일 정리** — `post_photos`(+스토리지 파일) · `post_stats` · `feed_skips` · `daily_usage` 삭제.
3. **presence 인메모리 청소**(5분) — Redis면 TTL이 하지만 인메모리 맵은 계속 쌓이기만 했다.
4. **개발용 수동 실행 엔드포인트** — `POST /internal/scheduler/{gate-close,daily-cleanup}`. `app.scheduler.dev-trigger-enabled=true`(local만).
5. docs/05의 배치 시각표가 **18:00/05:00 옛 값**이라 17:00/06:00으로 정정.

**설계 판단**
- **posts는 전부 지우지 않고 사용자별 최신 1건을 남긴다.** 하루 한 마디(`one_liner`)가 posts row에 있고 `getOrCreateTodayPost()`가 이전 row에서 값을 이어받는다. 다 지우면 "하루 한 마디는 유지"(기획서 3-1)가 깨진다.
- **사진은 스토리지 파일 → DB 행 순서로 지운다.** 반대로 하면 행만 사라지고 파일이 고아로 남는다. 파일 삭제 실패는 로그만 남기고 계속 진행(파일 하나 때문에 배치를 멈추지 않는다).
- **정리 배치는 06:05**. 06:00 종료와 같은 시각에 돌리면 `currentSessionDate()`가 막 넘어가는 순간과 부딪힌다.
- cron은 `app.scheduler.*`로 설정하되 **`app.gate.*`와 같은 값이어야 한다**(판정과 배치가 두 곳에 있음). 이 중복은 docs/05에 명시해 뒀다.

**검증**(수동 트리거 + DB 대조)
- 매칭방 ACTIVE 1 → 0, **친구방 ACTIVE 1은 그대로 유지**.
- 사진 6 → 0(스토리지 파일도 삭제, 실패 0) · 스코어 6 → 1(당일만) · posts 08-01 5 → 3(08-02 row가 있는 2명분만 삭제) · `one_liner` 보유 row 5건 유지.

**하지 않은 것 — 문서 충돌 발견**
`ended_at+30분` 지난 방/메시지 정리는 **넣지 않았다**. docs/02에 상충하는 두 문장이 있다.
- §4: "`ended_at+30분` 지난 대화방/**메시지** 정리"
- §1.5: "방이 ENDED되면 예전 방은 이력으로만 남음(**메시지도 그대로 30일 보관 정책을 따름**)"

`chat_messages`는 `chat_rooms`에 `ON DELETE CASCADE`라 방을 지우면 메시지가 함께 사라진다 → 30일 보관 확정과 직접 충돌. 게다가 방 목록 쿼리는 이미 `status='ACTIVE'`만 보므로 종료 방은 바로 사라진다(30분 잔류 UX는 애초에 구현돼 있지 않음). **파괴적인 쪽을 임의로 고르지 않고 남겨 둠** — 30일 FIFO를 정할 때 같이 정리할 것.

### 2026-08-02(2) — friend 도메인 + 친구 탭 실연동 (V5)
**한 일**
1. **문서 체크박스 정리** — docs/04에서 실제보다 뒤처져 있던 항목 정정(Riverpod·go_router 도입, 서버 스캐폴딩, 소셜 인증/REST/WebSocket, Redis 옵션 구성은 이미 완료였음). 반대로 미완료인데 묶여 있던 것(시간 게이트 UI, S3 실연동, 스케줄러)은 분리해 남겼다.
2. **V5 마이그레이션** — `friendships`를 양방향으로 재생성(requester/addressee/status/pair_key/accepted_at). V1의 단방향 설계는 한 번도 동작한 적이 없어 비어 있으므로 DROP 후 재생성.
3. **서버 friend 도메인** — 요청/수락/거절/취소/삭제, 필터(성별·나이대·국가) 친구 목록(+프레즌스), 최대 친구 수 검사.
4. **클라 친구 탭 실연동** — 목록(접속 상태·필터 칩), 받은 요청 카드 수락/거절, 친구 카드 → 상시 대화방, 길게 눌러 삭제. 친구 요청 진입점은 **채팅창 팝업 메뉴**.
5. **소켓 opcode 추가** — `FRIEND_REQ_INCOMING`, `FRIEND_STATE`.

**설계 판단**
- **상시 대화방**: 수락하면 `chat_rooms.type=FRIEND` 방이 생긴다. 단, 이미 살아있는 MATCH 방이 있으면 **새로 만들지 않고 FRIEND로 승격**한다. `active_pair_key`가 유니크라 같은 페어의 방을 새로 못 만들기도 하고, 나누던 대화를 이어가는 편이 자연스럽다. 대화방 목록에서는 **친구 배지**로 구분.
- **거절/취소/삭제는 행 삭제**. status에 REJECTED가 없는 스키마라 상태값으로 남길 수 없고, 지워야 나중에 다시 요청할 수 있다.
- **최대 친구 수는 설정으로** (`app.friend.max-count: 20`, `max-count-premium: 30`). 기획서에 20과 30이 함께 적혀 있어 확정 전까지 값만 바꾸면 되게 뺐다. 수락 시 **양쪽 모두** 슬롯을 검사한다(요청 시점엔 여유가 있었어도 그 사이 찼을 수 있음).

**검증**
- API 13케이스 통과: 요청 · 중복 차단 · 받은 목록 · 남의 요청 수락 시도(403) · 수락(방 생성/승격) · 양쪽 목록 · 대화방에 FRIEND 방 · 필터(국가/나이) · 이미 친구인데 재요청(409) · 자기 자신에게 요청(400) · 삭제 후 관계와 방 모두 정리됨.
- 에뮬 2대 UI: A 채팅창 메뉴에서 친구 요청 → **B 친구 탭에 실시간 카드** → 수락 → 양쪽 친구 목록·온라인 표시 → A 대화방의 해당 방이 **친구 배지로 승격** → 친구 카드로 상시 대화방 진입·전송 → 삭제 시 **B 쪽도 즉시 반영**.

**남은 것**: `GET /friends/:id/today-post`(친구 오늘의 포스트 팝업) 미구현.

### 2026-08-02 — 새 기기(랩탑) 환경 재현 + 홈 화면 빈 사진 버그 수정
**한 일**
1. **새 Windows 기기에 전체 환경 세팅** — Flutter stable(3.44.6/Dart 3.12.2) + JDK 17(Temurin 17.0.19) + MariaDB 11.4.5(무설치 ZIP). 서버 기동 시 **Flyway V2·V3·V4 자동 적용**(v1 → v4, 19테이블) 확인.
2. **홈 화면 버그 수정** — 사진이 **0장인 계정에서 홈 탭이 빨간 에러 위젯**(`Invalid argument(s): 0`)으로 깨지던 것 수정.

**버그 상세**: `home_screen.dart`의 `build()`에서
```dart
final index = _index.clamp(0, _photos.length - 1);   // 사진 0장이면 clamp(0, -1) → ArgumentError
```
`index`는 `hasPhoto`인 가지에서만 쓰이는데 **계산 자체가 무조건 실행**돼서, 사진이 없으면 상한이 `-1`이 되어 던진다.
→ `final index = hasPhoto ? _index.clamp(0, _photos.length - 1) : 0;` 으로 수정.
같은 패턴인 `_delete()`(315행)는 앞에 `_photos.isEmpty` 가드가 있어 안전하다.

**왜 이전 기기에서 안 걸렸나**: 그쪽 테스트 계정은 이미 촬영→업로드를 마쳐 사진이 있었다. **신규 계정은 100% 재현**되므로 온보딩 직후 첫 홈 진입이 항상 깨지던 상태였다.

**검증**: 수정 후 `flutter analyze` 무경고 · `flutter test` 통과 · 에뮬에서 빈 상태 UI("달빛 아래의 지금을 포스트해 보세요") 정상 렌더 확인.

**환경 메모(이 기기에서 겪음)**
- Windows **개발자 모드 OFF면 `flutter pub get`이 실패**한다(`flutter_secure_storage` 등 플러그인이 심볼릭 링크 요구) → 기기당 1회 켜야 함. 06 문서에 반영.
- 호스트 메모리가 빠듯하면 에뮬 디스크 I/O가 포화되며 `screencap`·IME가 D상태(`balance_dirty_pages`)로 wedge된다. 화면이 프레임 갱신을 멈추고 `input text`가 먹지 않음(`mBoundToMethod=false`). **스냅샷 재시작으로는 안 풀리고 콜드 부팅**(`emulator -avd Pixel_10 -no-snapshot-load`)해야 복구. (함정 #15)

### 2026-08-01(5) — 대화방/채팅창 실연동 (chat + WebSocket) (`2886dd5`~`b6db067`)
**한 일**
1. **서버 chat 도메인 + WebSocket**(`2886dd5`) — V4(메시지 body 500자, `chat_rooms.type`, `daily_usage`), 대화 신청(무료 2회/일 → 이후 루나 5), 수락 시 방 생성(중복 방지), 소켓 봉투 `{op,seq,ts,data}`(AUTH/PING/ROOM_SUBSCRIBE/CHAT_SEND/CHAT_READ + 서버 푸시 CHAT_RECV·CHAT_SENT_ACK·UNREAD_COUNT·ROOM_STATE·CHAT_READ_RECEIPT·CHAT_REQ_INCOMING).
2. **클라 소켓 클라이언트 + 대화방/채팅창 연동** — `SocketClient`(AUTH·하트비트·지수 백오프 재연결), 대화방 목록(받은/보낸 신청, 미확인 배지), 채팅창(히스토리 REST + 실시간 소켓, 읽음 표시, 나가기), 달빛가든에서 대화 신청 다이얼로그.

**에뮬 2대 실검증**(Nari↔Suho): 신청 → 상대 실시간 수신 → 수락 → 방 생성 → **양방향 실시간 메시지** → 읽음(파란 ✓✓) → **목록 자동 갱신**(수동 새로고침 없이)까지 전부 확인.

**이번에 잡은 버그(중요)**
- `channel.ready`를 안 기다려 연결 실패 시 send가 **조용히 유실** → 타임아웃(10초) 붙이고 실패 시 재연결. 전송 실패는 스낵바 + 입력값 복구로 사용자에게 노출.
- 서버가 같은 세션에 **동시 write** 하며 세션이 깨짐 → `ConcurrentWebSocketSessionDecorator` 적용.
- AUTH_FAIL(액세스 토큰 만료) 무시하던 것 → **토큰 갱신 후 재연결**(`DioClient.refreshTokens()` 재사용).
- 재연결 후 상태 불일치 → **AUTH_OK 수신 시 방 목록 refresh + 방 재구독/재조회**.
- half-open 대비 90초 무수신 시 강제 재연결.
- (환경) 에뮬레이터 NAT가 소켓을 끊는 문제는 `adb reverse`로 우회 — 함정표 #12.

### 2026-08-01(4) — 달빛가든 도메인 + 화면 연동 (`9ad67c6`~`8ff267f`)
**한 일**
1. **IAP 문서 반영**(`9ad67c6`) — 결제는 `POST /store/purchases:verify`(서버 영수증 검증 + purchaseToken 멱등) + 스토어 웹훅 구조로 개편. IAP 대상은 루나 충전·프라임 구독만(루나 소비 상품은 내부 처리). LINE은 로그인용이지 결제 아님.
2. **서버 garden 도메인**(`55609c4`) — **V3: post_comments**(V1 설계 누락분) + Post Score(Pick·Online·Recency·Engage) 정렬, 차단/신고/스킵/필터 제외, 노출수 원자 증가, 좋아요·스킵·댓글·번역(패스스루).
3. **달빛가든 화면 연동**(`8ff267f`) — 피드 렌더, **필터 실제 동작**, 스포트라이트 토글, 스와이프 스킵, 좋아요, 댓글 시트. `AuthedImage` 공용 위젯 추출.

**검증**: 테스트 유저 3명 시드 → 피드 노출·스코어, 앱에서 좋아요(likes=1)·댓글(post_comments 저장)·스킵(다음 피드에서 제외), 노출 시 exposures 증가 — 전부 DB로 확인.

**메모**: Pick Point는 부스트 테이블(BM) 도입 전이라 **임시로 프리미엄 여부**로 대체 중. 시드 사진이 1px 투명 PNG라 피드 이미지가 검게 보이는 것은 데이터 문제(정상).

### 2026-08-01(3) — 홈 화면 post API 실연동 (`c47aced`)
**한 일**: 클라 post 데이터 레이어(DTO·PostApi·myPostProvider) + 홈 화면 전면 연동 —
사진 촬영(image_picker 카메라)→업로드→표시, 삭제, 좌우 탭 전환, 남은 시간("PASS" 포함),
하루 한마디 편집, 공유하기. 인증 이미지 로드용 `authHeadersProvider` 추가.

**검증**: 에뮬 카메라 촬영 → 서버 디스크 저장 + DB 반영 → 화면 표시까지 전 사이클 성공.

**함정 추가**: ① Windows에서 pub 캐시(C:)와 프로젝트(D:)가 다른 드라이브면 Kotlin 증분
컴파일이 깨짐(`different roots`) → `android/gradle.properties`에 `kotlin.incremental=false`.
② 로컬 스토리지 업로드 경로는 서버 작업디렉터리 기준이라 실제로는 `server/server/uploads/`.
③ 서버가 주는 이미지 URL은 **상대경로**(`/files?key=`)이고 **인증 헤더 필요** → baseUrl 접두 + headers.

**남은 것**: 루나 잔액·달 위상·좋아요/댓글 수치는 각 도메인(luna/garden) 구현 후 연결.

### 2026-08-01(2) — 프로필/홈 실데이터 + 서버 post 도메인 (`b9310ba`~`ac2ab64`)
**한 일**
1. **프로필/홈 화면 실데이터 연결**(`b9310ba`) — `GET /me` 기반. 프로필: 닉네임·나이·국가·프리미엄 배지, 사진 미등록 플레이스홀더, 관심사/소개/지역 빈 상태 안내, 당겨서 새로고침, **로그아웃 메뉴(계정 전환 테스트용)**. 홈: 이름·나이·국기.
2. **서버 post(오늘의 포스트) 도메인 구현**(`ac2ab64`) — V2 마이그레이션(`posts.window_started_at`, `replace_count`), `GateService.currentSessionDate()`(영업일 06시 롤오버), PostService/Controller 6개 엔드포인트.

**검증**: 프로필/홈에 실제 계정(Nari/23/KR) 표시. post API curl 전 구간 — 창 시작·남은시간 카운트다운, 업로드URL→사진등록, 한마디, 공유(published=true), **3장째 409**(일반 2장 제한).

**참고**: Windows 셸에서 curl로 한글 JSON을 보내면 인코딩이 깨져 500이 난다 → `python`으로 UTF-8 파일을 만들어 `--data-binary @file` 사용할 것(서버 버그 아님).

**남은 것**: post 화면(홈)의 사진/한마디/공유를 서버와 연결(현재 홈은 이름만 실데이터, 나머지 더미). garden/chat/friend/luna/store 도메인 미구현.

### 2026-08-01 — 로컬 풀스택 구동 + 첫 수직 슬라이스 (`eb6b335`~`431dae9`)
**한 일**
1. **기획 Plan_2 반영**(`eb6b335`, `deb9c27`) — BM 8장 신규(프라임/루나상점/부스트/앨범패스/번역패스), 운영시간 18~05 → **17~06**, 친구 **양방향** 확정. 문서 01·02·04·05 + 클라 `AppConfig`·로그인 문구 갱신.
2. **로컬 MariaDB 구축 + 서버 기동 성공**(`40d9130`, `eedfdd8`) — MariaDB 11.4.5 ZIP 설치, DB/계정 생성, Flyway V1 적용(17테이블), Spring Boot 8080 구동. 이 과정에서 **MariaDB 생성 컬럼 비호환 발견·수정**(함정 #2) + 서버 게이트 17/6 반영.
3. **클라 데이터 레이어 + 로그인/온보딩 실연동**(`431dae9`) — Riverpod+go_router(세션 기반 리다이렉트), DioClient(JWT 첨부·401 refresh 재시도), TokenStorage, auth/profile API·DTO, 서버 `MockAuthProvider` 추가.

**검증**: 에뮬 → 로컬 서버 → MariaDB. 로그인→닉네임(서버 중복검사)→출생년도→성별/국가→`POST /profile`→홈, DB row 확인(`Nari/2003/FEMALE/KR`), **앱 재시작 시 자동 로그인** 확인.

**결정**: 상태관리 **Riverpod + go_router** 확정. 대화 신청 일일 무료 **2회**(기획서 "1명"은 오기). 친구 = **양방향(상호 동의)**, 친구가 되면 **야간 게이트와 무관하게 24시간 상시 대화방**.

### 2026-07-28 — 서버 합류 + 로컬 빌드 환경 (`9fc8351`~`f2a22a1`)
- 서버 개발자(abombspy)가 **Spring Boot 초기 구현** 푸시(스택 확정: Spring Boot + MariaDB/MyBatis + Redis 선택, auth/profile 도메인, Flyway V1, 공통 인프라).
- 이쪽에서 JDK 17 + Gradle 래퍼로 **서버 컴파일 성공 검증**, [06 개발환경 문서] 작성.

### 2026-07-12·19 — 정적 UI 완성 (`c1de6cf`~`f7ce807`)
- 설계 문서 01~04, feature-first 스캐폴딩, 다크 테마, **화면 11개**(로그인·온보딩3·홈·달빛가든·대화방·채팅창·친구·프로필) + 메인 5탭 셸. 전부 에뮬레이터 검증.
- 채팅 보관 정책 확정: 서버 **30일 보관 후 오래된 순 삭제(FIFO)**, 클라는 UI에서만 삭제.

---

## 5. 미뤄 둔 기술 부채 (사용자가 늘면 드러난다)

> 지금은 사용자가 적어 **증상이 안 보인다.** 다만 원인과 해결 방향을 알아 둬야
> 나중에 "왜 이렇게 짰지"로 시간을 안 쓴다. 급하지 않지만 **출시 전에는 봐야 한다.**

### 5-1. 달빛가든 피드 — 후보 쿼리에 LIMIT이 없다 🔶 **③단계에서 크게 줄었다**

`selectFeedCandidates`가 **오늘 포스트를 올린 사람 전부**를 가져온다. 서버가 메모리에서
스코어를 매기고 정렬한 뒤 페이지 단위로 잘라 보낸다(`PAGE_SIZE = 10`).

> 🔶 **2026-08-29(③단계)에서 "페이지마다" → "세션마다"로 바뀌었다.**
> 순서를 진입할 때 한 번만 산정하고(`FeedSessionStore`), 페이지를 넘길 때는
> `selectCandidatesByIds`로 **그 10건만** 읽는다. 전체 스캔이 요청 수에 비례하지 않게 됐다.
> 다만 **세션을 시작할 때는 여전히 전부 훑으므로** 항목 자체는 남긴다.

**왜 이렇게 됐나**: Post Score에 "접속 중"이 들어가는데 그 정보가 DB가 아니라
프레즌스(인메모리/Redis)에 있다. SQL로 정렬할 수 없어 앱에서 정렬한다 — 의도된 선택이지 실수가 아니다.

**언제 문제가 되나**: 하루 활성 사용자가 수천~수만이 되면 피드 호출 한 번마다 그만큼의 행이 메모리에 올라온다.

**해결 방향(고를 것)**
- 프레즌스를 Redis로 옮기고 **접속자 id 집합을 먼저 받아** SQL에서 정렬에 반영한다(설정으로 이미 준비돼 있음)
- 또는 후보를 **최근 공유순 상위 N명(예: 300)** 으로 자르고 그 안에서 스코어를 매긴다. 정확도를 조금 포기하고 상한을 얻는 쪽

### 5-2. ~~달빛가든 피드 — 페이지가 어긋날 수 있다~~ ✅ **해소됨**(2026-08-29, ③단계)

**증상이었던 것**: `Collections.shuffle`을 매 요청마다 해서 같은 점수 그룹의 순서가 요청마다 달라졌다.
오프셋 페이징이라 2페이지를 1페이지와 **다른 순서** 위에서 잘라 왔고 —
**본 카드가 또 나오거나 누군가 건너뛰어졌다.**

**어떻게 닫혔나**: 시드를 고정하는 대신, 기획서가 요구한 *"가든 진입 시 1회 산정, 그 세션 동안
순서 유지"* 를 그대로 구현했다(`FeedSessionStore`). 순서가 **애초에 한 번만 정해지므로**
페이지가 어긋날 여지가 없다. **부채의 답이 기능 요구사항 안에 있었던 경우다.**
검증에서 1·2페이지 겹침 0건, 같은 커서 재요청 시 동일 결과를 확인했다.

---

## 6. 다음 작업 후보 (이 순서로 이어가면 됨)

> 기준: 2026-08-08 `478e339`. 끝난 항목(다국어 ①②단계, 번역 쿼터, 달빛가든 시안)은 §4로 내렸다.

### 지금 바로 할 수 있는 것

1. **다국어 ③단계 — 일본어 마감** ← 여기부터 ([09 인수인계](09-next-task-handoff.md)에 상세)
   - `app_ja.arb` **449키가 전부 초벌**이다. 원어민 검수 필요 — 한·일 동시 오픈이라 **출시 블로커**다.
   - **폰트**: 일본어 한자 중 한국 폰트에 없는 글자가 두부(□)로 보일 수 있다 → Noto Sans JP 추가 여부([08](08-assets-checklist.md) 미결).
   - **이미지 언어**: 로그인 배경 등 **글자가 구워진 이미지**의 일본어판이 필요하다.
     폰트로 바꾸는 게 아니라 **일본어 이미지를 따로 받는다**(§4 싱크 요약 ④의 원칙).
   - (선택) 앱 안 언어 전환 UI. 지금은 기기 언어를 따르고 미지원 언어는 한국어 폴백.
     `MaterialApp.locale`에 주입하면 되도록 자리는 열어 뒀다.

2. **달빛가든 피드 확장성 부채** — 상세·코드·해결 방향은 **[§5](#5-미뤄-둔-기술-부채-사용자가-늘면-드러난다)에 있다.**
   지금은 후보가 몇 명뿐이라 **증상이 안 보인다.** 급하지 않지만 **출시 전에는 봐야 한다.**
   - **5-1. 후보 쿼리에 LIMIT이 없다** — 오늘 포스트를 올린 사람을 **전부** 메모리에 올린 뒤
     10개만 잘라 보낸다. 프레즌스("접속 중")가 DB에 없어 SQL로 정렬할 수 없어서다 —
     **의도된 트레이드오프지 실수가 아니다.** 수천~수만 명이 되면 호출 한 번에 그만큼의 행이 올라온다.
   - **5-2. 요청마다 셔플해서 페이지가 어긋난다** — 오프셋 페이징인데 매 요청 순서가 달라져
     **본 카드가 또 나오거나 누군가 건너뛰어진다.** `userId + sessionDate` 시드로 고정하면 해결된다.

3. **관심사 아이콘 리소스** — 지금 `interest_movie` **1종뿐**이라 코드→에셋 표를 못 채운다.
   **37종**이 필요하다([08](08-assets-checklist.md)).

4. **앱 아이콘·스플래시** — [08 체크리스트](08-assets-checklist.md). 지금 Flutter 기본 아이콘 그대로다.

### 외부 입력이 있어야 하는 것

5. **실시간 번역 공급자 연동** — 쿼터·패스 판정은 **끝났다**(V7). 남은 건 **번역 키**와 **클라 번역 버튼**이다.
   - `POST /translate`는 아직 **패스스루**(원문 그대로), 클라에서 호출하는 곳 **0곳**
   - 지금 버튼만 먼저 달면 "번역했는데 원문 그대로"로 보인다 → 키 확보 후 **함께** 붙일 것

6. **계정이 생기면**: 영수증 실검증(Google/Apple), 웹훅 서명 검증 + 구독 자동갱신,
   광고 SDK, 푸시(FCM/APNs), S3 실연동, 서명 키스토어, iOS 빌드.

7. **친구 기획 보완 문서** — [10 미결 질문](10-open-questions.md)의 9항목. 받기 전엔 친구 쪽을 건드리지 말 것.

**알아둘 잠정값**
- 상품 가격·구성은 `app.store.*` 설정의 **잠정값**이다. BM 최종 가격표가 오면 설정만 바꾸면 된다(코드 수정 불필요).
- 친구 최대 수도 `app.friend.max-count`(20) / `max-count-premium`(30) 잠정값 — 기획서 20 vs 30 모순 미해소.
- 시드 사진이 1px 투명 PNG라 피드 이미지가 검게 보이는 건 데이터 문제(코드 정상).

**개발 편의로 넣어 둔 것(운영 전 정리 대상)**
- 테스트 계정 `Nari`에 **앨범 패스**를 DB로 직접 넣어 뒀다(2026-08-08, **2026-08-15 만료**).
  포스트 시트의 앨범 줄과 무제한 업로드를 확인하려던 것 — 만료되면 자동으로 원상복귀된다.
  즉시 지우려면: `DELETE FROM user_entitlements WHERE kind='ALBUM_PASS';`

**대기 중(외부 입력 필요)**: 친구 기획 보완 문서, 일본어 검수본, 일본어 이미지, 번역 API 키,
소셜 로그인 키, 인앱결제/광고 계정.
