"""바깥 테스트 서버(Lightsail)에 데모 데이터를 넣는다 — 로컬 8080/8081에 넣던 것과 같은 것.

    python deploy/seed_demo.py 54.153.129.174          # ① 임시 유저 40명·오늘 포스트·달빛 한마디 + 사진 올리기
    python deploy/seed_demo.py 54.153.129.174 --me     # ② 내 계정에 대화방·친구·받은 신청 데모(폰에서 가입한 뒤)
    python deploy/seed_demo.py 54.153.129.174 --me --uid mock-dev-kakao-1a2b3c4d   # 계정을 골라서

공용 도구 `tools/demo/`를 **고치지 않고** 그대로 불러 쓴다. 그 스크립트들은 이 PC의 mysql.exe로 로컬 DB에
붙는데, 여기서는 그 자리를 "ssh → 서버의 db 컨테이너 mariadb"로 바꿔 끼운다.
DB 비밀번호는 서버 컨테이너 안의 환경 변수($MARIADB_PASSWORD)로만 쓰고 이 PC로 가져오지 않는다.

- ①은 언제든 다시 돌려도 된다(유저는 그대로, 오늘 포스트·한마디만 채운다).
  🚨 포스트·한마디는 KST 18:05 배치에 지워진다 — 다음 날 가든이 비면 ①을 다시 돌릴 것.
- ②는 폰에서 **목 로그인으로 가입(프로필까지)** 한 뒤에 돌린다. 테스트 서버 APK는 **기기별 계정**이라
  (`MOCK_LOGIN_PER_DEVICE` — 토큰이 `dev-kakao-1a2b3c4d`꼴) 공용 SQL이 찾는 `mock-dev-line`이 없다.
  그래서 SQL의 그 자리를 **가장 최근에 가입을 마친 목 계정**(또는 `--uid`)으로 바꿔 보낸다 — 버튼 종류는 상관없다.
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
ME_ACCOUNT = None  # (provider, provider_uid) — --me 때 정한다


def as_me(text):
    """공용 데모가 찾는 [LINE] 목 계정 자리를 고른 계정으로 바꾼다."""
    if ME_ACCOUNT is None:
        return text
    return LINE_ME.sub("provider = '%s' AND provider_uid = '%s'" % ME_ACCOUNT, text)


def remote_sql(text):
    p = subprocess.run(SSH + [REMOTE_SQL], input=as_me(text), capture_output=True, text=True, encoding="utf-8")
    if p.returncode != 0:
        sys.exit("SQL 실패:\n" + p.stderr)
    return p.stdout.strip()


def pick_me():
    if "--uid" in sys.argv:
        uid = sys.argv[sys.argv.index("--uid") + 1]
        row = remote_sql("SELECT provider, provider_uid, nickname FROM users WHERE provider_uid = '%s';" % uid.replace("'", ""))
    else:
        row = remote_sql("SELECT provider, provider_uid, nickname FROM users WHERE provider_uid LIKE 'mock-%' "
                         "AND nickname IS NOT NULL AND status = 'ACTIVE' ORDER BY created_at DESC LIMIT 1;")
    if not row:
        sys.exit("가입을 마친 목 계정이 없다 — 폰에서 로그인해 프로필까지 만든 뒤 다시 돌릴 것")
    provider, uid, nick = row.splitlines()[0].split("\t")
    print("내 계정: %s · %s · %s" % (nick, provider, uid))
    return provider, uid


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


def sql_file(name):
    out = remote_sql((DEMO / name).read_text(encoding="utf-8"))
    print("  %s ✓ %s" % (name, out[:200]))


def upload_photos():
    seed = UPLOADS / "seed"
    buf = io.BytesIO()
    with tarfile.open(fileobj=buf, mode="w:gz") as tar:
        tar.add(seed, arcname="seed")
    p = subprocess.run(SSH + ["sudo tar -xzf - -C " + VOLUME], input=buf.getvalue(), capture_output=True)
    if p.returncode != 0:
        sys.exit("사진 올리기 실패:\n" + p.stderr.decode("utf-8", "replace"))
    n = sum(1 for f in seed.rglob("*") if f.is_file())
    print("사진 %d장 → 서버 %s/seed (%.1f MB)" % (n, VOLUME, len(buf.getvalue()) / 1e6))


def main():
    if not ME:
        if not (UPLOADS / "seed" / "p1.png").exists():
            load("make_seed_photos").main()
        print("▶ 임시 유저 40명 · 오늘 포스트")
        run_with_args(load("seed_users"), [])
        print("▶ 달빛 한마디")
        run_with_args(load("seed_word"), [])
        print("▶ 사진 올리기")
        upload_photos()
    else:
        global ME_ACCOUNT
        ME_ACCOUNT = pick_me()
        print("▶ 내 계정 데모 — 대화방 · 친구 · 받은 신청 · 한마디 대댓글 판")
        for f in ["demo_talk.sql", "demo_friend.sql", "temp_received_requests.sql", "temp_friend_requests.sql"]:
            sql_file(f)
        run_with_args(load("seed_word"), ["--me"])
        upload_photos()


if __name__ == "__main__":
    main()
