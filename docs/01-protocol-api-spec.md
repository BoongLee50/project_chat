# 달빛톡 — 통신 프로토콜 & API 명세 (초안)

> 기준 기획: **Plan_4(`수정2`)**. 🚨 **야간 운영시간 게이트는 폐지됐다 — 24시간 운영이다**(Plan_3 ①단계).
> 대신 **영업일 경계가 KST 18시**(`app.session.rollover-hour`)다. 아래 본문에 17시/06시가 남아 있으면
> **옛 Plan_2 잔재**이니 그대로 믿지 말 것.
> 📌 게이트는 사라졌지만 **원칙은 남는다** — 제한은 클라 화면이 아니라 **서버가 건다**.
> 시간·권한 제한이 필요한 새 API에는 반드시 서버측 검사를 함께 넣을 것. 상점/구독(BM)은 §1.8, 친구는 양방향(요청/수락).
> 상태: **설계 초안**. 서버 스택 **확정**(Spring Boot + MariaDB/MyBatis + Redis(선택 구성)). 채팅 보관정책은 **확정 — 방 타입과 무관하게 30일**, FIFO 삭제(2026-09-06에 "친구 1년"을 없앴다). 클라 "대화 삭제"는 UI만 — [02 스키마](02-db-schema.md) 참고. 🚨 **이 기간이 곧 대화방의 수명이다**(§1.6). 기획서 화면 기준으로 매핑.
> 통신 분리 원칙: **소켓(WebSocket)=실시간 양방향/푸시**, **REST(패킷)=단발 요청-응답**.

공통 규약
- 전송: REST = `HTTPS + JSON`, 실시간 = `WSS`
- 인증: `Authorization: Bearer <accessToken>` (JWT). 소켓은 연결 직후 `AUTH` 패킷으로 검증.
- 시간: 모든 시간 판정은 **서버 권위(KST)**. 클라 시간 신뢰 안 함.
- 에러 응답: `{ "code": "STRING_CODE", "message": "...", "field": "optional" }`
- 페이징: 커서 방식 `?cursor=<opaque>&limit=<n>`

---

## 1. REST API (패킷)

### 1.1 인증 / 게이트
| Method | Path | 설명 | 화면 |
|--------|------|------|------|
| POST | `/auth/social` | 소셜 로그인(provider = `LINE`·`KAKAO`·`GOOGLE`·**`APPLE`**, providerToken) → JWT 발급 + 회원상태 | 1,2 |
| POST | `/auth/refresh` | accessToken 재발급(refreshToken) | - |

> 🗑️ **`GET /system/gate`는 삭제됐다**(Plan_3 ①단계, 게이트 폐지). 서버에 그 경로가 없다.
> ⚠️ 그런데 **없는 경로도 404가 아니라 401을 준다** — 인증 인터셉터가 라우팅보다 먼저 돌기 때문이다.
> 그래서 옛 문서를 보고 이걸 부르면 "서버가 죽었나"로 오해하기 쉽다([07 §3 함정 #57](07-work-log.md)).

`POST /auth/social` 응답 예:
```json
{ "status": "NEW | PROFILE_REQUIRED | ACTIVE | BANNED",
  "accessToken": "...", "refreshToken": "...",
  "user": { "id": "...", "nickname": null } }
```
- `BANNED` → 클라는 [MSG NUM1] 출력 후 로그인 종료.
- 🆕 **로그인 수단 넷**(2026-11-15 — 애플 추가, V32). 앱스토어 규칙상 제3자 로그인이 있으면 Sign in with Apple이 필수다.
- **providerToken이 무엇인가**와 서버 검사(2026-11-15 보강):

  | provider | 앱이 보내는 것 | 서버가 보는 것 |
  |---|---|---|
  | `GOOGLE` | ID 토큰 | tokeninfo → **aud가 우리 클라이언트 ID 중 하나**(안드로이드·iOS·웹, `client-ids`) · iss가 구글 |
  | `APPLE` | identity token(JWT) | 애플 공개키(JWKS)로 **서명** · iss `https://appleid.apple.com` · **aud = 번들 ID 또는 Services ID** · exp |
  | `LINE` | ID 토큰 | LINE verify(client_id 함께) |
  | `KAKAO` | 액세스 토큰 | `/v1/user/access_token_info` → 🚨 **`app_id`가 우리 앱인지**(예전엔 안 봐서 다른 앱의 카카오 토큰으로도 로그인됐다) |

- 🚨 **토큰 검증 실패는 401**(`UNAUTHORIZED`, *"소셜 로그인 확인에 실패했어요."*) — 위조·만료·다른 앱 토큰·공급자 쪽 401 모두. 예전엔 500으로 새 나갔다.
  어느 검사에서 걸렸는지는 서버 로그에만 남긴다.
- 🆕 **한 계정 한 기기**(기획서 261207 2-2, 2026-12-12 재저장 · V37 `users.login_session_id`): 로그인할 때마다 새 세션이 열리고
  토큰(JWT `sid`)에 그 ID가 들어간다. **같은 계정으로 다른 기기에서 로그인하면 옛 기기는 끝난다** —
  | 옛 기기가 받는 것 | 언제 |
  |---|---|
  | 소켓 패킷 `SESSION_REPLACED {code:"SESSION_REPLACED"}` → **close 4001** `SESSION_REPLACED` | 새 로그인 순간(소켓이 붙어 있으면) |
  | HTTP **401** `{"code":"SESSION_REPLACED"}` | 그 뒤 모든 REST 요청 · `/auth/refresh`도 |
  | 소켓 `AUTH_FAIL {code:"SESSION_REPLACED"}` | 옛 토큰으로 다시 인증할 때 |
  앱은 `SESSION_REPLACED`면 **갱신을 시도하지 말고** 토큰을 지운 뒤 팝업 *"다른 기기에서 로그인하여 접속이 종료되었습니다"* → 타이틀(일반 `UNAUTHORIZED`와 구별).
  sid가 없는 옛 토큰(이 기능 전 발급)은 일반 401 `UNAUTHORIZED` — 다시 로그인하면 된다. 끄기: `app.auth.single-session.enabled=false`.
  ⚠️ 지금 세션은 서버 메모리에도 들고 있다(요청마다 DB를 안 읽게) — 서버가 여러 대가 되면 Redis로 옮길 것.
- 🆕 **대화 요청 푸시**(기획서 261215 4-3, 2026-12-18 · V38 `push_tokens`):
  | Method | Path | 본문 | |
  |---|---|---|---|
  | PUT | `/me/push-token` | `{token, platform: ANDROID\|IOS, lang: ko\|ja}` | 로그인 뒤·토큰이 바뀔 때. **계정당 하나**(한 계정 한 기기) — 다른 기기가 로그인하면 지워진다 |
  | DELETE | `/me/push-token` | — | 해제 |
  **보내는 때**: 대화 신청이 저장된 뒤, 받는 사람의 앱이 **화면에 떠 있지 않으면**(소켓 없음 · `APP_STATE{active:false}` · 프레즌스 60초 끊김). 떠 있으면 소켓 `CHAT_REQ_INCOMING`만.
  글: ko *"OOO님이 이야기를 나누고 싶어해요"*(기획서) / ja *"OOOさんがあなたとお話ししたがっています"*(번역 — 검수 전). 한마디 내용은 싣지 않는다.
  data `{type:"CHAT_REQUEST", requestId}` — 앱은 누르고 들어오면 그 신청의 [대화 요청 수락] 팝업을 띄운다.
- provider별 client-id/secret/검증 URL과 사용 여부(`app.auth.social.{provider}.enabled`)는 서버 설정 파일로 관리. 키가 아직 없는 provider는 `enabled: false`로 꺼두고, 발급되는 대로 설정만 켜서 순차 오픈. [05 서버구조 §9.1](05-server-structure.md#91-소셜-로그인-실-구현-설정-파일-기반) 참고.

### 1.2 온보딩 / 프로필
| Method | Path | 설명 | 화면 |
|--------|------|------|------|
| GET | `/profile/nickname:check?value=` | 닉네임 검증(특수문자/10자/중복/금지어) | 3 |
| POST | `/profile` | 프로필 생성(nickname, **birthDate** `yyyy-MM-dd`, gender, country) — 온보딩 마지막. 나이는 **생년월일로 만 나이**를 본다(18세 미만 400 `AGE_RESTRICTED`, 미래 날짜 400). 서버가 `birth_year`도 채운다(V33). 옛 앱의 `birthYear`만 오는 요청도 받는다(연 단위 검사). **약관 동의(V34)** `termsAgreed`·`privacyAgreed`·`marketingAgreed`(bool) — `true`면 그 시각을 남긴다, 없으면(옛 앱) 건드리지 않는다 | 온보딩 |
| GET | `/me` | 내 프로필 조회 | 20 |
| POST | `/me/profile-photo:upload-url` | 프로필 사진 업로드 URL 발급 — **두 칸이 함께 쓴다** | 8-1 |
| PUT | `/me/profile-photo` | **얼굴 사진** 등록(storageKey) — 생략(null) 시 제거. 목록·셀이 쓰는 사진 | 8-1 |
| PUT | `/me/profile-main-photo` | **자유 사진** 등록 — 생략(null) 시 제거. [미리 보기]의 큰 메인 사진 (V28) | 8-1 |
| PUT | `/me/interests` | 관심사(**최대 3개** 선택 · 종류는 37종) | 8-1 |
| PUT | `/me/intro` | 자기소개(**최대 300자**, 띄어쓰기 포함 · **코드포인트**로 센다 — 이모지도 1자) | 8-1 |
| PUT | `/me/regions` | 활동 지역(**최대 1곳**, V28에서 2 → 1) | 8-1 |
| PUT | `/me/nickname` | 닉네임 변경 `{nickname}` — 가입과 같은 검사(형식 400 `NICKNAME_FORMAT` · 중복 409 `NICKNAME_DUPLICATE` · 금지어 `NICKNAME_INVALID`). 지금 이름과 같으면 그대로 200. 횟수 제한 없음(기획서 261128 "앱내 [프로필]에서 변경 가능") — 새 프로필 UI 2026-12-07 | 프로필 |
| PUT | `/me/residence` | 거주 국가 + 세부 지역 한 곳 `{country: KR\|JP, code: "KR01-01"}` — `users.country`와 활동 지역을 **함께** 바꾼다. 코드가 그 나라 것이 아니거나 세부(3단계) 코드가 아니면 400 — 새 프로필 UI [거주 지역 수정] 2026-12-07 | 프로필 |
| GET | `/users/:id/profile` | 상대 프로필 조회 | 14,19 |

검증 규칙: 닉네임 특수문자·이모지 불가/≤10자/중복·금지어, 가입 만 18세 이상.
프로필 사진은 포스트 사진(§1.3)과 동일한 흐름 — 업로드 URL 발급 → 클라가 그 URL로 직접 업로드 → `storageKey`로 등록. `GET /me`/`GET /users/:id/profile` 응답에는 다운로드 URL이 이미 포함되어 내려옴(05 서버구조 §8 참고).

**사진은 두 칸이다**(기획서 261002 8-1, V28) — 응답 필드 `photoUrl`(얼굴) · `mainPhotoUrl`(자유).
[포스트 정보](`GET /users/:id/post-info`)에도 `profilePhotoUrl` · **`profileMainPhotoUrl`** 로 함께 실린다.
등록할 `storageKey`는 **`profile/<내 id>/`로 시작해야 한다** — 아니면 400 `VALIDATION_FAILED`
(남의 key를 내 칸에 넣으면 다음 교체 때 남의 파일을 지우게 되므로).

### 1.3 오늘의 포스트 (사진은 Storage 직접 업로드)
| Method | Path | 설명 | 화면 |
|--------|------|------|------|
| POST | `/posts/photos:upload-url` | presigned 업로드 URL 발급 | 6 |
| POST | `/posts/photos` | 업로드 완료 후 사진 등록(storageKey) — **맨 뒤 칸에 붙고, 곧 공개**(261207) | 6 |
| PUT | `/posts/album` | 🆕 **[포스트 앨범 관리] [등록하기]** — 앨범 전체를 슬롯 순서로 한 번에(아래) | 6 |
| DELETE | `/posts/photos/:id` | 포스트 사진 삭제(= 교체 1회 소모) | 6 |
| POST | `/posts/photos/:id:main` | **대표 사진 지정**([TOP] = 1번 칸으로 옮기기) | 6 |
| GET | `/posts/me` | 내 오늘 포스트(사진·대표 사진·남은 한도 · 🆕 `replaceLimit`) | 6 |
| POST | `/posts:publish` | ~~포스트 공유하기~~ — 261207에서 공유 단계가 빠졌다. 옛 앱 호환으로만 남김(앱은 안 부른다) | 6 |

**제한**: 🆕 **등록·편집은 무료·유료 모두 9장**(`app.post.max-photos-pass`), 다른 건 **남에게 보이는 장수**뿐 —
무료 2장(`max-photos-free`) · 유료(앨범패스·프라임) 9장(기획서 261207 12-12 다시 저장 3-1). 교체는 양쪽 다 **3회**.
`GET /posts/me`: `maxPhotos` = 등록 한도(9, 모두 같다) · 🆕 `publicPhotos` = 남에게 보이는 장수(무료 2 · 유료 9).
운영시간이 폐지돼 **등록 시간 제한은 없다** — 영업일(KST 18시 경계) 안이면 언제든 올린다.
한도에 걸리면 서버가 `field`에 **숫자를 실어 보내고**(`POST_PHOTO_LIMIT`·`POST_REPLACE_*`)
클라가 ARB 문구에 끼운다. 설정값이 바뀌어도 문구가 거짓말이 되지 않는다.

**대표 사진(`mainPhotoId`)** — 달빛가든 카드의 첫 장이자, ③단계 열람 제한의 기준이다.
- 최초 사진은 **자동 메인**. 메인을 지우면 **2번 칸이 승계**한다.
- 🆕 **슬롯 순서 = 메인이 1번 칸, 나머지는 `order_idx` 오름차순**(기획서 261207 3-1 · 사용자 2026-12-07 — 예전엔 최신이 1번).
  `GET /posts/me`·가든·[포스트 정보]·친구 포스트가 모두 서버 `PostPhotoVisibility.slots`로 이 순서를 쓴다.
  새 사진은 맨 뒤에 붙는다. 순서를 바꾸는 길은 `PUT /posts/album`뿐이다.
- 🆕 **공유 단계가 없다**(261207) — 사진이 한 장이라도 등록되면 `published_at`이 찍혀 곧 가든에 나간다.
- `posts.main_photo_id`에는 **FK가 없다**(순환 캐스케이드 회피 — V11). 서버가 읽을 때
  실재를 확인해 떠 있으면 첫 슬롯으로 대신하므로, 클라는 받은 값을 그대로 믿으면 된다.

**사진 잠금(기획서 261011 3-1 · 261207 12-12)** — 무료 사용자의 3번 칸부터(무료로 9장 올렸든, 유료였다 돌아왔든):
- 사진은 **지우지 않는다.** `GET /posts/me`는 다 주고, 각 사진에 **`locked`**(bool)를 싣는다
  (`photos[] = {id, url, orderIdx, locked}`). 자물쇠는 `publicPhotos`번째 칸부터다.
- 남에게는 **앞 두 칸**(1번 칸 = 메인 + 2번 칸)만 나간다.
  가든 카드 · `GET /users/:id/post-info` · `GET /friends/:id/today-post` 셋 다
  서버 `PostPhotoVisibility.publicKeys`를 거쳐 **잠긴 사진의 URL은 응답에 아예 없다.**
  `totalPhotos`·장수도 공개분 기준이다. 보는 쪽 열람 제한(무료는 앞 2장)은 그 위에 얹힌다.
- 잠긴 사진을 `POST /posts/photos/:id:main` → **409 `POST_PHOTO_LOCKED`**(세우면 공개 범위가 옮겨 가 잠금이 풀린다).
  열린 사진(2번 칸)은 세울 수 있다. 삭제는 잠긴 사진도 된다. 앨범 화면(`PUT /posts/album`)에서는 잠긴 사진도 옮기고 바꿀 수 있다.
- 잠금은 **저장하지 않고 매번 계산**한다(유료 여부 + 슬롯 위치) — 유료를 다시 쓰면 즉시 풀린다.

**`PUT /posts/album`**(기획서 261207 3-1 [포스트 앨범 관리]) — 본문 `{"items": [{"photoId": "…"} | {"storageKey": "posts/{나}/…"}, …]}`.
- 칸마다 **둘 중 하나만**(아니면 400 `VALIDATION_FAILED`). `photoId`는 오늘 내 포스트 사진, 중복 금지 · `storageKey`는 `posts/{내 id}/`로 시작(아니면 403 `POST_PHOTO_NOT_MINE`).
- 첫 칸이 메인(TOP). 순서가 곧 `order_idx`. 빈 목록이면 사진을 다 지운다.
- 장수 상한 = `max(등록 한도 9, 지금 장수)`(무료·유료 같다 · 설정이 줄어 이미 많으면 그 장수까지 교체 허용) → 넘으면 409 `POST_PHOTO_LIMIT`(field = 한도).
- **목록에서 빠진 기존 사진 수만큼 교체(삭제) 횟수를 쓴다**(사용자 2026-12-07) — 남은 횟수보다 많으면 409 `POST_REPLACE_LIMIT`/`POST_REPLACE_FREE_LIMIT`(field = 하루 한도)이고 **아무것도 안 바뀐다**.
- 바뀐 게 없으면(같은 순서·빠진 것·새것 없음) 아무 일도 안 한다(`content_updated_at`도 그대로).
- 빠진 사진의 파일은 DB 반영 뒤 지운다. 검증: `tools/verify/verify_post_album.py`(30) · `verify_post_lock.py`(16).
> 업로드 대상(S3/로컬 디스크)은 서버 설정(`app.storage.type`)에 따라 전환 — 클라이언트는 동일한 업로드 URL 발급 흐름만 사용. [05 서버구조 §8](05-server-structure.md#8-파일-스토리지-추상화-s3--로컬-디스크) 참고.

### 1.4 달빛가든 (피드/댓글)
| Method | Path | 설명 | 화면 |
|--------|------|------|------|
| GET | `/feed?gender=&age=&country=&cursor=` | 스코어순 피드(필터) | 7 |
| POST | `/feed/:userId/like` | 좋아요 +1 (스코어/전환율 반영) | 7 |
| POST | `/feed/:userId/skip` | 스킵 처리 | 7 |
| GET | `/posts/:userId/comments` | 포스트 댓글 목록(**트리 순서**) | 9 |
| POST | `/posts/:userId/comments` | 댓글/답글 작성(≤50자, **3단계**, 이미지 1장 — **글이나 사진 중 하나만 있으면 된다**, 둘 다 없으면 400 `VALIDATION_FAILED`) | 9 |
| POST | `/posts/comments/image:upload-url` | 댓글 첨부 이미지 업로드 URL | 9 |
| POST | `/translate` | 번역(text, targetLang, **scope**, targetId) 한↔일. scope `REQUEST`(받은 신청 한마디)는 **항상 무료** | 9 |

필터 기본값 [전체]. 수치는 전부 `app.garden.*` 설정이다(`GardenProperties`).

**Post Score(Plan_3 4-1)** = `Online + Recency + Engage`
```
Online  : 접속 중 10 / 미접속 0
Recency : 1h 이내 30 / 1~3h 20 / 3~5h 10 / 5h 초과 0
          기준은 **공유 시각과 사진 갱신 시각 중 나중**("사진 갱신 시에도 적용")
Engage  : {(좋아요×1)+(댓글×2)+(대화신청×4)} / 총 노출 × 100
          30%↑ 30 / 20%↑ 20 / 15%↑ 15 / 10%↑ 10 / 5%↑ 5 / 그 외 0
          * 총 노출 20회 미만이면 0
```
🚨 **Pick Point(부스트 가점)는 폐지됐다.** 부스트는 점수가 아니라 **풀을 나눈다** —
일반 풀과 부스트 풀을 각각 정렬해 **5:5로 섞어** 내보낸다(기획서 261111 4-1 — 그 전 판은 6:4, 설정 `app.garden.mix`. 비율이 다르면 부스트 풀이 더 클 때 뒤집힌다).
응답의 `pick`은 PICK 마크 **표시용**이지 가점이 아니다. 광고의 "10배"는 이론상 최대 배수다.

**노출 순서는 진입할 때 한 번만 정한다**(`FeedSessionStore`, 기본 30분 유지).
커서가 없으면 새로 산정하고, 있으면 그때의 순서를 이어서 자른다 — 그래서 페이지가 어긋나지 않는다.
필터가 바뀌거나 끝까지 보면(풀 소진) 다시 산정한다. 순서는 **메모리에만** 있다(프레즌스와 같은 성격).
**끝까지 넘기면 앱이 처음부터 다시 받아 잇는다**(기획 4-1 "다시 반복하여 출력" · 2026-12-31): `nextCursor`가 없고 카드가 **한 명 이하** 남으면 커서 없이 부른다.
카드가 빠질 때만 부르므로 볼 사람이 0명이면 되풀이하지 않는다. 📌 다시 받은 쪽에는 아직 화면에 있는 그 한 명도 들어 있어 노출이 한 번 더 세어진다.

**한 번 보여준 상대는 15분간 후보에서 빠진다**(`feed_exposures`, V12). 스킵(`feed_skips`)과 다른 개념이다 —
넘기지 않고 지나간 상대도 잠시 안 나와야 같은 얼굴이 연달아 뜨지 않는다.
볼 게 다 떨어지면 스킵·15분을 모두 풀고 다시 채운다.

**카드의 두 제스처** — 헷갈리기 쉬워 여기 적어 둔다.
- **좌우 스와이프 = 사람을 넘긴다**(다음 카드). 카드가 손가락을 따라 기울고, 폭의 30%를 넘기거나 빠르게 튕기면 날아간다(`수정사항/20261231`, 앱 `SwipeDeck`).
  앱은 넘긴 뒤 **4명 이하**로 남으면 다음 쪽을 받고, 다음 **세 사람의 첫 사진**을 미리 받는다.
- **사진 어디를 눌렀다 떼면 = 그 사람의 다음 사진**, 마지막 장 다음은 1로(사용자 결정 2026-11-15 — 기획서의 좌/우 탭 구분을 없앰).
  카드 우상단에 `현재/N` 숫자(포스트 화면 `1/9`와 같은 크기·자리).
- 탭은 **tap-up**(누르고 뗌)으로 받는다 — 손가락이 닿자마자 넘기면 스와이프하려던 손짓이 사진을 넘긴다.

**[ON]·[NEW](기획서 261207 4-1)** — 카드 응답의 `online`·`newUser`.
- `online` = **지금 접속 중**(프레즌스 60초) **또는 마지막 활동(`users.last_seen_at`)이 최근 1시간 안**(기획서 261228 — 대화방·친구·한마디·[포스트 정보]의 `online`도 모두 같은 판정, 서버 `OnlineStatus`). Online Point(10점)도 같은 판정.
- `newUser` = 글쓴이가 **가입 7일 이내**(`users.created_at`). 각각 `app.presence.online-recent-hours`·`app.garden.new-user-days`로 바꿀 수 있다.

**열람 제한(기획서 261228 4-1)** — 무료 사용자는 상대의 사진을 **앞 2장까지** 본다(`app.garden.free-view-photos: 2`, 2026-12-31. 그전엔 메인 1장).
그래서 무료 회원의 포스트(공개 2장)에는 잠긴 사진이 없다 — 의도한 것(기획 답 12-31). [포스트 정보]도 같은 함수(`GardenService.viewablePhotos`).
오늘 자기 포스트에 **새 사진을 한 장** 올리면 열린다(기획서 261207부터 공유 단계가 없다 — 올리면 곧 공개 · 앨범패스·프라임은 항상 무제한).
⚠️ **자르는 일은 서버가 한다** — 잠긴 사진의 URL은 응답에 담기지 않는다. 화면에서만 가리면
API를 직접 부르는 것으로 뚫린다. 응답에 `photoLocked`(잠김 여부)와 `totalPhotos`(원래 장수)가 실려
클라가 "몇 장이 더 있다"를 안내할 수 있다.
**댓글(Plan_3 4-2 / 8-2 / 8-3)** — 세 화면의 규칙이 **완전히 같아** 한 구조를 쓴다.

> 🚨 **댓글 규칙 — 사용자 확정(2026-10-11), 포스트·달빛 한마디 공통.** 이 표가 정본이다.
>
> | 단계 | 누가 쓸 수 있나 | 몇 번 |
> |---|---|---|
> | **1차 댓글**(글에 다는 것) | **게시자(포스트 주인·한마디 작성자)를 뺀 모든 사용자** | 몇 번이든 — 달 때마다 새 대화(스레드)가 열린다 |
> | **2차 댓글**(1차의 대댓글) | **게시자만** | **1차 댓글 하나당 1번** |
> | **3차 댓글**(2차의 대댓글) | **그 1차 댓글을 쓴 사람만** | **2차 댓글 하나당 1번** |
> | 4차 이상 | 없음 — 3차 댓글은 **답글 대상으로 고를 수 없다** | — |
>
> 즉 **한 댓글 아래의 대화는 게시자와 댓글 단 사람 둘이서, 1차 → 2차 → 3차 세 마디로 끝난다**(한 댓글에 대댓글은 최대 2개).
> 더 이야기하려면 댓글 단 사람이 **1차 댓글을 새로** 달면 된다(그 아래에서 다시 세 마디).
> **게시자는 자기 글에 1차 댓글을 못 단다.**
>
> 📌 **2차는 1차 댓글 하나당 한 번만**(사용자 추가 2026-10-11). 3차도 한 번 — *"한 댓글에 대댓글은 총 2개가 끝"*.
> 그래서 한 1차 댓글 아래는 **언제나 한 줄**(1차 → 2차 → 3차)이고 가지가 갈라지지 않는다.
>
> ✅ **구현됨(2026-10-11, V30)** — 서버 `CommentService.resolveDepth`가 부모에 답글이 있으면 409 `COMMENT_ALREADY_REPLIED`, 동시에 두 번 들어온 요청은 DB 유니크 `uk_comments_parent(parent_id)`가 막는다(같은 409). 앱은 가든 `comments_sheet.dart`·한마디 `daily_detail_screen.dart`의 `_replyBlockedReason`이 미리 가리고 이유를 말한다 (⚠️ 앱 판정이 **두 파일에 한 벌씩** — 함께 고칠 것). 검증 `tools/verify/verify_comment_once.py`(17건).
>
> 구현(서버가 정본 판정, 앱은 헛걸음을 막으려 같은 규칙으로 미리 가린다):
> 2·3차 자격 = 공용 `CommentService.requireCounterpart` · 깊이 = `app.comment.max-depth`(3) ·
> 게시자 1차 금지 = **호출부 두 곳에 따로** — 포스트 `GardenService.addComment`(`COMMENT_OWN_POST`) ·
> 한마디 `DailyQuestionService.addComment`(`DAILY_ANSWER_SELF_COMMENT`). ⚠️ 한쪽만 고치면 갈라진다 — 함께 볼 것.
> 앱 `comments_sheet.dart`의 `_canReply`.

- **3단계까지**(댓글/대댓글/대대댓글). 그 이상은 `COMMENT_DEPTH_EXCEEDED`(409).
- 🚨 **한 스레드는 두 사람의 1:1 대화다** — **글쓴이**와 **그 스레드를 시작한 사람**.
  답글은 **번갈아** 달린다: `A가 글 → B가 댓글 → A가 답글 → B가 답글`.
  - **자기 댓글에 자기가 답글을 달 수 없다**(혼잣말이 이어지는 것을 막는다).
  - **제3자는 끼어들 수 없다.** 대신 **1단계 댓글로 새 스레드**를 열면 그때는 글쓴이와 1:1이 된다.
  - 규칙을 한 줄로 줄이면 **"답글은 부모를 쓴 사람의 상대만 단다"** 이고, 이 한 문장이 둘 다 막는다.
  - 어기면 `COMMENT_REPLY_NOT_ALLOWED`(403). 클라는 **줄을 눌러 답글 대상을 고르고**(4-2·8-2 "댓글 타겟 선택"),
    못 고르는 줄을 누르면 이 문장(또는 `COMMENT_DEPTH_EXCEEDED`)을 띄운다.
- 🚨 **댓글 하나에 답글은 하나**(2026-10-11, V30) — 이미 답글이 있는 댓글에 또 달면 `COMMENT_ALREADY_REPLIED`(409).
  판정 순서: 깊이(`COMMENT_DEPTH_EXCEEDED`) → 대화의 두 사람인가(`COMMENT_REPLY_NOT_ALLOWED`) → 이미 답글이 있는가.
  그래서 제3자에게는 "이미 답글이 있다"가 아니라 "이 대화의 사람이 아니다"가 나간다.
  동시에 두 번 보낸 답글은 DB 유니크(`uk_comments_parent`)가 막고 **같은 409**로 바꿔 돌려준다(500 아님).
- 🚨 **포스트 주인은 자기 포스트에 1단계 댓글을 못 단다**(2026-10-11 — 내 포스트 좋아요가 안 되는 것과 같다).
  어기면 `COMMENT_OWN_POST`(403). **답글(2단계)은 된다** — 위 스레드의 `A가 답글`이 그것이다.
  달빛 한마디도 같다(`DAILY_ANSWER_SELF_COMMENT`, 아래 §1.9) — ~~"달빛 한마디에는 이 제한이 없다"~~는 낡은 문장이었다(2026-10-11 고침).
- **50자**까지 — **코드포인트로 센다**(DB `VARCHAR`와 같은 단위, 2026-10-04부터. 전엔 UTF-16이라 이모지가 2였다).
  넘으면 `COMMENT_TOO_LONG`(400) — 숫자는 `field`로 실어 보내 ARB가 문장을 만든다.
- 목록의 각 줄: `id · parentId · depth · authorId · authorNickname · authorCountry · authorPhotoUrl · body · imageUrl · createdAt`.
  `authorCountry`(국기)·`authorPhotoUrl`(**얼굴 사진** = `user_profiles.photo_key`)은 2026-10-04에 더했다(4-2 시안).
- 번역은 창을 열 때 자리를 잡고(`POST /translate/comment-sheet`) 줄마다 `/translate`(`scope=COMMENT`).
  **같은 나라 사람의 댓글은 보내지 않는다.** 번역문은 원문 아래 회색 한 줄.
- **이미지 1장**. 포스트 사진과 같은 흐름(URL 발급 → 직접 업로드 → `imageKey`로 등록).
  키에 업로더 id가 들어 있어 **남의 키를 붙이면** `COMMENT_IMAGE_KEY_INVALID`(403).
- 목록은 서버가 **트리 순서로 평탄화**해 준다 — 부모 바로 뒤에 그 답글이 온다.
  클라는 `depth`만큼 들여쓰면 되고 재귀 조립을 하지 않는다.
- 수치는 `app.comment.max-length` · `app.comment.max-depth`.
- Engage 집계(`post_stats.comments`)는 **답글도 댓글로 센다**.
- 🙈 **차단·신고한 사이의 댓글은 서로 안 보인다**(사용자 2026-12-31, 포스트·한마디 공통, 검증 `verify_comment_hidden.py`) — 지우는 것이 아니라 **보는 사람에 따라** 뺀다.
  조건은 포스트와 같다(차단·신고, 양쪽 방향). 숨긴 댓글 **아래의 답글도 함께** 숨고, 댓글 수(가든 카드 · 내 포스트 · 친구 포스트 · 한마디)도 보이는 것만 센다.
  안 보이는 댓글에 답글을 달면 404 `COMMENT_PARENT_NOT_FOUND`. ⚠️ 한마디 [인기] 순서와 Engage 점수는 사람마다 달라지지 않게 **모든 댓글**로 센다.

`/translate`는 번역 API 키 설정 전엔 원문을 그대로 반환하는 패스스루로 동작(`app.translate.provider=none`), 추후 실제 번역 공급자로 전환. [05 서버구조 §9.2](05-server-structure.md#92-번역) 참고.
📌 **`provider=none`이면 무료 자리를 아예 쓰지 않는다** — 번역이 안 되는데 횟수만 깎을 수는 없다.

**구현됨(V7 → 재정의 V20).** 요청은 `{ text, targetLang, scope, targetId? }` — `scope`는 `COMMENT|CHAT|PROFILE|REQUEST`이고(`PROFILE`·`REQUEST`는 쿼터 밖 — 항상 무료)
`CHAT`일 때만 `targetId`(**대화방 id**)가 필요하다(없으면 `TRANSLATE_TARGET_REQUIRED`).
응답은 `{ text, provider, unlimited, remaining }` — `remaining`은 **소진 전에** 패스를 권하라고 주는 값이다.
쿼터 초과는 `TRANSLATE_QUOTA_EXCEEDED`(409).
**자동번역패스**(TRANSLATE_PASS) 보유·프라임 구독은 무제한, 프로필 보기는 항상 무료.

🚨 **자리마다 세는 단위가 다르다**(⑦단계에서 기획서와 맞췄다 — 값만 고치면 여전히 틀린다):

| 자리 | 단위 | 초기화 | 설정 |
|---|---|---|---|
| 댓글창 | **창을 여는 횟수** (창 하나 안의 댓글은 몇 개든 무료) | **영업일마다** | `free-comment-opens: 5` |
| 대화방 | **켜 둔 방의 수** | 🚨 **없다 — 평생 5개** | `free-chat-rooms: 5` |

⚠️ **대화방 자리는 방이 닫혀도 돌아오지 않는다**(기획 답변 2026-09-06).
방에 30일 수명이 생겼으므로(§1.6), 자리를 돌려주면 **방을 비우기만 해도 무한**이 된다.
그래서 `translate_rooms`(V20)는 방 상태를 보지 않고 **행 수**를 세고, 그 행은 지우지 않는다.

### 1.9 달빛 한마디 (기획서 261011 **9장** — 260919까지는 8장)
| Method | Path | 설명 | 화면 |
|--------|------|------|------|
| GET | `/daily-question/today?lang=` | 오늘의 질문·남은 시간·내가 답했는지(`answered`) | 9-1 타이틀 |
| GET | `/daily-question/answers?sort=&page=` | [답글 목록](LATEST/POPULAR). **내 답이 없으면 403** | 9-2 |
| GET | `/daily-question/answers/me` | 내 한마디(없으면 404) | 9-2 [내 한마디] |
| GET | `/daily-question/answers/:id` | [답글 상세]. **남의 것은 내 답이 있어야**(403) | 9-2 |
| POST | `/daily-question/answers` | [내 한마디 등록] — **≤200자(코드포인트)**, 사진 1장. **글이나 사진 중 하나만 있으면 된다** | 9-1 |
| POST | `/daily-question/answers/image:upload-url` | 사진 업로드 URL | 9-1 |
| POST | `/daily-question/answers/:id/like` | 좋아요(사람마다 한 번) | 9-2 |
| GET·POST | `/daily-question/answers/:id/comments` | **댓글 — 포스트와 같은 규칙** | 9-2 |

- 🚪 **내 답을 등록해야 남의 답을 본다**(261011 9-1) — 목록과 남의 상세는 그 전엔
  `DAILY_ANSWER_NOT_YET`(**403**). [내 한마디]의 404와 **같은 코드**라 앱 문구도 같다.
  댓글 조회는 막지 않았다 — 상세에 못 들어가면 댓글 창도 못 연다.
- ✏️ 답변글 **200자**(V29, 100 → 200). 시안 img24의 `0 / 300`은 **오류**(2026-10-11 기획자 확인).
  **코드포인트로 센다** — `body.length()`(UTF-16)로 세던 것을 고쳤다(함정 #82, 앱도 같은 단위).
- 목록 한 건(`DailyAnswerDto`)에 셀 재료가 더해졌다(2026-10-11): `photoUrl`(**얼굴 사진** —
  `user_profiles.photo_key`) · `online`(프레즌스) · `createdAt`. 셀은 접속 중이면 `● ON`, 아니면 `N분 전`.
- 🖼️ **사진만 올려도 등록된다**(수정사항 2026-12-24) — `body`를 비우거나 안 보내면 **빈 글자**로 저장. 둘 다 없으면 400 `VALIDATION_FAILED`.
  `DailyAnswerDto`에 **`gender`**(`MALE`/`FEMALE`)를 더했다 — 얼굴 사진이 없을 때 `PersonFace`가 그릴 그림.
- 참여 인원(`participants`)은 응답에 남아 있지만 **화면에서 뺐다**(261011 타이틀에 없다).
- 💬 댓글 한 건(`CommentDto`)에 **`authorAge`**(작성자 나이)를 더했다(2026-10-11) — [답글 상세] 시안의 `사쿠라 24`.
  공용 `comment/`라 포스트 댓글에도 실리지만 가든 댓글 창은 아직 그리지 않는다.
- 💬 **`authorGender`**(`MALE`/`FEMALE`)도 더했다(2026-12-24) — 얼굴 사진이 없을 때 `PersonFace`가 그릴 그림. 사진만 올린 댓글은 `body`가 빈 글자로 온다.
- 🙅 **내 한마디에는 좋아요도, 먼저 댓글도 못 한다**(2026-10-11 사용자 결정) — `DAILY_ANSWER_SELF_LIKE` ·
  `DAILY_ANSWER_SELF_COMMENT`(403). 남이 단 댓글에 **답글**은 된다(댓글 규칙 A → B → A의 B 자리).

- **KST 18시에 초기화**되고 새 질문이 나온다 — ①단계의 영업일 경계와 **같은 시계**다.
  `remainingSeconds`는 **서버가 계산**해 준다(기기 시계를 믿으면 사람마다 다른 시간이 보인다).
- **하루에 한 사람 한 글.** 두 번째는 `DAILY_ANSWER_ALREADY`(409) — DB 유니크가 최종 방어선이다.
- 질문 본문은 **콘텐츠**라 ARB에 없다. `daily_questions`에 **한·일 두 벌**로 두고 `lang`으로 고른다.
  후보는 `daily_question_bank`이며, 오늘 질문이 없으면 **처음 들여다본 사람이 만든다**
  (배치로 미리 만들면 한 번 실패했을 때 그날 이벤트가 통째로 빈다).
- **[인기] = 좋아요 + 댓글 합**(기획 9-2).
- 🚨 **경로·테이블에 콘텐츠 이름이 없다** — "달빛우편"이 "달빛 한마디"가 된 전례가 있어
  이름이 또 바뀌어도 ARB 문구만 고치면 되게 했다(docs/12 §6 E).

**댓글은 포스트와 한 표를 쓴다**(V14) — `comments(target_type, target_id)`.
두 화면(4-2 / 9-2)의 규칙이 문장까지 같아 표도 판정도 한 벌만 둔다.
⚠️ 대상이 두 종류가 되며 `posts` FK가 사라졌다 → **지난 영업일 정리 배치가 주인 없는 댓글을 지운다.**

### 1.5 대화 신청 (하이브리드: 생성=REST, 도착알림=소켓)
| Method | Path | 설명 | 화면 |
|--------|------|------|------|
| POST | `/chat-requests` | 대화 신청(targetUserId, message ≤100자 · **비워도 된다**) — **하루 무료 3회**(프라임 무제한) | 10 |
| GET | `/chat-requests/quota` | 신청 전 안내 `{ freeRemaining, freePerDay, maxLength, unlimited }` — 판정이 아니라 안내 | 10 |

**한마디 100자**(기획사항 2026-09-19 — **친구 신청과 통일**, V26). *"공백, 이모지, 특수문자까지 모두 문구로
취급. 줄바꾸기는 불가."* → 서버는 **코드포인트**로 세고(앞뒤 공백은 다듬은 뒤), 줄바꿈은 **공백으로 바꿔**
저장한다(거절하지 않는다). 넘치면 `VALIDATION_FAILED`(400) + `field`에 **한도 숫자**. 친구 신청도 같다.

**하루 무료 3회 · KST 18시(영업일) 초기화 · 프라임 무제한 — 루나는 없다**(기획서 261215 4-3, 2026-12-17 반영. 그전 2회).
**한마디는 선택** — 비우거나 안 보내면 빈 글자로 저장한다(261215 시안 "(선택)").
무료분을 다 쓰면 **409 `CHAT_REQUEST_FREE_EXHAUSTED`**(`field` = 하루 횟수) — 문구는 [MSG NUM2]
*"오늘의 무료 대화 신청을 모두 사용했어요. 프라임 멤버십 회원은 대화 신청을 제한 없이 자유롭게 이용할 수 있어요."*
앱은 안내에서 `freeRemaining = 0`이면 **버튼을 죽이지 않고** 누를 때 같은 문장을 띄운다(한마디를 쓰기 전에).
차단·신고 대상·거절 1일은 [MSG NUM1](`CHAT_TARGET_BLOCKED` · `CHAT_REQUEST_REJECTED_COOLDOWN`).
🗑 예전 규칙(하루 10회 + 이후 루나 5, `LUNA_INSUFFICIENT`)은 없앴다 — `chat_requests.luna_cost` 칼럼은 지난 기록 때문에 남고 이제 늘 0.
검증 `tools/verify/verify_chat_request_free.py`(20건).
성공 시 서버가 상대에게 `CHAT_REQ_INCOMING` 소켓 푸시 + 내 [보낸신청] 목록 생성.

### 1.6 대화방 (초기 로드=REST, 갱신=소켓)
| Method | Path | 설명 | 화면 |
|--------|------|------|------|
| GET | `/chat/rooms?offset=&limit=20` | 대화 목록 한 쪽 — `{ items, total, newIds }`(2026-12-31, 기획서 261228 6-1). **순서는 서버가 정한다**(`ChatListRules`): 안 읽음 > 온라인 > 최근 접속(기록 없음은 끝) > 마지막 메시지. `newIds` = 안 읽은 방 **전부**의 id — 탭 숫자(안 읽은 **사람** 수)는 이 길이다. `unreadText` = 상대가 보낸 **안 읽은 마지막 글**(사진·음성은 빼고, 없으면 `null`). `limit` 최대 100. **`offset`이 없으면 옛 앱용 전체 배열**(`lastMessage`도 옛 앱용으로 남김) | 11 |
| GET | `/chat/rooms/received?offset=&limit=20` | 받은 신청 목록 한 쪽 — `{ items, total, newIds }`(2026-12-31). 순서: 프라임 신청(하루, `priority_until`) > 안 열어 본 것 > 온라인 > 최근 접속 > 신청 시각. `newIds` = 안 열어 본 신청 전부. 항목은 상대 정보 · 한마디 · 신청 시각 · **`viewed`** · `partnerGender` · `partnerRegion` 지역 코드([대화 요청 수락] 팝업용, 없으면 `null`). `offset`이 없으면 옛 앱용 전체 배열 | 11 |
| GET | `/chat/rooms/sent` | 보낸 신청 목록 | 12 |
| GET | `/chat/rooms/:id/messages?cursor=` | 대화 히스토리(페이징) | 13 |
| POST | `/chat/rooms/:id:accept` | 신청 수락 → 매칭 대화로 이동 | 11 |
| POST | `/chat/rooms/:id:reject` | 신청 거절 | 11 |
| POST | `/chat/rooms/:id:leave` | 대화방 나가기(종료) | 15 |
| POST | `/chat/rooms:with/{targetUserId}` | **친구와의 방을 확보**(있으면 그 방, 없으면 새로) → `{ roomId }` | 22 |

종료·차단·신고된 항목은 목록에서 제거된다(어느 **한쪽**이 나가기·신고·차단만 해도 양쪽에서 사라진다 — 기획 6-1).
~~`대화 종료` 마크 30분 후 삭제~~ → 게이트와 함께 폐지. 지금은 아래 30일 규칙이 방의 수명이다.
> 종료된 방은 재사용되지 않음 — 같은 상대와 다시 매칭되면 새 `roomId`로 새 대화방이 생성됨(02 스키마 §1.5 참고). 클라는 roomId를 상대 userId 기준으로 캐싱하지 말 것.

**🚨 방에는 수명이 있다 — 30일간 대화가 없으면 배치가 `ENDED`로 닫는다**(기획 답변 2026-09-06).
판정 기준은 **마지막 메시지 시각, 없으면 방 생성 시각**이다(그래서 갓 만든 방은 안 닫힌다).
**친구 방도 예외가 아니다** — "친구 방"이라는 별도 개념은 없다.

그래서 친구 목록·[포스트 정보]의 `roomId`는 **언제든 `null`이 될 수 있다.**
[대화하기]는 `roomId`가 없으면 `POST /chat/rooms:with/{targetUserId}`로 방을 만들고 들어간다.
- **친구가 아니면 `403 FRIEND_NOT_MINE`** — 모르는 사이의 방은 대화 신청·수락으로만 생긴다
  (이 API로 열어 주면 신청 절차와 루나 비용을 통째로 건너뛴다).
- 이미 `ACTIVE`인 방이 있으면 그 `roomId`를 그대로 돌려준다(멱등).
- ⚠️ **무료 번역 자리는 방이 닫혀도 돌아오지 않는다**(평생 5개, §1.4).

### 1.7 친구 / 신고·차단 / 루나
| Method | Path | 설명 | 화면 |
|--------|------|------|------|
| GET | `/friends?offset=&limit=20&gender=&ageMin=&ageMax=&country=` | 친구 목록(ACCEPTED) 한 쪽 — `{ items, total, newIds }`(V40, 기획서 261228 7-1). **순서는 서버가 정한다**(`FriendListRules`): 상단 고정(늦게 고정한 것 위) > `unseen` > 온라인 > 최근 접속(기록 없음은 끝). `unseen`(N마크) = 새로 된 친구, 또는 **오늘 올린(사진 있는) 포스트가 내가 본 뒤에 바뀐** 친구. `newIds` = 전체에서 N인 `friendshipId`(탭 숫자 — 안 읽어 온 쪽까지). 항목: `roomId`·`online`·`lastSeenAt`·`region`·`pinned`·`pinnedAt`·`unseen`. `limit` 최대 100. ⚠️ `offset`이 없으면 **옛 앱용** 전체 배열 | 18 |
| POST | `/friends/:id:seen` | 그 친구의 소식을 봤다(V40, 204) — 앱이 [친구 포스트 정보]를 열 때 부른다. **보는 사람 쪽만**. 당사자가 아니면 403, 대기 중이면 409 | 7-1 |
| POST | `/friends/:id:pin` · `/friends/:id:unpin` | [친구 관리] 목록 상단 고정/해제(V27). `:id`는 friendshipId. **보는 사람 쪽만** 바뀐다. 당사자가 아니면 403, 대기 중인 신청이면 409 | 7-1 |
| GET | `/friends/requests?offset=&limit=20` | 받은 친구 요청 목록(PENDING) 한 쪽 — `{ items, total, newIds }`(V40). 순서: 안 본 것 > 온라인 > 최근 접속. `offset`이 없으면 옛 앱용 전체 배열. `partnerGender`(사진 없는 상대의 얼굴 그림용). 응답 `viewed`(V27) — 받는 사람이 `GET /users/:id/post-info`로 그 사람을 열면 true([받은 신청] `N`) | 18 |
| GET | `/friends/requests/sent` | 보낸 친구 요청 목록(PENDING) | 18 |
| POST | `/friends/requests` | 친구 **요청**(targetUserId) — 양방향, 상대 수락 필요 | 14,18 |
| POST | `/friends/requests/:id:accept` | 친구 요청 수락 → **상시 대화방 생성**(응답 `{friendshipId, roomId}`) | 18 |
| POST | `/friends/requests/:id:reject` | 친구 요청 거절(행 삭제 — 다시 요청 가능) | 18 |
| POST | `/friends/requests/:id:cancel` | 보낸 요청 취소 | 18 |
| DELETE | `/friends/:id` | 친구 삭제 — 상시 대화방도 함께 종료 | 19 |
| GET | `/friends/:id/today-post` | 친구 오늘의 포스트 팝업. `:id`는 **friendshipId**(당사자만 조회 가능). 공유 전이면 404 | 19 |
| POST | `/reports` | 신고(targetUserId, **reason 코드**, detail?) | 16 |
| POST | `/blocks` | 차단(targetUserId) — 이미 차단한 상대여도 200(멱등) | 17 |
| GET | `/luna/balance` | 보유 루나 | 6 |
| POST | `/luna/charge` | 루나 충전(결제) | 6 |

**신고 사유 코드**(시안 `팝업창/사용자 신고 팝업`, 2026-12-17부터 여섯): `ABUSIVE`(욕설 및 비매너) · `FALSE_INFO`(허위 정보 및 사칭) · `HARASSMENT`(괴롭힘 및 불쾌한 행동) · `SCAM`(사기 및 금전 요구) · `SEXUAL`(부적절한 성적 행위) · `SPAM`(광고 및 스팸).
화면 문구가 바뀌어도 저장값이 흔들리지 않도록 **코드로 보낸다**. 서버는 문자열을 그대로 저장한다(목록 검사 없음).
옛 앱이 보낸 값(그 전 일곱): `ILLEGAL_AD`(불법 광고 및 홍보) · `ROMANCE_SCAM`(로맨스 스캠) · `SEXUAL_DEEPFAKE`(허위 합성/편집한 성인물) · `ABUSIVE` · `COERCION`(강요 및 협박) · `PRIVACY_LEAK`(개인정보 유출) · `OTHER`(기타 — `OTHER: detail`로 저장). `detail`은 서버가 아직 받지만 지금 앱은 보내지 않는다.

**신고·차단 부수효과(둘 다 동일)** — 2026-09-06 기획서 6-2로 범위가 넓어졌다:
1. 두 사람 사이의 **대기 중인 대화 신청을 양방향으로 `BLOCKED`** → 양쪽 [받은 신청]에서 사라진다
2. **친구 관계 즉시 해제**(요청 중이든 성립이든) + 상대에게 `FRIEND_STATE(removed)`
3. **살아 있는 대화방 종료**(타입 무관) + 양쪽에 `ROOM_STATE(ended)`
4. 🚨 **서로의 포스트가 상대 가든에서 사라진다 — 양방향이다.** A가 B를 차단하면 **B의 목록에서도 A가 안 뜬다.**
   진입 시 정해진 순서에 남아 있어도 페이지를 채울 때 다시 걸러진다(스크롤 중에도 즉시 사라진다).
5. `GET /users/{id}/post-info`도 **409 `TARGET_BLOCKED_OR_REPORTED`** 로 막힌다 —
   목록에서만 빼면 낡은 목록이 상세로 들어오는 통로가 된다.

이후 그 상대에게는 대화 신청·친구 요청도 막힌다. 신고 사실 자체는 상대에게 알리지 않는다.

**받은 신청은 답하지 않으면 사라진다**(기획 6-2): 대화 신청·친구 신청 모두 **14일 무응답 시 만료**.
대화 신청은 `status = EXPIRED`(V24), 친구 신청은 **행 삭제**. 배치는 매일 18:10
(`app.scheduler.request-expiry-cron`), 기간은 `app.chat.request-expire-days` / `app.friend.request-expire-days`.
🚨 **만료는 거절이 아니다** — `REJECTED`로 두면 거절에 딸린 *1일 재신청 금지*가 걸려,
내가 답을 안 했을 뿐인데 상대가 다시 신청도 못 하게 된다.

**음성 메시지**(2026-08-23) — 바이트는 소켓을 지나지 않는다.
1. `POST /chat/rooms/{roomId}/voice:upload-url?contentType=audio/mp4` → `{ uploadUrl, storageKey }`
2. 그 `uploadUrl`로 파일 **PUT**(로컬 스토리지 모드에서는 우리 서버라 인증 헤더 필요)
3. 소켓 `CHAT_SEND`에 `type=VOICE` + `audioKey`(= 위 `storageKey`) + `audioDurationMs`
- `storageKey`는 `chat-voice/{보낸사람 id}/…` 형태이고, 서버가 **보내는 사람의 경로인지 확인**한다(남의 key 차단).
- 길이는 서버가 `app.chat.voice-max-duration-ms`(기본 30초)로 검사한다. 인코더 여유분 1초를 더 허용한다.
- **사진 메시지**(2026-12-24, V39)도 같은 순서다 — `POST /chat/rooms/{roomId}/image:upload-url?contentType=image/jpeg` → PUT →
  `CHAT_SEND`에 `type=IMAGE` + `imageKey` + `imageWidth`·`imageHeight`(px, 모르면 빼도 된다). key는 `chat-images/{보낸사람 id}/…`,
  아니면 `CHAT_IMAGE_KEY_INVALID`. 글과 함께 보내면 **메시지 두 개**(사진 → 글)다. 횟수 제한은 없다.
- **무료 5회는 계정당 평생**이다(⑦단계, `lifetime_usage` V21 — 초기화되지 않는다). 프라임이면 무제한.

친구는 **양방향(상호 동의)** — 요청→수락 시 친구가 되며 대화방이 만들어진다. 최대 친구 수는
`app.friend.max-count`(**100**, Plan_3에서 과금과 무관하게 통일). 내가 가득 차면 `FRIEND_LIMIT_EXCEEDED`,
**상대가** 가득 차면 `FRIEND_TARGET_LIMIT_EXCEEDED`(409) — 신청할 때와 수락할 때 모두 본다(기획서 261228 7-1).
⚠️ **"친구 방은 24시간 예외"는 폐지됐다**(2026-09-06) — 친구 방도 30일이면 닫히고, 필요하면
`POST /chat/rooms:with/{userId}`로 새로 만든다([02 §1.6](02-db-schema.md)).

### 1.8 유료 상점 / 구독 / 부스트 (BM, 기획 8장 · 화면 25~30)
| Method | Path | 설명 | 화면 |
|--------|------|------|------|
| GET | `/store/products` | 상품 카탈로그(프라임/루나상품/부스트/패스 가격·구성) | 25~30 |
| GET | `/me/wallet` | 내 재화·구독·엔티틀먼트 요약(루나, 구독상태, 활성 패스, 부스트 재고) | 6,25~30 |
| POST | `/store/purchases:verify` | **인앱결제 영수증 검증** → **상점 상품(부스트·포스트 앨범·자동 번역) 지급** / 구독 활성화(기획서 261111 — 루나 상점 폐지). 상점 구매분이 남아 있으면 **결제를 기록하기 전에** 409 `STORE_ALREADY_OWNED` | 26,27 |
| POST | `/store/webhooks/google` | Google RTDN 수신(갱신·취소·환불) — 서명 검증, `@NoAuth` | - |
| POST | `/store/webhooks/apple` | App Store Server Notifications V2 수신 — 서명 검증, `@NoAuth` | - |
| POST | `/me/subscription:cancel` | 자동갱신 해지(만료까지 유효) — [구독 관리] → 해지 팝업 [구독 해지] | 26 |
| POST | `/me/subscription:resume` | **해지 신청 취소** — 자동갱신을 다시 켠다(만료 전만, 아니면 404 `STORE_NOT_SUBSCRIBED` · 해지 안 한 구독은 409 `STORE_NOT_CANCELED`). `SubEndCancel` 시안 [해지 신청 취소] (2026-10-25) | 26 |
| ~~POST~~ | ~~`/store/luna:purchase`~~ | 🗑 **2026-11-14 삭제** — 루나 상점 폐지(기획서 261111). 개별 상품도 인앱결제(`purchases:verify`)로 산다 | - |
| POST | `/boosts:use` | 보유 부스트 사용(kind: POST/SPOTLIGHT) → 1시간 활성 | 28 |

**결제 흐름 (중요)** — 클라가 "샀다"고 말하는 것을 믿지 않는다.
```
① 클라: 스토어 결제창(in_app_purchase) → purchaseToken/영수증 획득
② 클라 → 서버: POST /store/purchases:verify
   { platform: GOOGLE|APPLE, productId, purchaseToken }
③ 서버: Google Play Developer API / App Store Server API로 **직접 검증**
   → 유효하면 루나 지급 또는 subscriptions/user_entitlements 활성화(02 §1.7)
   → purchaseToken을 저장해 **중복 지급 방지**(멱등)
④ 이후 갱신/취소/환불은 스토어 **웹훅**으로 수신해 상태 동기화
```
- **IAP 대상**: 현금이 오가는 것만 — **루나 충전 · 프라임 구독**. 루나로 사는 개별 상품(부스트·앨범패스·번역패스)은 앱 내부 재화 소비라 IAP 불필요(스토어 상품 등록 수를 줄이고, 가격을 서버 설정으로 조정 가능).
- 상품ID·가격은 **스토어 콘솔 + 서버 설정**에서 관리(코드 하드코딩 금지). `GET /store/products`는 카탈로그(구성·혜택)를 내려주고, 실제 표시 가격은 스토어 SDK가 제공하는 현지 가격을 쓰는 것이 원칙.
- 📌 **프라임 화면이 쓰는 값**(2026-10-25 `Scene_Shop/PrimeSub`): `GET /me/wallet`의 `subscriptionStartedAt`(구독 시작일) · `subscriptionExpiresAt`(다음 결제일 / 해지 뒤엔 이용 종료일) · `autoRenew`(관리 ↔ 해지 상태),
  `GET /store/products`의 `primePlans[].price` — **표시용 기준가(원)**, 설정 `app.store.prime-plans.*.price`(1개월 12,900 · 6개월 61,900). 실제 청구액은 스토어가 정하므로 **결제창이 붙으면 스토어 SDK 현지 가격으로 바꾼다**(막힌 것 E).
- 📌 **상점 화면이 쓰는 값**(2026-11-14 `Scene_Shop(New)`, 기획서 261111 10장): 카탈로그 `shopProducts[]`(`id·type·kind·price(원, 표시용 기준가)·quantity·durationDays·discount(○% 할인 표시값)`, 설정 `app.store.shop-products`) ·
  `GET /me/wallet`의 `boosts.POST_BOOST`(`prime`·`store` 매수, `activeSource`·`activeStartedAt`·`activeExpiresAt`) · `passes.{ALBUM_PASS,TRANSLATE_PASS}`(`primeStartedAt/ExpiresAt`·`storeStartedAt/ExpiresAt`) · `activeBoosts[].source·startedAt`.
  규칙(사용자 2026-11-14): **프라임 구독분을 먼저 쓴다**(부스트) · 프라임 부스트는 **30일마다 10개씩 더해지고**(안 쓰면 계속 쌓인다) · 부스트는 한 개씩 쓰는 물건이라 **구독이 끝나도 프라임 구독분이 남아** 계속 쓰고, 그때도 프라임 구독분부터 쓴다 · 앨범·자동 번역은 시간제라 **프라임 기간이 끝나면 프라임 구독분도 끝난다**(사용자 2026-11-15) · 상점 패스는 **프라임이 끝난 뒤부터** 흐른다(구독 중엔 멈춤, 산 뒤 프라임을 시작해도 남은 시간을 들고 멈춘다).
  `lunaPacks`는 서버 루나가 남아 있어 카탈로그에 그대로 나오지만 **화면은 없다**.
- LINE은 **로그인 provider일 뿐 결제 수단이 아님**(디지털 재화는 스토어 결제 강제).
- 광고 제거 혜택 → 광고 SDK(AdMob 등) 연동 필요.
- ⚠️ 인앱결제 정책·수수료·외부결제 허용 범위는 **국가별/시기별로 변동**되므로, BM 확정 시점에 각 스토어 최신 정책을 재확인할 것.
- **구현 상태(2026-08)**: 카탈로그·지갑·루나 개별구매·부스트 사용·구독 해지·영수증 검증(멱등)까지 동작. **영수증 실검증과 웹훅 서명 검증은 스토어 계정이 없어 미구현** — 개발용 `MockReceiptVerifier`(`app.store.mock-purchase-enabled`, local 전용)가 `dev-` 토큰만 통과시킨다. 웹훅은 200으로 받되 **상태를 바꾸지 않는다**(서명 검증 없이 본문을 믿으면 남의 구독을 조작할 수 있으므로).
- 혜택 판정은 [02 §1.7](02-db-schema.md) `subscriptions`/`user_entitlements`/`boost_inventory` 기준. `/me/wallet`이 클라가 화면(PASS 표시·버튼 상태)에 쓸 상태를 한 번에 내려줌.
- 프라임/앨범패스 보유자는 §1.3 포스트(8장·시간무제한·갤러리)·§1.4 열람 제한 해제. 부스트 활성 시 §1.4 Post Score의 Pick Point 반영.

---

## 2. WebSocket 실시간 프로토콜 (소켓 패킷)

### 2.1 봉투(Envelope)
```json
{ "op": "CHAT_SEND", "seq": 1024, "ts": 1720800000, "data": { } }
```
- `op`: opcode(패킷 종류) · `seq`: 클라 시퀀스(ACK 매칭·중복방지) · `ts`: 타임스탬프 · `data`: 페이로드
- 연결 유지: `PING/PONG` heartbeat. 밤샘 사용 대비 자동 재연결 + `seq` 기반 유실 복구.
- 서버 다중화: room 전달은 Redis Pub/Sub으로 노드 간 브로드캐스트(Redis 활성화 시).
- Redis는 선택 구성(설정으로 on/off). 비활성화 시(단일 인스턴스 운영 기준) 프레즌스·피드 랭킹은 인메모리/DB 직접 조회로 대체되어 서비스 동작에는 지장 없음. 다만 서버를 여러 대로 수평 확장하면 인스턴스 간 소켓 브로드캐스트·프레즌스 동기화를 위해 Redis가 사실상 필요.

### 2.2 Opcode 목록
| 방향 | op | data(요약) | 용도 |
|------|----|-----------|------|
| C→S | `AUTH` | `{ accessToken }` | 연결 직후 인증 |
| S→C | `AUTH_OK` / `AUTH_FAIL` | `{}` / `{code}` | 인증 결과. `code`가 `SESSION_REPLACED`면 다른 기기에서 로그인함(§1.1) — 갱신하지 말 것 |
| S→C | `SESSION_REPLACED` | `{ code }` | 🆕 같은 계정이 다른 기기에서 로그인 — 보낸 뒤 서버가 close 4001로 닫는다(§1.1) |
| C→S | `PING` / S→C `PONG` | `{}` | heartbeat/프레즌스 |
| C→S | `APP_STATE` | `{ active }` | 🆕 앱이 화면에 떠 있는가 — 내려갈 때 `false`, 돌아올 때 `true`. 안 보내면 떠 있는 것으로 본다. `false`면 대화 요청을 푸시로 보낸다(§1.1) |
| C→S | `ROOM_SUBSCRIBE` | `{ roomId }` | 채팅창 진입 |
| C→S | `CHAT_SEND` | `{ roomId, type?, body, audioKey?, audioDurationMs?, imageKey?, imageWidth?, imageHeight?, seq }` | 메시지 전송. `type`은 `TEXT`(기본)/`VOICE`/`IMAGE`. 거절되면 같은 `seq`의 `ERROR` |
| S→C | `CHAT_SENT_ACK` | `{ seq, messageId, type, audioUrl, audioDurationMs, imageUrl, imageWidth, imageHeight, ts }` | 전송 확인 |
| S→C | `CHAT_RECV` | `{ roomId, messageId, senderId, type, body, audioUrl, audioDurationMs, imageUrl, imageWidth, imageHeight, ts }` | 메시지 수신 |
| C→S | `CHAT_READ` | `{ roomId, lastMessageId }` | 읽음 처리 |
| S→C | `CHAT_READ_RECEIPT` | `{ roomId, readerId, lastMessageId }` | 읽음 수신 |
| S→C | `CHAT_REQ_INCOMING` | `{ requestId, fromUser }` | 새 대화 신청 도착 — **커밋 뒤에** 보낸다. 앱은 `/chat/rooms/received`에서 이 id를 찾아 [대화 요청 수락] 팝업을 띄운다 |
| S→C | `FRIEND_REQ_INCOMING` | `{ friendshipId, fromUserId, fromNickname }` | 새 친구 요청 도착 — **커밋 뒤에** 보낸다. 받는 이가 **보낸 이와의 채팅창**에 있으면 앱이 [받은 친구 신청] 팝업을 그 위에 바로 띄운다(기획 5-1) |
| S→C | `FRIEND_STATE` | `{ friendshipId, state: accepted\|rejected\|cancelled\|removed, roomId? }` | 친구 관계 변화 |
| S→C | `ROOM_STATE` | `{ roomId, state: accepted\|rejected\|ended }` | 대화방 상태 변화 |
| S→C | `PRESENCE_UPDATE` | `{ userId, online }` | 상대 온/오프라인 |
| S→C | `UNREAD_COUNT` | `{ roomId, count }` | 미확인 N 갱신 |
| S→C | `ERROR` | `{ code, message, seq? }` | 오류 |

> 🗑️ **`SYSTEM_CLOSE`는 삭제됐다**(2026-09-06). 06시 일괄 종료를 알리던 옵코드인데
> 게이트가 폐지되며 보낼 일이 없어졌고, 클라는 한 번도 처리한 적이 없다.
> 방이 닫히는 건 이제 **개별 방마다 `ROOM_STATE(ended)`** 로만 온다(30일 무대화, §1.6).

### 2.3 소켓 vs REST 요약
- 🔌 소켓: 채팅 송수신, 대화방 상태변화, 대화신청·친구요청 수신알림, 친구 관계 변화, 프레즌스, 미확인 카운트.
- 📦 REST: 인증, 프로필, 포스트(+사진 업로드), 피드/댓글, 대화신청 생성(루나), 목록/히스토리 조회, 친구, 신고·차단, 루나.
- 하이브리드: **대화 신청**(생성 REST → 도착 소켓), **대화방 목록**(초기 REST → 갱신 소켓).
