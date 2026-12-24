"""바깥 테스트 서버(Lightsail)에 데모 데이터를 넣는다 — 로컬 8080/8081에 넣던 것과 같은 것.

    python deploy/seed_demo.py 54.153.129.174          # ① 임시 유저 40명·오늘 포스트·달빛 한마디 + 사진 올리기
    python deploy/seed_demo.py 54.153.129.174 --me     # ② 가입을 마친 목 계정(최근 둘)에 대화방·친구·받은 신청 데모
    python deploy/seed_demo.py 54.153.129.174 --me --uid mock-dev-kakao-1a2b3c4d [--uid …]   # 계정을 골라서(최대 둘)

    python deploy/seed_demo.py 54.153.129.174 --daily-on    # ③ 매일 18:02에 ①을 서버가 스스로 하게(--daily-off로 끈다)

공용 도구 `tools/demo/`를 **고치지 않고** 그대로 불러 쓴다. 그 스크립트들은 이 PC의 mysql.exe로 로컬 DB에
붙는데, 여기서는 그 자리를 "ssh → 서버의 db 컨테이너 mariadb"로 바꿔 끼운다.
DB 비밀번호는 서버 컨테이너 안의 환경 변수($MARIADB_PASSWORD)로만 쓰고 이 PC로 가져오지 않는다.

- ①은 언제든 다시 돌려도 된다(유저는 그대로, 오늘 포스트·한마디만 채운다).
  🚨 포스트·한마디는 KST 18:00:01 배치에 지워진다 — ③을 켜 두면 18:02에 다시 찬다(`seed_daily.py`).
- ②는 폰에서 **목 로그인으로 가입(프로필까지)** 한 뒤에 돌린다. 테스트 서버 APK는 **기기별 계정**이라
  (`MOCK_LOGIN_PER_DEVICE` — 토큰이 `dev-kakao-1a2b3c4d`꼴) 공용 SQL이 찾는 `mock-dev-line`이 없다.
  그래서 SQL의 그 자리를 **가장 최근에 가입을 마친 목 계정 둘**(또는 `--uid`)로 바꿔 보낸다 — 버튼 종류는 상관없다.
  · 받은 신청 두 SQL은 원래 두 칸([LINE]·[KAKAO])이라 첫째 → LINE 칸, 둘째 → KAKAO 칸.
  · `demo_talk`·`demo_friend`·한마디 `--me`는 한 계정용이다(다시 돌리면 먼저 비운다) → 첫째는 그대로 돌리고,
    둘째는 상대(demo- 유저)는 같이 쓰고 **방·메시지·신청·친구 관계·댓글 ID만 겹치지 않게** 바꿔 한 번 더 넣는다
    (`demo-b-…`·`temp-word-me2…` — 여전히 공용 CLEANUP의 `demo-%`·`temp-word-%`에 걸려 함께 지워진다).
"""
import importlib.util
import io
import re
import subprocess
import sys
import tarfile
from pathlib import Path

sys.stdout.reconfigure(encoding="utf-8")  # 윈도우 콘솔(cp949)에서 도구들의 "—" 출력이 죽지 않게

ROOT = Path(__file__).resolve().parents[1]
DEMO = ROOT / "tools" / "demo"
UPLOADS = ROOT / "server" / "server" / "uploads"
KEY = str(Path.home() / ".ssh" / "moonlight_lightsail")
VOLUME = "/var/lib/docker/volumes/moonlight_uploads/_data"

if len(sys.argv) < 2 or sys.argv[1].startswith("-"):
    sys.exit(__doc__)
HOST = "ubuntu@" + sys.argv[1]
ME = "--me" in sys.argv
SSH = ["ssh", "-i", KEY, "-o", "BatchMode=yes", HOST]
# 원격 mariadb. 도구들이 뒤에 붙이는 "-N" "-B"는 sh -c의 $0·$1로 들어가 무시된다 — 그래서 여기 안에 넣었다.
REMOTE_SQL = ("cd ~/moonlight && sudo docker compose exec -T db sh -c "
              "'exec mariadb -umoonlighttalk -p\"$MARIADB_PASSWORD\" moonlighttalk --default-character-set=utf8mb4 -N -B'")


LINE_ME = re.compile(r"provider\s*=\s*'LINE'\s+AND\s+provider_uid\s*=\s*'mock-dev-line'")
KAKAO_ME = re.compile(r"provider\s*=\s*'KAKAO'\s+AND\s+provider_uid\s*=\s*'mock-dev-kakao'")
ME_ACCOUNT = None    # (provider, provider_uid) — 공용 데모의 [LINE] 칸에 들어갈 계정
KAKAO_ACCOUNT = None  # 받은 신청 SQL의 [KAKAO] 칸에 들어갈 계정(둘째)
WORD_ME_SUFFIX = ""   # 둘째 계정의 한마디 판 — 'temp-word-me…' ID를 'temp-word-me2…'로


def as_me(text):
    """공용 데모가 찾는 목 계정 자리를 고른 계정으로 바꾼다."""
    if ME_ACCOUNT is not None:
        text = LINE_ME.sub("provider = '%s' AND provider_uid = '%s'" % ME_ACCOUNT, text)
    if KAKAO_ACCOUNT is not None:
        text = KAKAO_ME.sub("provider = '%s' AND provider_uid = '%s'" % KAKAO_ACCOUNT, text)
    if WORD_ME_SUFFIX:
        text = re.sub(r"'temp-word-me(?=[-'])", "'temp-word-me" + WORD_ME_SUFFIX, text)
    return text


def remote_sql(text):
    p = subprocess.run(SSH + [REMOTE_SQL], input=as_me(text), capture_output=True, text=True, encoding="utf-8")
    if p.returncode != 0:
        sys.exit("SQL 실패:\n" + p.stderr)
    return p.stdout.strip()


def pick_accounts():
    uids = [sys.argv[i + 1].replace("'", "") for i, a in enumerate(sys.argv) if a == "--uid"]
    if uids:
        rows = [remote_sql("SELECT provider, provider_uid, nickname FROM users WHERE provider_uid = '%s';" % u) for u in uids]
    else:
        rows = remote_sql("SELECT provider, provider_uid, nickname FROM users WHERE provider_uid LIKE 'mock-%' "
                          "AND nickname IS NOT NULL AND status = 'ACTIVE' ORDER BY created_at DESC LIMIT 2;").splitlines()
    rows = [r for r in rows if r]
    if not rows:
        sys.exit("가입을 마친 목 계정이 없다 — 폰에서 로그인해 프로필까지 만든 뒤 다시 돌릴 것")
    accounts = []
    for r in rows[:2]:
        provider, uid, nick = r.split("\t")
        print("계정: %s · %s · %s" % (nick, provider, uid))
        accounts.append((provider, uid))
    return accounts


# 둘째 계정용: 공용 SQL에서 "나와의 관계" INSERT만 골라 ID를 바꾼다(상대 demo- 유저·CLEANUP은 첫 번째 실행 것을 같이 쓴다).
REL_TABLES = ("chat_rooms", "chat_messages", "chat_requests", "friendships")


def second_account_sql(text):
    keep = []
    for stmt in re.split(r";[ \t]*\n", text):
        body = "\n".join(l for l in stmt.splitlines() if not l.lstrip().startswith("--")).strip()
        if body.startswith("SET @me") or any(body.startswith("INSERT INTO " + t + " ") for t in REL_TABLES):
            keep.append(re.sub(r"'demo-(r|m|q|fs)(\d)", r"'demo-b-\1\2", body))
    return ";\n".join(keep) + ";\n"


def load(name):
    spec = importlib.util.spec_from_file_location(name, DEMO / (name + ".py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    mod.MYSQL = SSH[0]
    mod.DB = SSH[1:] + [REMOTE_SQL]
    mod.run_sql = remote_sql  # 같은 원격 mariadb + 내 계정 바꿔 끼우기
    return mod


def run_with_args(mod, args):
    saved = sys.argv
    sys.argv = [mod.__file__] + args
    try:
        mod.main()
    finally:
        sys.argv = saved


def sql_file(name, transform=None):
    text = (DEMO / name).read_text(encoding="utf-8")
    out = remote_sql(transform(text) if transform else text)
    print("  %s%s ✓ %s" % (name, " (둘째 계정)" if transform else "", out[:200]))


def upload_photos():
    seed = UPLOADS / "seed" / "people"
    buf = io.BytesIO()
    with tarfile.open(fileobj=buf, mode="w:gz") as tar:
        tar.add(seed, arcname="seed/people")
    p = subprocess.run(SSH + ["sudo tar -xzf - -C " + VOLUME], input=buf.getvalue(), capture_output=True)
    if p.returncode != 0:
        sys.exit("사진 올리기 실패:\n" + p.stderr.decode("utf-8", "replace"))
    n = sum(1 for f in seed.rglob("*") if f.is_file())
    print("사진 %d장 → 서버 %s/seed/people (%.1f MB)" % (n, VOLUME, len(buf.getvalue()) / 1e6))


def daily(on):
    """서버의 crontab에 `seed_daily.py`를 걸거나 뗀다. 다른 줄(DB 백업)은 건드리지 않는다."""
    if on:
        load("people_photos").ensure()
        buf = io.BytesIO()
        with tarfile.open(fileobj=buf, mode="w:gz") as tar:
            # 사진 원본 — 18:00 배치가 업로드 폴더의 것은 지우므로 따로 한 벌 둔다.
            tar.add(UPLOADS / "seed" / "people", arcname="demo/people")
            for f in [DEMO / "seed_users.py", DEMO / "seed_word.py", DEMO / "people_photos.py",
                      DEMO / "people_photos.json", ROOT / "deploy" / "seed_daily.py"]:
                tar.add(f, arcname="demo/" + f.name)
        p = subprocess.run(SSH + ["tar -xzf - -C ~/moonlight"], input=buf.getvalue(), capture_output=True)
        if p.returncode != 0:
            sys.exit("파일 올리기 실패:\n" + p.stderr.decode("utf-8", "replace"))
    line = "2 18 * * * /usr/bin/python3 $HOME/moonlight/demo/seed_daily.py >> $HOME/moonlight/demo/daily.log 2>&1"
    cmd = "{ crontab -l 2>/dev/null | grep -v 'moonlight/demo/seed_daily.py' || true; %s } | crontab - && crontab -l"
    p = subprocess.run(SSH + [cmd % ('echo "%s";' % line if on else "")], capture_output=True, text=True, encoding="utf-8")
    if p.returncode != 0:
        sys.exit("crontab 실패:\n" + p.stderr)
    print("매일 채우기 %s — 지금 crontab:\n%s" % ("켬(18:02)" if on else "끔", p.stdout.strip()))


def main():
    if "--daily-on" in sys.argv or "--daily-off" in sys.argv:
        daily("--daily-on" in sys.argv)
    elif not ME:
        print("▶ 사진 받기(없는 것만) · 올리기")  # 데이터보다 먼저 — 앱이 빈 사진을 읽지 않게
        load("people_photos").ensure()
        upload_photos()
        print("▶ 임시 유저 40명 · 오늘 포스트")
        run_with_args(load("seed_users"), [])
        print("▶ 달빛 한마디")
        run_with_args(load("seed_word"), [])
    else:
        global ME_ACCOUNT, KAKAO_ACCOUNT, WORD_ME_SUFFIX
        accounts = pick_accounts()
        first, second = accounts[0], (accounts[1] if len(accounts) > 1 else None)
        print("▶ 대화방 · 친구 데모")
        ME_ACCOUNT = first
        for f in ["demo_talk.sql", "demo_friend.sql"]:
            sql_file(f)
        if second:
            ME_ACCOUNT = second
            for f in ["demo_talk.sql", "demo_friend.sql"]:
                sql_file(f, second_account_sql)
        seed = load("seed_users")
        remote_sql(seed.fill_sql(seed.build_users()))  # 데모 12명의 빈 자기소개·관심사·지역·접속
        print("▶ 받은 대화·친구 신청(임시 유저 10명씩)")
        ME_ACCOUNT, KAKAO_ACCOUNT = first, second
        for f in ["temp_received_requests.sql", "temp_friend_requests.sql"]:
            sql_file(f)
        KAKAO_ACCOUNT = None
        print("▶ 달빛 한마디 대댓글 판")
        word = load("seed_word")
        one_me = word.seed_me

        def seed_me_each(*a):
            global ME_ACCOUNT, WORD_ME_SUFFIX
            for i, acc in enumerate(accounts):
                ME_ACCOUNT, WORD_ME_SUFFIX = acc, ("" if i == 0 else str(i + 1))
                one_me(*a)
            WORD_ME_SUFFIX = ""
        word.seed_me = seed_me_each
        run_with_args(word, ["--me"])
        upload_photos()


if __name__ == "__main__":
    main()
