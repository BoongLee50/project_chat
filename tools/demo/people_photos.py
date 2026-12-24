"""임시 유저의 **실사 인물 사진**을 받아 둔다 — `uploads/seed/people/` (저장소에 없는 폴더라 기기마다 한 번).

    python tools/demo/people_photos.py     # 없는 것만 받는다. seed_users.py가 알아서 부르므로 따로 돌릴 일은 드물다

🚨 **실존하는 사람이 아니다.** 전부 AI가 만든 가상 인물이다(사용자 2026-12-24 *"실제 존재하는 사람과 같은 사진으로"*) —
만남 앱의 가짜 프로필에 진짜 사람 사진을 쓰면 초상권 문제가 되므로, 다른 사진으로 바꿀 때도 이 원칙은 지킬 것.

출처: Hugging Face `willalexm/synthetic-identity-faces` (CC BY 4.0 — 출처 표시 조건).
누가 어느 인물·어느 장면을 쓰는지는 `people_photos.json`에 골라 두었다:
`{"temp-01": {"identity": …, "split": …, "face": 행번호, "main": 행번호, "posts": [행번호 …]}, "demo-f1": {… "posts" 없음}}`
행 번호는 데이터셋 버전에 묶이므로, 받을 때 **인물 이름이 맞는지 확인**하고 다르면 멈춘다.
"""
import io
import json
import sys
import time
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "server" / "server" / "uploads" / "seed" / "people"
KEY_DIR = "seed/people"
DATASET = "willalexm/synthetic-identity-faces"
PEOPLE = json.loads((Path(__file__).with_suffix(".json")).read_text(encoding="utf-8"))


def names(uid):
    """그 유저가 쓰는 사진: [(파일 이름, 행 번호)] — 첫 칸이 얼굴."""
    p, n = PEOPLE[uid], uid.replace("temp-", "").replace("demo-", "demo_")
    out = [("%s_face.jpg" % n, p["face"])]
    if "main" in p:
        out.append(("%s_main.jpg" % n, p["main"]))
    return out + [("%s_post%d.jpg" % (n, i + 1), row) for i, row in enumerate(p.get("posts", []))]


def key(uid, kind):
    """DB에 넣는 키. kind = face · main · post1…"""
    return "%s/%s_%s.jpg" % (KEY_DIR, uid.replace("temp-", "").replace("demo-", "demo_"), kind)


def _get(url):
    for i in range(8):
        try:
            return urllib.request.urlopen(url, timeout=40).read()
        except urllib.error.HTTPError as e:
            if e.code not in (429, 500, 502, 503):
                raise
        except OSError:
            pass
        time.sleep(15 * (i + 1))
    sys.exit("사진 받기 실패(잠시 뒤 다시 돌리면 이어받는다): " + url[:90])


def _fetch(uid):
    from PIL import Image  # 받을 때만 — 서버(PIL 없음)에서도 배정표는 읽는다
    p = PEOPLE[uid]
    todo = [(name, row) for name, row in names(uid) if not (OUT / name).exists()]
    if not todo:
        return 0
    # 같은 인물은 행이 이어져 있다(많아야 32장) — 한 번에 물어본다. 한 장씩 물으면 서버가 느리다.
    first, last = min(r for _, r in todo), max(r for _, r in todo)
    page = json.loads(_get("https://datasets-server.huggingface.co/rows?dataset=%s&config=default&split=%s"
                           "&offset=%d&length=%d" % (DATASET, p["split"], first, last - first + 1)))
    rows = {r["row_idx"]: r["row"] for r in page["rows"]}
    for name, row in todo:
        r = rows[row]
        if r["identity"] != p["identity"]:
            sys.exit("데이터셋이 바뀌었다 — %s 행이 %s가 아니라 %s" % (row, p["identity"], r["identity"]))
        img = Image.open(io.BytesIO(_get(r["image"]["src"]))).convert("RGB")
        img.save(OUT / name, quality=90)
    return len(todo)


def ensure():
    """없는 사진만 받는다. 새로 받은 장수를 돌려준다."""
    OUT.mkdir(parents=True, exist_ok=True)
    with ThreadPoolExecutor(3) as ex:
        return sum(ex.map(_fetch, PEOPLE))


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    print("새로 받은 사진 %d장 → %s" % (ensure(), OUT))
