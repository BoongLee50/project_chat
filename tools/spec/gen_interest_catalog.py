"""관심사 표(xlsx) → 앱 관심사 목록(`lib/features/profile/data/models/interest_catalog.dart`).

표는 달빛톡 드라이브 `그래픽 소스/로그인 화면/4. 관심사 등록 화면/interest_category_options.xlsx`
(기획서 261128 2-2 STEP4 "관심사 목록은 첨부 문건 interest_category_options을 참고").
6칸: interest_code · category_level1_kr · category_level1_jp · category_level1_image · category_level2_kr · category_level2_jp.

🚨 **코드(`INT001`~)는 저장값이다** — 표 순서를 바꾸거나 다시 매기면 안 된다. 새 관심사는 다음 번호를 받는다.
묶음 코드는 아이콘 파일 이름에서 뽑는다(`icon_interest_trip` → `TRIP`).

사용:
    python tools/spec/gen_interest_catalog.py            # 드라이브 기본 경로
    python tools/spec/gen_interest_catalog.py <표.xlsx>
"""
import os
import re
import sys
import zipfile
import xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEFAULT = ('G:/.shortcut-targets-by-id/16J-v7zLfufEWJm6ywqeqlbo6QMvFoEE4/달빛톡/그래픽 소스/'
           '로그인 화면/4. 관심사 등록 화면/interest_category_options.xlsx')
OUT = os.path.join(ROOT, 'lib', 'features', 'profile', 'data', 'models', 'interest_catalog.dart')
NS = {'m': 'http://schemas.openxmlformats.org/spreadsheetml/2006/main'}

# 그림을 못 쓰는 자리(옛 프로필 시트)의 자리 표시 아이콘 — 묶음 아이콘 파일 이름 기준.
PLACEHOLDER_ICON = {
    'trip': 'Icons.flight_takeoff',
    'art': 'Icons.palette_outlined',
    'reading': 'Icons.menu_book_outlined',
    'music': 'Icons.headphones_outlined',
    'creation': 'Icons.photo_camera_outlined',
    'health': 'Icons.fitness_center',
    'food': 'Icons.restaurant_outlined',
    'hobby': 'Icons.sports_esports_outlined',
}


def read_rows(path):
    z = zipfile.ZipFile(path)
    ss = []
    if 'xl/sharedStrings.xml' in z.namelist():
        ss = [''.join(t.text or '' for t in si.iter('{%s}t' % NS['m']))
              for si in ET.fromstring(z.read('xl/sharedStrings.xml')).findall('m:si', NS)]

    def col(ref):
        n = 0
        for ch in re.match(r'[A-Z]+', ref).group():
            n = n * 26 + ord(ch) - 64
        return n - 1

    rows = []
    for row in ET.fromstring(z.read('xl/worksheets/sheet1.xml')).iter('{%s}row' % NS['m']):
        cells = {}
        for c in row.findall('m:c', NS):
            t = c.get('t')
            if t == 'inlineStr':
                val = ''.join(x.text or '' for x in c.iter('{%s}t' % NS['m']))
            else:
                v = c.find('m:v', NS)
                if v is None:
                    continue
                val = ss[int(v.text)] if t == 's' else v.text
            cells[col(c.get('r'))] = val
        if cells:
            rows.append([cells.get(i, '') for i in range(max(cells) + 1)])
    return rows


def dart_str(s):
    return "'" + s.replace('\\', '\\\\').replace("'", "\\'") + "'"


def main(path):
    rows = read_rows(path)
    want = ['interest_code', 'category_level1_kr', 'category_level1_jp', 'category_level1_image',
            'category_level2_kr', 'category_level2_jp']
    assert rows[0][:6] == want, rows[0]
    groups = {}
    order = []
    seen = set()
    for r in rows[1:]:
        if len(r) < 6 or not r[0].startswith('INT'):
            continue
        code, g_ko, g_ja, image, ko, ja = (c.strip() for c in r[:6])
        assert code not in seen, ('코드 중복', code)
        assert all((g_ko, g_ja, image, ko, ja)), ('빈 칸', r)
        seen.add(code)
        key = image.replace('icon_interest_', '')
        assert key in PLACEHOLDER_ICON, ('모르는 아이콘', image)
        if key not in groups:
            groups[key] = [g_ko, g_ja, image, []]
            order.append(key)
        assert groups[key][0] == g_ko, ('같은 아이콘에 다른 묶음 이름', image)
        groups[key][3].append((code, ko, ja))

    out = ['// 🤖 생성 파일 — 손으로 고치지 말 것. `python tools/spec/gen_interest_catalog.py`로 다시 만든다.',
           '// 출처: 달빛톡 드라이브 `로그인 화면/4. 관심사 등록 화면/interest_category_options.xlsx`.',
           '// ignore_for_file: lines_longer_than_80_chars',
           '',
           "part of 'profile_catalog.dart';",
           '',
           'const _interestGroups = <InterestGroup>[']
    for key in order:
        g_ko, g_ja, image, items = groups[key]
        out.append(f"  InterestGroup({dart_str(key.upper())}, {dart_str(g_ko)}, {dart_str(g_ja)}, "
                   f"'assets/images/scene_login/step4/{image}.png', {PLACEHOLDER_ICON[key]}, [")
        for code, ko, ja in items:
            out.append(f'    InterestItem({dart_str(code)}, {dart_str(ko)}, {dart_str(ja)}),')
        out.append('  ]),')
    out.append('];')
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        f.write('\n'.join(out) + '\n')
    print(f'묶음 {len(order)} · 관심사 {sum(len(groups[k][3]) for k in order)}')
    print('→', os.path.relpath(OUT, ROOT))


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else DEFAULT)
