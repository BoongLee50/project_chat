# 달빛톡 — 데이터 스키마 설계 (초안)

> 기준 기획: **Plan_2**(2026-07-30, BM 추가 · 운영시간 17~06시). BM 엔티티는 §1.7, 친구 양방향은 §1.6.
> 상태: **설계 확정**. Spring Boot + MariaDB(MyBatis, 영속) + Redis(휘발/랭킹/프레즌스, 선택 구성) + Object Storage(사진) 분리.
> 원칙: 매일 초기화·랭킹·프레즌스처럼 휘발성/고빈도 데이터는 Redis(선택), 회원·원장·신고·대화 등 영속 데이터는 MariaDB.
> Redis는 `app.redis.enabled` 설정으로 on/off. 비활성화 시 프레즌스=인메모리, 피드 스코어=MariaDB 직접 집계, 최근 메시지 캐시=생략(DB 조회), 미확인 수=DB 카운트 쿼리로 대체 — 단일 인스턴스 운영에는 지장 없음(수평 확장 시에는 Redis 필요).

---

## 1. MariaDB (영속, MyBatis)

### 1.1 회원 / 프로필
```
users
  id            uuid  PK
  provider      enum(LINE, KAKAO, GOOGLE, APPLE)   -- APPLE은 V32(2026-11-15)
  provider_uid  text                      -- 소셜 고유 ID
  nickname      varchar(10) unique
  birth_year    int                       -- 나이 표시(가든·포스트 정보·친구)는 이 칸으로 센다
  birth_date    date null                 -- 생년월일(V33, 온보딩 STEP 2). 가입 때 받으면 birth_year도 같은 해로 채운다. 그 전 가입자는 NULL
  gender        enum(MALE, FEMALE)
  country       enum(KR, JP)
  terms_agreed_at     datetime null  -- 이용약관 동의 시각(V34, 2026-11-28 — 로그인 다음 [약관 동의]). 그 전 가입자는 NULL
  privacy_agreed_at   datetime null  -- 개인정보 수집·이용 동의 시각(V34)
  marketing_agreed    bool default false  -- 광고성 정보 수신(선택, V34) — 설정에서 끄고 켤 자리
  marketing_agreed_at datetime null  -- 광고성 정보 수신 동의 시각(V34)
  status        enum(ACTIVE, SUSPENDED, BANNED) default ACTIVE
  is_premium    bool default false
  login_session_id char(36) null          -- 🆕 V37 지금 로그인 세션(한 계정 한 기기 — JWT sid와 같아야 통과)
  premium_until timestamptz null
  created_at    timestamptz
  UNIQUE(provider, provider_uid)

push_tokens                               -- 🆕 V38 대화 요청 푸시(FCM) 기기 토큰. 계정당 한 줄(한 계정 한 기기)
  user_id     uuid PK/FK -> users (cascade)
  token       varchar(512) UNIQUE          -- 같은 폰에서 계정을 바꾸면 옛 계정 줄을 지운다
  platform    enum(ANDROID, IOS)
  lang        char(2)                      -- 푸시 글 언어(ko / ja)
  updated_at  datetime

user_profiles
  user_id     uuid PK/FK -> users
  photo_key   text null                    -- **얼굴 사진** 스토리지 key(URL 아님 — post_photos와 동일하게 응답 시점에 다운로드 URL 계산). 목록·셀이 쓴다
  main_photo_key text null                 -- **자유 사진**(V28) — [미리 보기]·[프로필 보기]의 큰 메인 사진
  intro       varchar(300) null            -- 자기소개(V28: 50 → 300, 코드포인트 단위)
  updated_at  timestamptz

user_interests            -- 사용자당 최대 3행 (앱·서버 DTO 검증. DB 제약은 없다)
  user_id  uuid FK
  code     text                            -- 관심사 코드
  PK(user_id, code)

user_regions              -- 최대 1 (V28: 2 → 1, 넘치던 행은 코드가 작은 쪽만 남기고 지웠다)
  user_id  uuid FK
  code     text                            -- 지역 코드 — **세부 지역 `KR01-01`**(3단계, V35 2026-11-28). 옛 데이터는 지역 `KR01`만일 수도. 목록은 드라이브 region_options.xlsx
  PK(user_id, code)
```

### 1.2 루나(재화) — 원장 방식
```
luna_wallets
  user_id  uuid PK/FK
  balance  int default 0

luna_transactions        -- 증감 이력(원장). 잔액은 wallets, 변동은 여기
  id          uuid PK
  user_id     uuid FK
  delta       int                          -- +충전 / -소비(대화신청 -5)
  reason      enum(CHARGE, CHAT_REQUEST, REFUND, ...)
  ref_id      uuid null                     -- 관련 엔티티(chat_request 등)
  created_at  timestamptz
```
> 대화신청 시 `wallets.balance` 차감과 `transactions` 기록을 **단일 트랜잭션**으로. 동시 요청으로 인한 잔액 음수 방지를 위해 차감 전 `SELECT balance FROM luna_wallets WHERE user_id=? FOR UPDATE`로 **비관적 락**을 건 뒤 잔액 검증 → 차감 → 원장 insert 순서로 처리. Mapper 설계는 [05 서버구조 §3](05-server-structure.md#3-mybatis-구성) 참고.

### 1.3 포스트 (매일 초기화 — session_date로 구분)
```
posts
  id            uuid PK
  user_id       uuid FK
  session_date  date                        -- KST 영업일(06시 기준). 초기화 배치가 이 값으로 정리
  one_liner     varchar(25) null            -- 하루 한마디
  published_at  timestamptz null            -- 공유하기 시점
  UNIQUE(user_id, session_date)

post_photos
  id           uuid PK
  post_id      uuid FK -> posts
  user_id      uuid FK
  storage_key  text                         -- 스토리지 key(S3 key 또는 로컬 파일 경로 — 05 문서 §8)
  order_idx    int                          -- 노출 순서(터치 순환)
  created_at   timestamptz
```
> 06시 초기화 배치: 지난 `session_date` posts/photos 제거(+Storage 정리) 또는 아카이브.
> 다운로드 URL은 저장하지 않음 — 조회 응답을 만들 때마다 `storage_key`로 `FileStorageService.issueDownloadUrl()`을 호출해 즉시 계산(S3는 presigned URL이 TTL로 만료되므로 저장해봐야 금방 stale해짐, 로컬도 매번 동일 규칙으로 계산 가능해 저장할 이유가 없음). 상세: [05 서버구조 §8](05-server-structure.md#8-파일-스토리지-추상화-s3--로컬-디스크).

### 1.4 달빛가든 통계 / 스킵 (영속 — Redis 비활성 시 집계 원본)
```
post_stats                                 -- Engage 스코어 계산용 카운터(일자별). Redis 사용 여부와 무관하게 원본(source of truth)
  user_id       uuid FK
  session_date  date
  exposures     int default 0              -- 노출 수
  likes         int default 0              -- 좋아요 수
  requests      int default 0              -- 대화 신청(전환) 수
  updated_at    timestamptz
  PK(user_id, session_date)

feed_skips                                 -- 내가 스킵한 대상(당일 재노출 방지)
  user_id        uuid FK                    -- 스킵한 사람
  target_user_id uuid FK                    -- 스킵당한 사람
  session_date   date
  created_at     timestamptz
  PK(user_id, target_user_id, session_date)

-- ⚠️ 아래 post_comments는 초기 설계다. 지금 표는 `comments`(V13·V14·V30) — target_type(POST|DAILY_ANSWER)·target_id ·
--    parent_id · depth(1~3) · body 50자 · image_key. 🚨 V30: UNIQUE uk_comments_parent(parent_id) — **댓글 하나에 답글 하나**
--    (1차는 parent_id NULL이라 몇 개든). 규칙 정본은 01 §댓글.
post_comments                              -- 포스트 댓글(기획서 4-2). 대댓글 없음, 최대 25자
  id         uuid PK
  post_id    uuid FK -> posts (ON DELETE CASCADE — 06시 포스트 정리 시 함께 삭제)
  author_id  uuid FK -> users
  body       varchar(25)
  created_at timestamptz
  KEY(post_id, created_at)
```
> 노출/좋아요/신청/스킵 이벤트 발생 시 **항상 이 테이블을 먼저 갱신**. Redis 활성화 시에는 추가로 `feed:score:{date}` ZSET 등도 갱신해 빠른 정렬용 캐시로 사용(§2). Redis 비활성화 시엔 이 두 테이블을 직접 집계해 Post Score를 계산.
> **동시성**: `post_stats` 갱신은 읽고-더하고-쓰기가 아니라 `INSERT ... ON DUPLICATE KEY UPDATE exposures = exposures + 1`(해당 컬럼만) 같은 원자적 UPSERT로 처리(동시 좋아요/노출 시 lost update 방지). `feed_skips`는 같은 대상을 중복 스킵해도 에러 안 나게 `INSERT IGNORE`로 처리.
> **정리**: 06시 초기화 배치(§4)가 지난 `session_date`의 `post_stats`/`feed_skips`도 함께 정리 대상에 포함(무한정 누적 방지).

### 1.4-B 달빛 한마디 (기획서 261011 9장, V14 · **V29**)
```
daily_questions                            -- 영업일마다 질문 하나(KST 18시 경계)
  id            char(36) PK
  session_date  date UNIQUE                -- 하루 두 질문이 생길 수 없게
  body_ko/ja    varchar(200)               -- 질문은 **콘텐츠**라 ARB가 아니라 여기 한·일 두 벌
  created_at

daily_question_bank                        -- 질문 후보(기획이 채운다). 다 쓰면 처음부터 다시
  id int PK, body_ko/ja varchar(200)

daily_answers                              -- 답변 — 하루에 한 사람 한 글
  id            char(36) PK
  question_id   FK -> daily_questions (CASCADE)
  user_id       FK -> users (CASCADE)
  session_date  date                       -- 정리 기준(질문과 같은 값)
  body          varchar(200)               -- **V29: 100 → 200**(261011 9-1, 띄어쓰기 포함, 코드포인트)
  image_key     varchar(255) null          -- 사진 1장(선택)
  created_at    datetime(3)
  UNIQUE(question_id, user_id)

daily_answer_likes                         -- 좋아요 — 사람마다 한 번(행으로 둬서 눌린 상태를 안다)
  PK(answer_id, user_id)
```
> 댓글은 포스트와 **한 표**(`comments.target_type = 'DAILY_ANSWER'`, V14)다. 목록 셀의 얼굴 사진은
> 따로 두지 않고 `user_profiles.photo_key`(얼굴 칸)를 조인한다. **18시 배치**(18:00:01, 예전 18:05)가 지난 영업일 답을 지운다
> (질문은 남고, 좋아요는 FK로 함께 지워진다).

### 1.5 대화 신청 / 대화방 / 메시지
```
chat_requests
  id             uuid PK
  from_user      uuid FK
  to_user        uuid FK
  message        varchar(100)                                    -- V26 (200 → 150(V25) → **100**, 친구 신청과 통일 — 기획사항 2026-09-19)
  viewed_at      timestamptz null                                -- V26. 받는 사람이 처음 열어 본 시각. NULL이면 [받은 신청] 셀에 `N`
  status         enum(PENDING, ACCEPTED, REJECTED, BLOCKED, EXPIRED)   -- EXPIRED는 V24
  luna_cost      int
  responded_at   timestamptz null                                -- V18. 거절 후 1일 재신청 금지를 재는 기준
  priority_until timestamptz null                                -- V22. 프라임 신청이 최상단에 머무는 시각
  created_at     timestamptz
  -- 목록 조회는 전부 status='PENDING'이라, 상태만 바꿔도 [받은 신청]에서는 사라진다.
  -- 🚨 EXPIRED(14일 무응답)와 REJECTED(거절)를 섞지 말 것 — 거절에는 **1일 재신청 금지**가
  --    딸려 있어서, 만료를 REJECTED로 쓰면 내가 답을 안 했을 뿐인데 상대가 벌을 받는다.
  -- BLOCKED는 신고·차단이 났을 때 **양방향으로** 닫는 값이다(§1.6).

chat_rooms
  id               uuid PK
  user_a           uuid FK
  user_b           uuid FK
  status           enum(ACTIVE, ENDED)
  request_id       uuid FK null -> chat_requests
  ended_at         timestamptz null             -- 종료 30분 후 삭제 배치 기준
  created_at       timestamptz
  active_pair_key  varchar(80) null              -- 앱이 세팅: ACTIVE=CONCAT(LEAST(a,b),'_',GREATEST(a,b)), ENDED=NULL
  UNIQUE(active_pair_key)                        -- 같은 페어의 ACTIVE 방은 동시에 1개만. ENDED는 NULL이라 유니크 검사 제외 → 과거 방과 충돌 없이 여러 개 허용
  -- ⚠ MariaDB 11.4는 CONCAT/LEAST/GREATEST를 생성 컬럼에서 불허(err 1901) → 생성 컬럼 대신 앱이 채우는 일반 컬럼으로 확정(2026-08 로컬 검증)

chat_messages                              -- 서버 30일 보관(영속). 진행중은 Redis 캐시(선택, 비활성 시 DB 직접 조회)
  id          uuid PK
  room_id     uuid FK
  sender_id   uuid FK
  type        enum(TEXT,VOICE,IMAGE)         -- V9·V39. VOICE면 audio_*, IMAGE면 image_* 를 쓰고 body는 빈다
  body        varchar(500)
  audio_key   varchar(255) null              -- V9. 스토리지 key(파일 자체는 스토리지에)
  audio_duration_ms int null                 -- V9. 파일을 열지 않고 길이를 그리려고 저장
  image_key   varchar(255) null              -- V39. 스토리지 key
  image_width / image_height int null        -- V39. 사진을 받기 전에 자리를 잡으려고 저장
  created_at  timestamptz                    -- 보관 만료(30일) 판정 기준
  read_at     timestamptz null
```
> **음성 메시지를 같은 테이블에 둔 이유**(V9): 따로 나누면 대화 순서를 맞추려고 매번 두 테이블을
> 합쳐야 하고, 읽음 처리와 보관 만료(FIFO 삭제)도 두 벌이 된다. 보관 정책이 그대로 적용되는 것도 장점이다.
> 다만 **메시지가 지워져도 스토리지 파일은 남는다** — 파일 정리는 아직 없다(아래 배치 항목 참고).
> **보관정책(확정 2026-08-02 → 2026-09-06 단순화)**: **방 타입과 무관하게 30일**이다.
> 예전엔 `MATCH` 30일 / `FRIEND` 1년이었는데, 기획이 *"친구방이라는 개념이 따로 있는 게 아니다"* 로
> 정리해 **`retention-days-friend`를 없앴다**.
>
> 기간이 지난 것부터 **오래된 순 삭제 = 큐(FIFO)**. 클라이언트의 "대화 삭제"는 **UI 표시만 제거**(서버 데이터는 위 기간이 만료시킬 때까지 유지).
> 구현: `chat_messages ⋈ chat_rooms`로 임계 시각을 적용해 일배치 삭제(`app.chat.retention-days` / `retention-batch-size`).
>
> 🚨 **이 값은 곧 대화방의 수명이기도 하다**(기획 답변 2026-09-06). *"방 안에 로그가 하나도
> 남지 않으면 그 방은 사라진다"* 가 규칙이라, 30일 뒤 메시지가 다 지워지면 방을 `ENDED`로 닫는다.
> - 판정은 **`COALESCE(MAX(메시지 시각), 방 생성 시각) < now - 30일`** — `COUNT(*) = 0`으로 하면
>   **갓 만든 방도 0건**이라 태어나자마자 닫힌다.
> - 친구 방도 예외가 아니다. 대신 [대화하기]가 새 방을 만든다(`POST /chat/rooms:with/{userId}`).
> - `translate_rooms`의 행은 **지우지 않는다** — 무료 번역 5개는 평생이라 자리가 돌아오면 안 된다.
> ⚠️ 방 목록에서의 종료 항목 제거(`ended_at + 30분`, 기획서 5장)는 **데이터 삭제가 아니라 표시 규칙**이며 **현재 미구현** — 방 목록 쿼리가 `status='ACTIVE'`만 보므로 종료 즉시 사라진다.
> **재매칭 정책(확정)**: 방이 `ENDED`되면 그 방은 **영구 종료 — 재입장/재활성화 불가**. 같은 두 사람이 이후 다시 매칭되면 완전히 새로운 `chat_rooms` row(새 id)가 생성되고, 예전 방은 이력으로만 남음(메시지도 그대로 위 보관 정책을 따름 — MATCH 30일). 종료된 방은 **사용자가 더 이상 읽을 수 없고**(목록에서 빠지고 메시지 조회는 409), 남는 데이터는 신고 대응 등 운영 목적이다. `active_pair_key`는 `ACTIVE` 상태일 때만 값을 가지므로, 동시에 두 개의 ACTIVE 방이 같은 페어로 생기는 것만 막고 과거 ENDED 방과는 유니크 충돌이 없음(MySQL/MariaDB 유니크 인덱스가 NULL을 여러 개 허용하는 특성을 이용한 "부분 유니크 인덱스" 트릭).

### 1.6 친구 / 신고 / 차단
```
friendships               -- 양방향(상호 동의). requester 요청 → addressee 수락 시 ACCEPTED
  id            uuid PK
  requester_id  uuid FK
  addressee_id  uuid FK
  status        enum(PENDING, ACCEPTED)          -- 수락 전 PENDING, 수락 후 ACCEPTED
  pair_key      varchar(80)                       -- CONCAT(LEAST,GREATEST) 정렬 페어 → 같은 두 사람 관계 1개
  created_at    timestamptz
  accepted_at   timestamptz null
  UNIQUE(pair_key)
  message       varchar(100) null                  -- V17(25자) → V26 **100자**(대화 신청과 통일). 줄바꿈은 서버가 공백으로 바꾼다
  requester_pinned_at timestamptz null             -- V27. 신청한 쪽이 상대를 [친구 목록] 상단에 고정한 시각
  addressee_pinned_at timestamptz null             -- V27. 받은 쪽이 고정한 시각. 🚨 고정은 **보는 사람마다 따로**라 칼럼이 둘이다
  viewed_at     timestamptz null                   -- V27. 받는 사람이 신청을 처음 연 시각([받은 신청] `N`). 대화 신청 V26과 같은 뜻
  requester_seen_at timestamptz null               -- V40. 신청한 쪽이 상대의 소식을 마지막으로 본 시각([친구 목록] N마크)
  addressee_seen_at timestamptz null               -- V40. 받은 쪽. NULL이면 아직 안 봄(새 친구) — 고정과 같은 이유로 칼럼이 둘
  --   V40 적용 때 수락 7일이 지난 친구는 NOW()로 채웠다(옛 친구가 한꺼번에 N이 되지 않게).
  -- 고정을 따로 표로 빼지 않은 이유: 친구 해제·차단이 **행 삭제**라 칼럼이면 고정도 함께 사라진다
  --   (따로 두면 다시 친구가 됐을 때 옛 고정이 되살아날 수 있다 — verify_friend.py §5가 확인).
  -- 시각을 담는 이유: 고정끼리는 "최신순"(늦게 고정한 것이 위)이다.
  -- V5에서 적용됨. pair_key는 생성 컬럼이 아니라 앱이 채운다(MariaDB err 1901 — 함정 #2).
  -- 거절/취소/친구삭제는 status 값이 아니라 **행 삭제**다(REJECTED 상태가 없음) → 다시 요청 가능.
  -- 🚨 **14일 무응답 만료도 행 삭제**다(대화 신청만 EXPIRED로 남긴다). `pair_key`가 UNIQUE라
  --    만료 행을 남기면 그 사람에게 다시 신청할 수 없다.

reports
  id          uuid PK
  reporter_id uuid FK
  target_id   uuid FK
  reason      text
  created_at  timestamptz

blocks
  id          uuid PK
  blocker_id  uuid FK
  blocked_id  uuid FK
  created_at  timestamptz
  UNIQUE(blocker_id, blocked_id)
```
> **신고·차단 발생 시(둘 다 같다)** — 2026-09-06 기획서 6-2 반영:
> 1. 두 사람 사이의 **대기 중인 대화 신청을 양방향으로 `BLOCKED`** 처리 → [받은 신청]에서 사라진다
> 2. **친구 관계 삭제**(요청 중이든 성립이든 한 행이라 한 번에 사라진다)
> 3. **살아 있는 대화방 종료**(`ENDED`) + 양쪽에 `ROOM_STATE(ended)` 소켓 통지
> 4. **서로의 포스트가 상대 목록에 뜨지 않는다** — 피드 조회가 `blocks`·`reports`를 **양방향**으로 본다.
>    🚨 **A가 B를 차단하면 B의 목록에서도 A가 사라진다**(한쪽만 막으면 차단이 반쪽이 된다).
>    후보 산정과 **페이지 채우기 두 곳 모두**에 조건이 있어야 한다 — 순서는 진입 시 한 번 정해지므로,
>    페이지 쪽에 조건이 없으면 이미 정해진 순서에 남아 스크롤 내내 계속 나온다(실제로 재현됨).
> 5. [포스트 정보] 화면도 열리지 않는다(`TARGET_BLOCKED_OR_REPORTED`) — 목록에서만 빼면
>    낡은 목록·이미 떠 있는 화면이 상세로 들어오는 통로가 된다.
>
> 신고 사실 자체는 상대에게 알리지 않는다.
>
> ⚠️ **아래는 Plan_2 시절 기록이라 지금과 다르다**(이력으로만 둔다):
> ~~친구 방은 야간 게이트·삭제 정책 예외로 24시간 유지, 메시지 보관 1년, 최대 친구 20/30 모순~~
> → Plan_3에서 **게이트 폐지**, 2026-09-06 기획 답변으로 **친구 방도 30일로 통일**(예외 없음),
> 최대 친구 수는 **100명**으로 확정. `chat_rooms.type`은 남아 있지만 **수명을 가르지 않는다.**

---

## 1.7 유료 상점 / 재화 / 엔티틀먼트 (BM, 기획 8장)

> 원칙: **가격·상품 구성 값은 하드코딩하지 않고 설정/카탈로그로 관리**(BM 값 변동을 코드 변경 없이 흡수). 아래는 "상태를 저장하는" 스키마이며, 가격은 별도 상품 카탈로그(설정 또는 `products` 참조 테이블)에서 온다.

```
subscriptions              -- 프라임 멤버십(구독, 8-1)
  id          uuid PK
  user_id     uuid FK
  product     enum(PRIME_1M, PRIME_6M)
  status      enum(ACTIVE, CANCELLED, EXPIRED)   -- CANCELLED=자동갱신만 해지(만료까지 유효)
  started_at  timestamptz
  expires_at  timestamptz
  boost_granted_at timestamptz null              -- V31: 프라임 부스트를 마지막으로 준 때(30일마다 +10, 쌓인다)
  auto_renew  bool default true
  store_txn   text null                          -- 인앱결제 참조
  created_at  timestamptz
  -- 중복결제 방지: 같은 user의 ACTIVE 구독은 1개만(부분 유니크, §1.5 chat_rooms와 동일 트릭)

user_entitlements          -- 시간제 권리(앨범패스/번역패스/대화무제한/광고제거) (8-2,8-4,8-5)
  user_id     uuid FK
  kind        enum(ALBUM_PASS, TRANSLATE_PASS, UNLIMITED_CHAT_REQ, NO_ADS)
  source      enum(PRIME, STORE)                 -- V31: 프라임 구독분 / 상점 구매분(옛 LUNA_PURCHASE → STORE)
  started_at  timestamptz                        -- 상점 구매분은 프라임이 끝난 뒤 시작 — **미래일 수 있다**
  expires_at  timestamptz
  created_at  timestamptz
  PK(user_id, kind, source)                      -- V31: 출처마다 한 행(V6은 (user_id, kind))
  KEY(expires_at)                                -- 만료 정리 배치용
  -- 혜택 판정은 started_at <= now < expires_at 인 행만(아직 시작 안 한 상점 구매분은 빠진다)
  -- 프라임 행은 UPSERT 연장 · 상점 행은 putStoreEntitlement로 시작·끝을 정해 넣는다

boost_inventory            -- 부스트 보유 매수 (8-3)
  user_id   uuid FK
  kind      enum(POST_BOOST)                     -- V23에서 SPOTLIGHT 폐지
  source    enum(PRIME, STORE)                   -- V31: 프라임 구독분 / 상점 구매분 — 쓸 때 PRIME부터
  quantity  int default 0
  PK(user_id, kind, source)                      -- V31(옛 (user_id, kind) 매수는 STORE로 옮겼다)

boost_activations          -- 부스트 사용(1시간 적용) → Post Score의 Pick Point 반영
  id           uuid PK
  user_id      uuid FK
  kind         enum(POST_BOOST, SPOTLIGHT_BOOST)
  source       enum(PRIME, STORE)                -- V31: 나간 쪽(관리 화면 `이용 중` 자리)
  session_date date
  started_at   timestamptz
  expires_at   timestamptz                        -- started_at + 1시간
  KEY(user_id, expires_at)

daily_usage                -- 일일 무료 쿼터 카운터
  user_id      uuid FK
  session_date date
  kind         enum(CHAT_REQUEST, COMMENT_TRANSLATE, CHAT_TRANSLATE)
  used_count   int default 0
  PK(user_id, session_date, kind)
  -- 대화신청 2회 / 댓글번역 2회(무료). 원자적 UPSERT로 증가(§1.4 패턴). 06시 배치가 지난 날짜 정리
  -- ※ CHAT_TRANSLATE는 "2명"이라 카운터로 못 센다 → daily_translate_targets 사용(아래)

daily_translate_targets    -- 채팅 번역 무료 "하루 2명"을 세기 위한 표 (V7)
  user_id      uuid FK
  session_date date
  target_id    uuid          -- 번역을 연 상대 userId
  created_at   datetime
  PK(user_id, session_date, target_id)
  -- 행 수 = 오늘 번역을 연 사람 수. 한 번 연 상대와는 그날 계속 무료(행이 이미 있으므로).
  -- 동시 요청으로 사람 수가 두 번 늘지 않게 INSERT IGNORE. 06시 배치가 지난 날짜 정리
```
```
store_purchases            -- 인앱결제 영수증(V6 추가 — 01 §1.8의 "중복 지급 방지" 저장소)
  id             uuid PK
  user_id        uuid FK
  platform       enum(GOOGLE, APPLE)
  product_id     text
  purchase_token text
  token_hash     char(64)                        -- purchase_token은 길어 인덱스가 안 걸려 SHA-256으로
  status         enum(GRANTED, REFUNDED)
  created_at     timestamptz
  UNIQUE(platform, token_hash)                   -- 같은 영수증 재전송 시 유니크 위반 → 두 번 지급 안 됨
```
> **루나 개별구매**는 `luna_transactions`(§1.2) 차감 + 대상 엔티틀먼트/재고 갱신을 **단일 트랜잭션**으로. `reason` enum에 `BUY_BOOST, BUY_ALBUM_PASS, BUY_TRANSLATE_PASS` **추가됨(V6)**(대화신청 소비는 기존 `CHAT_REQUEST`).
> **프리미엄 판정**: `users.is_premium`(§1.1)은 캐시/호환용이고, 실제 혜택 판정은 `subscriptions`(ACTIVE) + `user_entitlements`(kind별 미만료)로 한다. 프라임 구독 시 앨범패스/대화무제한/번역무제한/광고제거 엔티틀먼트를 `source=PRIME`으로 발급하고, 부스트는 매수를 `boost_inventory`에 충전.

---

## 2. Redis (휘발 / 랭킹 / 실시간) — 선택 구성

| 키 패턴 | 타입 | 용도 | TTL |
|---------|------|------|-----|
| `presence:{userId}` | string | 온라인 표시(heartbeat 갱신) | 짧게(예 60s) |
| `feed:score:{date}` | ZSET | 달빛가든 노출 랭킹(userId→score) | 영업일 종료 |
| `feed:score:premium:{date}` | ZSET | 스포트라이트 전용 랭킹 | 영업일 종료 |
| `post:stats:{userId}:{date}` | HASH | likes / exposures / requests(전환율 계산) | 영업일 종료 |
| `feed:skip:{userId}:{date}` | SET | 내가 스킵한 대상 | 영업일 종료 |
| `unread:{userId}` | HASH | roomId→미확인 수 | - |
| `chat:room:{roomId}:recent` | LIST | 진행중 메시지 캐시 | 활성 동안 |
| `system:gate` | string | 현재 오픈 상태 캐시 | 배치 갱신 |

> Post Score는 like/skip/노출 이벤트마다 §1.4 `post_stats`/`feed_skips`(MariaDB, source of truth) 갱신 + Redis 활성화 시 `feed:score:{date}` ZSET도 함께 갱신해 실시간 정렬에 사용. 앱 종료(05시) 시 스코어 관련 Redis 키 초기화(MariaDB 카운터는 06시 배치가 정리).
> **Redis 비활성화 시 대체**: `presence:*` → 인메모리 Map(단일 인스턴스 기준), `feed:score:*`/`post:stats:*`/`feed:skip:*` → §1.4 `post_stats`/`feed_skips`를 직접 집계, `chat:room:*:recent` → 생략하고 `chat_messages` 직접 조회, `unread:*` → `chat_messages.read_at` 기반 COUNT 쿼리로 대체.

---

## 3. 파일 스토리지 (S3 또는 로컬 디스크 — 설정으로 전환)
- 버킷/디렉터리: 포스트 사진 / 프로필 사진 분리. key 예: `posts/{userId}/{date}/{uuid}.jpg`(슬래시 포함 — API에서는 경로 변수가 아니라 쿼리 파라미터로 전달, 05 §8 참고).
- 업로드: 클라 → 업로드 URL 발급 API 호출 → 그 URL로 **직접 업로드**. S3 모드는 presigned URL(서버·소켓 미경유), 로컬 모드는 서버 자체 업로드 엔드포인트(`PUT /internal/files?key=`) — 클라이언트 입장에서는 동일한 흐름. 완료 후 REST로 메타 등록.
- 다운로드: 목록/상세 조회 API 응답에 다운로드 URL이 이미 포함되어 내려옴(이미지마다 별도 인증 호출 불필요). S3 모드=presigned GET URL로 S3/CDN이 직접 서빙, 로컬 모드=인증이 걸린 `GET /files?key=` 컨트롤러가 직접 스트리밍(정적 리소스 핸들러 아님). 만료/초기화된 포스트 사진은 정리 배치로 삭제.
- 구현 상세(추상화 인터페이스·설정 키): [05 서버구조 §8](05-server-structure.md#8-파일-스토리지-추상화-s3--로컬-디스크) 참고.

---

## 4. 스케줄러(배치)가 건드리는 데이터
> 🚨 **운영시간 게이트는 폐지됐다**(Plan_3). 24시간 운영이고, 기준은 **영업일 경계 KST 18시**다.
> 아래 시각은 그 경계 직후에 도는 값이다(`app.scheduler.*-cron`).
- **18:00:01**(예전 18:05) 지난 영업일 posts/post_photos + post_stats/feed_skips + daily_usage + Storage + score 키 초기화. **하루 한마디(posts.one_liner)는 유지**(초기화 제외).
- **18:00:01**(예전 18:20) ① `chat_messages` 보관 만료 FIFO 삭제(**타입 무관 30일**) → ② **비어 버린 방 종료**
  (`status='ENDED'` + `active_pair_key=NULL` + 양쪽에 `ROOM_STATE(ended)`). 순서가 있다 — §1.5 참고.
- **5분** presence 만료 항목 청소(Redis 비활성 시. Redis면 TTL이 처리).
- **10분** 만료된 `subscriptions`(→EXPIRED, `active_user_id` 해제) · `user_entitlements` · `boost_activations` 정리. 부스트가 1시간짜리라 주기를 짧게 뒀다.
  + (V31) 프라임 부스트 **30일마다 +10개**(`boost_granted_at`, 안 쓰면 쌓인다 — 배치가 멈춰 있던 달도 빠짐없이) · 끝난 구독의 **프라임 구독분 부스트 치우기**.
- **미구현** 구독 자동 갱신(스토어 웹훅 서명 검증이 있어야 가능).
- ⚠️ `ended_at+30분`은 **목록 표시 규칙**이지 삭제 작업이 아니다(§1.5). `chat_messages`가 `chat_rooms`에 `ON DELETE CASCADE`라 방을 지우면 메시지까지 사라져 보관 정책과 충돌하므로, 배치로 방을 지우지 않는다.
- **구독**: `subscriptions` 만료 시 `auto_renew=true`면 자동 갱신(결제 연동), `CANCELLED`이면 `EXPIRED` 처리 + 연동 엔티틀먼트 만료.
