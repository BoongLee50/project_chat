"""테스트 서버 **안에서** 매일 18:02에 도는 작업 — 임시 유저 40명의 오늘 포스트 · 달빛 한마디를 채운다.

    python deploy/seed_demo.py <서버 IP> --daily-on     # 이 PC에서 켜기(파일 올리기 + crontab 등록)
    python deploy/seed_demo.py <서버 IP> --daily-off    # 끄기

18:00:01 정리 배치가 지난 영업일 것을 지운 **뒤**에 돈다. 도구는 `tools/demo/`를 그대로 쓰고 DB 접속만 바꾼다.
사진은 서버에 이미 올라가 있어 받지 않는다(처음 한 번은 `seed_demo.py`가 올린다).

🚨 **테스트 서버 전용.** 가짜 유저를 채우는 일이라 `server-setup.sh`·`deploy.sh`에는 일부러 넣지 않았다 —
정식 서버를 만들 때 따라 들어가면 안 된다. `demo/seed_*.py`·`people_photos.*`를 고치면 `--daily-on`을 다시 돌릴 것.
"""
import sys
import time
from datetime import datetime
from pathlib import Path

sys.stdout.reconfigure(encoding="utf-8")
HERE = Path(__file__).resolve().parent           # ~/moonlight/demo
sys.path.insert(0, str(HERE))
import people_photos  # noqa: E402
import seed_users  # noqa: E402
import seed_word  # noqa: E402

people_photos.ensure = lambda: 0
for mod in (seed_users, seed_word):
    mod.MYSQL = "docker"
    # 비밀번호는 db 컨테이너 안의 환경 변수로만 쓴다. 도구가 뒤에 붙이는 -N -B는 sh -c의 $1·$2로 들어가 무시된다.
    mod.DB = ["compose", "-f", str(HERE.parent / "docker-compose.yml"), "exec", "-T", "db", "sh", "-c",
              'exec mariadb -umoonlighttalk -p"$MARIADB_PASSWORD" moonlighttalk --default-character-set=utf8mb4 -N -B', "sh"]
sys.argv = [__file__]                            # 도구들이 옵션으로 읽지 않게

print("── %s" % datetime.now().strftime("%F %T"), flush=True)
for step in (seed_users.main, seed_word.main):
    for attempt in range(10):                    # 배포로 DB가 잠깐 내려가 있으면 1분 뒤 다시(최대 10번)
        try:
            step()
            break
        except SystemExit as e:
            print("실패(%d번째): %s" % (attempt + 1, e), flush=True)
            time.sleep(60)
    else:
        sys.exit("포기 — db 컨테이너를 볼 것")
