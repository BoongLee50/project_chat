"""빌드해서 구글 드라이브 `달빛톡/빌드` 폴더에 올린다 — 최대 5개, 6개째가 되면 가장 오래된 것을 지운다.

사용자 결정(2026-12-12):
  - 빌드하면 드라이브 `빌드` 폴더에 올려 구글 드라이브로 자동으로 들어가게 한다(PC의 드라이브 앱이 동기화).
  - 폴더 안 빌드 파일은 **최대 5개**. 6개가 되는 순간 가장 오래된 것 하나를 지운다.
  - 빌드는 전부 AWS 테스트 서버(`AppConfig.apiBaseUrl` 기본값)에 붙는다 — 공통 규칙 §5.

    python tools/build/publish_build.py              # 빌드(릴리스 · 기기별 목 로그인) → 올리기 → 5개 정리
    python tools/build/publish_build.py --no-build   # 이미 만든 app-release.apk만 올리기
    python tools/build/publish_build.py --dry-run    # 무엇을 올리고 지울지 보기만

파일 이름: `YYYYMMDD-N.apk`(그날 N번째, 한국 시간). 오래된 순서도 이 이름(날짜 → N)으로 정한다.
바로 앞 빌드와 바이트까지 같으면 올리지 않는다(같은 빌드가 자리를 차지하지 않게).
드라이브 경로는 기기마다 다를 수 있다 — `MOONLIGHT_BUILD_DIR` 환경변수로 바꾼다.
"""
from __future__ import annotations

import argparse
import datetime as dt
import filecmp
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
APK = ROOT / 'build' / 'app' / 'outputs' / 'flutter-apk' / 'app-release.apk'
DEFAULT_DIR = 'G:/.shortcut-targets-by-id/16J-v7zLfufEWJm6ywqeqlbo6QMvFoEE4/달빛톡/빌드'
KEEP = 5
NAME = re.compile(r'^(\d{8})-(\d+)\.apk$')
KST = dt.timezone(dt.timedelta(hours=9))


def build() -> None:
    flutter = shutil.which('flutter') or shutil.which('flutter.bat')
    if not flutter:
        sys.exit('flutter를 찾을 수 없다')
    # 기본 주소 = AWS 테스트 서버. 실키가 오기 전까지 릴리스도 목 로그인(서버 dev 프로필과 짝).
    # 🚨 기기별 목 계정(사용자 2026-12-12)을 빼면 폰들이 한 계정을 나눠 써서, 한 계정 한 기기 규칙에 서로 튕긴다.
    cmd = [flutter, 'build', 'apk', '--release',
           '--dart-define=USE_MOCK_LOGIN=true', '--dart-define=MOCK_LOGIN_PER_DEVICE=true']
    print('▶', ' '.join(cmd[1:]))
    subprocess.run(cmd, cwd=ROOT, check=True)


def builds_in(folder: Path) -> list[tuple[str, int, Path]]:
    """폴더의 빌드 파일을 오래된 순으로. 이름 규칙에 안 맞는 apk는 건드리지 않는다."""
    out = []
    for p in folder.iterdir():
        m = NAME.match(p.name)
        if p.is_file() and m:
            out.append((m.group(1), int(m.group(2)), p))
    return sorted(out)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument('--no-build', action='store_true')
    ap.add_argument('--dry-run', action='store_true')
    a = ap.parse_args()

    folder = Path(os.environ.get('MOONLIGHT_BUILD_DIR', DEFAULT_DIR))
    if not folder.is_dir():
        sys.exit(f'빌드 폴더가 없다: {folder} (구글 드라이브가 연결돼 있는지 · MOONLIGHT_BUILD_DIR)')

    if not a.no_build and not a.dry_run:
        build()
    if not APK.is_file():
        sys.exit(f'APK가 없다: {APK}')

    existing = builds_in(folder)
    if existing and filecmp.cmp(APK, existing[-1][2], shallow=False):
        print(f'= 바로 앞 빌드 {existing[-1][2].name}와 같다 — 올리지 않음')
        return

    today = dt.datetime.now(KST).strftime('%Y%m%d')
    n = max([k for d, k, _ in existing if d == today], default=0) + 1
    target = folder / f'{today}-{n}.apk'
    size = APK.stat().st_size / 1024 / 1024
    print(f'▲ 올림  {target.name}  ({size:.1f}MB)')
    after = existing + [(today, n, target)]
    remove = after[:-KEEP] if len(after) > KEEP else []
    for _, _, p in remove:
        print(f'✕ 지움  {p.name}  (최대 {KEEP}개)')
    if a.dry_run:
        print('(미리보기 — 아무것도 바꾸지 않음)')
        return

    tmp = target.with_suffix('.apk.part')
    shutil.copyfile(APK, tmp)
    os.replace(tmp, target)
    for _, _, p in remove:
        p.unlink()
    print(f'✅ {folder} — 지금 {len(builds_in(folder))}개')


if __name__ == '__main__':
    main()
