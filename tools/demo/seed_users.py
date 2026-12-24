"""임시 유저 40명 — 가든·대화방·친구 화면이 사람으로 찼을 때 어떻게 보이는지 보려는 데이터.

    python tools/demo/seed_users.py            # 없으면 만들고, 오늘 포스트를 채운다(관계는 안 건드림)
    python tools/demo/seed_users.py --reset    # 40명을 지우고 처음부터(그들과의 관계도 함께 사라진다)
    python tools/demo/seed_users.py --clean    # 지우기만
    python tools/demo/seed_users.py --ties     # (선택) [LINE] 목 계정에 대화 6·신청 4·친구 8·친구 신청 4를 붙인다

한국 남 10 · 한국 여 10 · 일본 남 10 · 일본 여 10. 나이는 18~44 랜덤(시드 고정이라 돌릴 때마다 같다).
전원에게 **얼굴 사진**(`photo_key` — 목록·셀) · **자유 사진**(`main_photo_key` — [미리 보기] 큰 칸) ·
**오늘 공유한 포스트 1~9장**(가든 카드, 사람마다 장수가 다르다)을 넣는다. 자기소개·관심사(0~3)·활동 지역(1곳)도 섞어서.
포스트가 3장 이상인 사람에게는 **앨범 패스**도 준다 — 무료 회원은 남에게 2장까지만 보여서, 없으면 장수를 다르게 넣은 뜻이 없다.

🚨 **포스트는 오늘 영업일 것이라 KST 18:00 배치에 지워진다.** 다음 날 가든이 비면 **옵션 없이** 다시 돌릴 것 —
유저는 그대로 두고 오늘 포스트만 채운다(사진 파일도 있으면 다시 안 받는다, 몇 초).
📌 **기본 실행은 유저를 지우지 않는다.** 다른 작업에서 이 40명과 대화·친구 관계를 만들어 두었을 수 있어서다
(유저를 지우면 그 관계가 전부 함께 사라진다). 처음부터 다시 하려면 `--reset`.

관계는 기본으로 **붙이지 않는다**(2026-10-04 사용자 결정 — 관계는 각 콘텐츠 작업에서 직접 만든다).
`--ties`를 줄 때만 [LINE] 목 로그인 계정(`mock-dev-line`)에 붙인다.

전부 `temp-` 접두어다(`demo-`·`seed-`·`mock-verify-` 와 겹치지 않는다).
사진은 **AI가 만든 가상 인물의 실사 사진**이다(2026-12-24 — 그전엔 실루엣 그림). 같은 사람이 얼굴·프로필·포스트에
이어서 나온다. 받기·출처·배정은 `people_photos.py`, 파일은 `uploads/seed/people/`(gitignore — 기기마다 처음 한 번 받는다).
"""

import random
import subprocess
import sys
from datetime import datetime, timedelta, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))  # deploy/seed_demo.py가 불러 쓸 때도 찾게
import people_photos  # noqa: E402

MYSQL = r"D:/dev-tools/mariadb-11.4.5-winx64/bin/mysql.exe"
DB = ["-umoonlighttalk", "-pmoonlighttalk", "moonlighttalk", "--default-character-set=utf8mb4"]
KST = timezone(timedelta(hours=9))
ROLLOVER_HOUR = 18  # app.session.rollover-hour

KR_M = ["민준", "서준", "도윤", "예준", "시우", "하준", "지호", "주원", "현우", "건우"]
KR_F = ["서연", "지민", "하은", "수빈", "윤아", "지유", "채은", "예나", "소율", "다은"]
JP_M = ["はると", "ゆうと", "そうた", "大翔", "蓮", "湊", "りく", "陽太", "かいと", "悠真"]
JP_F = ["ゆい", "さくら", "ひなた", "陽菜", "結衣", "あかり", "芽依", "りん", "美咲", "こはる"]

KR_INTRO = [
    "주말엔 사진 찍으러 돌아다녀요. 편하게 이야기해요!",
    "야경 보는 걸 좋아해요 🌙 일본 여행 계획 중이에요",
    "카페 투어랑 전시회 좋아합니다. 추천 받아요",
    "운동 끝나고 보는 밤하늘이 제일 좋아요",
    "일본어 공부 중이에요. 같이 대화해요 :)",
    "퇴근길 노을 사진 모으는 중",
    None, None,
]
JP_INTRO = [
    "韓国ドラマが大好きです！よろしくお願いします",
    "夜の散歩が好きです🌙 韓国語を勉強中です",
    "カフェ巡りと写真が趣味です。気軽に話しかけてね",
    "週末はよくキャンプに行きます",
    "ソウルに旅行したいです！おすすめ教えてください",
    "音楽とアニメが好き。仲良くしてください",
    None, None,
]
# 관심사 39종(2026-11-28 기획 표 · 앱 ProfileCatalog.interestGroups)
INTERESTS = ["INT%03d" % n for n in range(1, 40)]
KR_REGIONS = ["KR01", "KR01", "KR04", "KR03", "KR05", "KR07",
              "KR06", "KR02-01", "KR02-02", "KR02-05"]
JP_REGIONS = ["JP13", "JP13", "JP27-01", "JP26-01", "JP23-01", "JP14-01",
              "JP40-01", "JP01-01", "JP28-01", "JP04-01"]


# ───────────────────────── 데이터 ─────────────────────────

def build_users():
    rnd = random.Random(20261004)
    now_year = datetime.now(KST).year
    users, n = [], 0
    for country, gender, names in (("KR", "MALE", KR_M), ("KR", "FEMALE", KR_F),
                                   ("JP", "MALE", JP_M), ("JP", "FEMALE", JP_F)):
        for name in names:
            n += 1
            seen = rnd.choice([timedelta(minutes=rnd.randint(1, 50)), timedelta(hours=rnd.randint(1, 20)),
                               timedelta(days=rnd.randint(1, 20)), None])
            users.append({
                "n": n, "id": "temp-%02d" % n, "nickname": name, "country": country, "gender": gender,
                "birth_year": now_year - rnd.randint(18, 44),
                "intro": rnd.choice(KR_INTRO if country == "KR" else JP_INTRO),
                "interests": rnd.sample(INTERESTS, rnd.choice([0, 1, 2, 3, 3, 3])),
                "region": rnd.choice(KR_REGIONS if country == "KR" else JP_REGIONS) if rnd.random() < 0.85 else None,
                "seen": seen, "photos": len(people_photos.PEOPLE["temp-%02d" % n]["posts"]),
            })
            rnd.randint(1, 4)  # 옛 포스트 장수 자리 — 빼면 뒷사람들의 나이·소개가 달라진다
    return users


def q(v):
    if v is None:
        return "NULL"
    return "'" + str(v).replace("\\", "\\\\").replace("'", "''") + "'"


def ago(delta):
    return "NULL" if delta is None else "NOW() - INTERVAL %d SECOND" % int(delta.total_seconds())


def since_rollover():
    """영업일이 시작된 뒤 흐른 초 — 글 시각이 영업일 시작보다 앞서지 않게(18:02 자동 채우기)."""
    now = datetime.now(KST)
    start = now.replace(hour=ROLLOVER_HOUR, minute=0, second=0, microsecond=0)
    return int(((now - start) if now >= start else (now - start + timedelta(days=1))).total_seconds())


def session_date():
    now = datetime.now(KST)
    return (now - timedelta(days=1)).date() if now.hour < ROLLOVER_HOUR else now.date()


CLEAN = """
DELETE FROM chat_messages   WHERE sender_id LIKE 'temp-%' OR room_id IN (SELECT id FROM chat_rooms WHERE user_a LIKE 'temp-%' OR user_b LIKE 'temp-%');
DELETE FROM translate_rooms WHERE room_id IN (SELECT id FROM chat_rooms WHERE user_a LIKE 'temp-%' OR user_b LIKE 'temp-%');
DELETE FROM chat_rooms      WHERE user_a LIKE 'temp-%' OR user_b LIKE 'temp-%';
DELETE FROM chat_requests   WHERE from_user LIKE 'temp-%' OR to_user LIKE 'temp-%';
DELETE FROM reports         WHERE reporter_id LIKE 'temp-%' OR target_id LIKE 'temp-%';
DELETE FROM users           WHERE id LIKE 'temp-%';
"""


def pair(a, b):
    return "CONCAT(LEAST(%s,%s),'_',GREATEST(%s,%s))" % (a, q(b), a, q(b))


def ties_sql():
    """[LINE] 목 로그인 계정과의 관계. @me가 NULL이면 INSERT … SELECT … WHERE @me IS NOT NULL 로 전부 건너뛴다."""
    s = ["SET @me = (SELECT id FROM users WHERE provider='LINE' AND provider_uid='mock-dev-line');"]
    # 대화 중 6 — 묶음마다 섞어서. 몇 칸은 안 읽음(N), 하나는 오래된 대화(시각 숨김 확인은 30일 넘어야 해서 생략)
    rooms = [("temp-01", "오늘 올린 야경 사진 어디서 찍었어요?", 3, True),
             ("temp-12", "저도 그 카페 가 봤어요! 분위기 정말 좋죠", 40, False),
             ("temp-23", "はじめまして！写真すごくきれいですね", 90, True),
             ("temp-34", "今度ソウルに行くので、おすすめ教えてください！", 300, False),
             ("temp-05", "네 좋아요 다음에 또 이야기해요 :)", 1500, False),
             ("temp-37", "おやすみなさい🌙", 4000, True)]
    for i, (uid, body, minutes, unread) in enumerate(rooms, 1):
        rid = "temp-r%d" % i
        s.append("INSERT INTO chat_rooms (id, user_a, user_b, status, type, active_pair_key, created_at) "
                 "SELECT %s, @me, %s, 'ACTIVE', 'MATCH', %s, NOW() - INTERVAL 3 DAY FROM DUAL WHERE @me IS NOT NULL;"
                 % (q(rid), q(uid), pair("@me", uid)))
        s.append("INSERT INTO chat_messages (id, room_id, sender_id, type, body, created_at, read_at) "
                 "SELECT %s, %s, @me, 'TEXT', '안녕하세요!', NOW() - INTERVAL %d MINUTE, NOW() FROM DUAL WHERE @me IS NOT NULL;"
                 % (q(rid + "-m1"), q(rid), minutes + 30))
        s.append("INSERT INTO chat_messages (id, room_id, sender_id, type, body, created_at, read_at) "
                 "SELECT %s, %s, %s, 'TEXT', %s, NOW() - INTERVAL %d MINUTE, %s FROM DUAL WHERE @me IS NOT NULL;"
                 % (q(rid + "-m2"), q(rid), q(uid), q(body), minutes, "NULL" if unread else "NOW()"))
    # 받은 대화 신청 4 — 둘은 안 열어 봄(N)
    reqs = [("temp-08", "프로필 사진 분위기가 너무 좋아서 연락드려요! 이야기 나눠요", 7, False),
            ("temp-27", "はじめまして！韓国の話を聞かせてください😊", 25, False),
            ("temp-15", "같은 동네네요! 산책 좋아하시면 이야기해요", 180, True),
            ("temp-39", "写真の雰囲気が好きです。仲良くしてください！", 600, True)]
    for i, (uid, msg, minutes, viewed) in enumerate(reqs, 1):
        s.append("INSERT INTO chat_requests (id, from_user, to_user, message, status, luna_cost, created_at, viewed_at) "
                 "SELECT %s, %s, @me, %s, 'PENDING', 0, NOW() - INTERVAL %d MINUTE, %s FROM DUAL WHERE @me IS NOT NULL;"
                 % (q("temp-q%d" % i), q(uid), q(msg), minutes,
                    "NOW() - INTERVAL %d MINUTE" % (minutes // 2) if viewed else "NULL"))
    # 친구 8 — 둘은 어제 친구가 됨(신규 N), 하나는 내가 고정
    friends = [("temp-02", 20, True), ("temp-13", 1, False), ("temp-24", 9, False), ("temp-31", 1, False),
               ("temp-06", 40, False), ("temp-17", 12, False), ("temp-28", 25, False), ("temp-36", 5, False)]
    for i, (uid, days, pinned) in enumerate(friends, 1):
        s.append("INSERT INTO friendships (id, requester_id, addressee_id, status, pair_key, created_at, accepted_at, requester_pinned_at) "
                 "SELECT %s, @me, %s, 'ACCEPTED', %s, NOW() - INTERVAL %d DAY, NOW() - INTERVAL %d DAY, %s FROM DUAL WHERE @me IS NOT NULL;"
                 % (q("temp-fs%d" % i), q(uid), pair("@me", uid), days + 1, days,
                    "NOW() - INTERVAL 1 HOUR" if pinned else "NULL"))
    # 받은 친구 신청 4 — 둘은 안 열어 봄(N)
    freqs = [("temp-09", "대화 즐거웠어요! 친구로 지내요 :)", 12, False),
             ("temp-30", "お話しできて楽しかったです！友達になってください", 50, False),
             ("temp-19", "사진 취향이 비슷해서 친구 신청 보내요", 240, True),
             ("temp-40", "これからもよろしくね！", 900, True)]
    for i, (uid, msg, minutes, viewed) in enumerate(freqs, 1):
        s.append("INSERT INTO friendships (id, requester_id, addressee_id, status, pair_key, message, created_at, viewed_at) "
                 "SELECT %s, %s, @me, 'PENDING', %s, %s, NOW() - INTERVAL %d MINUTE, %s FROM DUAL WHERE @me IS NOT NULL;"
                 % (q("temp-fq%d" % i), q(uid), pair("@me", uid), q(msg), minutes,
                    "NOW() - INTERVAL %d MINUTE" % (minutes // 2) if viewed else "NULL"))
    s.append("SELECT IF(@me IS NULL, 'LINE 목 계정 없음 — 대화방·친구 칸은 건너뜀', CONCAT('관계 연결: ', @me));")
    # 두 번 돌려도 깨지지 않게 — 이미 있는 관계(같은 id·같은 pair_key)는 건너뛴다
    return "\n".join(s).replace("INSERT INTO", "INSERT IGNORE INTO")


def users_sql(users, existing):
    """없는 사람만 만든다 — 있는 사람의 프로필은 손대지 않는다(다른 작업에서 바꿔 뒀을 수 있다)."""
    s = []
    for u in users:
        uid = u["id"]
        if uid in existing:
            continue
        s.append("INSERT INTO users (id, provider, provider_uid, nickname, birth_year, gender, country, created_at, last_seen_at) "
                 "VALUES (%s,'GOOGLE',%s,%s,%d,%s,%s, NOW() - INTERVAL 30 DAY, %s);"
                 % (q(uid), q(uid), q(u["nickname"]), u["birth_year"], q(u["gender"]), q(u["country"]), ago(u["seen"])))
        s.append("INSERT INTO user_profiles (user_id, photo_key, main_photo_key, intro, updated_at) VALUES (%s,%s,%s,%s, NOW());"
                 % (q(uid), q(people_photos.key(uid, "face")), q(people_photos.key(uid, "main")), q(u["intro"])))
        for code in u["interests"]:
            s.append("INSERT INTO user_interests (user_id, code) VALUES (%s,%s);" % (q(uid), q(code)))
        if u["region"]:
            s.append("INSERT INTO user_regions (user_id, code) VALUES (%s,%s);" % (q(uid), q(u["region"])))
    return "\n".join(s)


def posts_sql(users, sdate):
    """오늘 영업일 포스트. 이미 있으면 그대로 둔다 — 오늘 달린 좋아요·댓글이 지워지지 않게.

    id에 날짜를 넣는 이유: 배치가 안 돌아 어제 포스트가 남아 있어도 **id가 부딪히지 않게**.
    (지난 날짜 temp 포스트는 여기서 치운다 — 배치가 하는 일을 대신할 뿐이다.)
    """
    tag_ = str(sdate).replace("-", "")
    s = ["DELETE FROM posts WHERE user_id LIKE 'temp-%%' AND session_date <> %s;" % q(sdate)]
    step = min(180, since_rollover() / (len(users) + 1))  # 한 사람에 3분 간격, 영업일이 막 시작했으면 그 안으로 좁힌다
    for u in users:
        uid, pid = u["id"], "%s-p%s" % (u["id"], tag_)
        # 공유 시각을 사람마다 조금씩 어긋나게 — 가든 순서가 한 줄로 몰리지 않게
        s.append("INSERT IGNORE INTO posts (id, user_id, session_date, published_at, content_updated_at) "
                 "VALUES (%s,%s,%s, NOW() - INTERVAL %d SECOND, NOW() - INTERVAL %d SECOND);"
                 % (q(pid), q(uid), q(sdate), u["n"] * step, u["n"] * step))
        for i in range(u["photos"]):
            s.append("INSERT IGNORE INTO post_photos (id, post_id, user_id, storage_key, order_idx) "
                     "SELECT %s,%s,%s,%s,%d FROM posts WHERE id = %s;"
                     % (q("%s-%d" % (pid, i + 1)), q(pid), q(uid),
                        q(people_photos.key(uid, "post%d" % (i + 1))), i, q(pid)))
        s.append("UPDATE posts SET main_photo_id = %s WHERE id = %s AND main_photo_id IS NULL;" % (q(pid + "-1"), q(pid)))
    return "\n".join(s)


def run_sql(text):
    p = subprocess.run([MYSQL, *DB, "-N", "-B"], input=text, capture_output=True, text=True, encoding="utf-8")
    if p.returncode != 0:
        sys.exit("SQL 실패:\n" + p.stderr)
    return p.stdout.strip()


def photos_sql(users):
    """이미 있던 사람의 옛 그림(`seed/temp/`)을 실사로 갈고, 3장 이상인 사람에게 앨범 패스를 준다.

    사진이 `seed/`가 아니면(앱에서 바꾼 것) 건드리지 않는다. 대화방·친구 데모의 `demo-` 유저도 있으면 같이 간다 —
    사진 없는 칸을 보려고 일부러 비워 둔 두 명(demo-u4·demo-f4)은 그대로 둔다.
    """
    s = []
    for uid in people_photos.PEOPLE:
        s.append("UPDATE user_profiles SET photo_key = %s WHERE user_id = %s AND photo_key LIKE 'seed/%%';"
                 % (q(people_photos.key(uid, "face")), q(uid)))
        if uid.startswith("temp-"):
            s.append("UPDATE user_profiles SET main_photo_key = %s WHERE user_id = %s AND main_photo_key LIKE 'seed/%%';"
                     % (q(people_photos.key(uid, "main")), q(uid)))
    for u in users:
        if u["photos"] > 2:
            s.append("INSERT INTO user_entitlements (user_id, kind, source, started_at, expires_at) "
                     "VALUES (%s,'ALBUM_PASS','STORE', NOW(), NOW() + INTERVAL 1 YEAR) "
                     "ON DUPLICATE KEY UPDATE expires_at = VALUES(expires_at);" % q(u["id"]))
    return "\n".join(s)


def main():
    if "--clean" in sys.argv or "--reset" in sys.argv:
        run_sql(CLEAN)
        print("temp- 유저와 그들과의 관계를 모두 지웠다(사진 파일은 남겨 둠: %s)" % people_photos.OUT)
        if "--clean" in sys.argv:
            return
    users = build_users()
    made = people_photos.ensure()
    sdate = session_date()
    existing = set(run_sql("SELECT id FROM users WHERE id LIKE 'temp-%'").split())
    sql = users_sql(users, existing) + "\n" + photos_sql(users) + "\n" + posts_sql(users, sdate)
    if "--ties" in sys.argv:
        sql += "\n" + ties_sql()
    out = run_sql(sql)
    print("사진 %d장 새로 받음 → %s" % (made, people_photos.OUT))
    print("유저: 새로 %d명 · 있던 %d명은 그대로" % (len(users) - len(existing & {u['id'] for u in users}), len(existing)))
    print("영업일 %s 포스트 채움(KST 18:00 배치에 지워진다 — 그 뒤엔 옵션 없이 다시 돌릴 것)" % sdate)
    if out:
        print(out)


if __name__ == "__main__":
    main()
