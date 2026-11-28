"""거주 지역 표(xlsx) → 앱 지역 목록(`lib/features/profile/data/models/region_catalog.dart`).

표는 달빛톡 드라이브 `그래픽 소스/로그인 화면/3. 거주 지역 선택 화면/region_options.xlsx`
(기획 원본을 프로필 세션이 고친 판 — 그 외 세션이 원본 이름으로 덮어썼다. 시트 `수정 내역`, 2026-11-28).
9칸: country_code · 한국어 국가/지역/세부 · 일본어 국가/지역/세부 · region_code · subregion_code.

🚨 **코드는 표에 박혀 있다** — 앱·서버가 저장하는 값이라 표 순서를 바꿔도 흔들리면 안 된다.
새 줄은 그 지역의 다음 번호(`KR02-32` …)를 새로 받고, 지운 줄의 번호는 다시 쓰지 않는다.

사용:
    python tools/spec/gen_region_catalog.py            # 드라이브 기본 경로
    python tools/spec/gen_region_catalog.py <표.xlsx>
"""
import os
import re
import sys
import zipfile
import xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEFAULT = ('G:/.shortcut-targets-by-id/16J-v7zLfufEWJm6ywqeqlbo6QMvFoEE4/달빛톡/그래픽 소스/'
           '로그인 화면/3. 거주 지역 선택 화면/region_options.xlsx')
OUT = os.path.join(ROOT, 'lib', 'features', 'profile', 'data', 'models', 'region_catalog.dart')
NS = {'m': 'http://schemas.openxmlformats.org/spreadsheetml/2006/main'}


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
    header = rows[0]
    want = ['country_code', 'country_name_kr', 'region_name_kr', 'subregion_name_kr',
            'country_name_jp', 'region_name_jp', 'subregion_name_jp', 'region_code', 'subregion_code']
    assert header[:9] == want, header
    areas = {}  # code -> [ko, ja, [(code, ko, ja)]]
    order = {'KR': [], 'JP': []}
    seen = set()
    for r in rows[1:]:
        if len(r) < 9 or r[0] not in order:
            continue
        cc, _, area_ko, place_ko, _, area_ja, place_ja, ac, pc = r[:9]
        assert ac.startswith(cc) and pc.startswith(ac + '-'), r
        assert pc not in seen, ('코드 중복', pc)
        seen.add(pc)
        if ac not in areas:
            areas[ac] = [area_ko, area_ja, []]
            order[cc].append(ac)
        assert areas[ac][0] == area_ko, ('같은 지역 코드에 다른 이름', ac)
        areas[ac][2].append((pc, place_ko, place_ja))

    out = ['// 🤖 생성 파일 — 손으로 고치지 말 것. `python tools/spec/gen_region_catalog.py`로 다시 만든다.',
           '// 출처: 달빛톡 드라이브 `로그인 화면/3. 거주 지역 선택 화면/region_options.xlsx`.',
           '// ignore_for_file: lines_longer_than_80_chars',
           '',
           "part of 'profile_catalog.dart';",
           '',
           'const _regionAreas = <String, List<RegionArea>>{']
    for cc in ('KR', 'JP'):
        out.append(f"  '{cc}': [")
        for ac in order[cc]:
            ko, ja, places = areas[ac]
            out.append(f'    RegionArea({dart_str(ac)}, {dart_str(ko)}, {dart_str(ja)}, [')
            for pc, pko, pja in places:
                out.append(f'      RegionPlace({dart_str(pc)}, {dart_str(pko)}, {dart_str(pja)}),')
            out.append('    ]),')
        out.append('  ],')
    out.append('};')
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        f.write('\n'.join(out) + '\n')
    for cc in ('KR', 'JP'):
        print(f'{cc}: 지역 {len(order[cc])} · 세부 지역 {sum(len(areas[a][2]) for a in order[cc])}')
    print('→', os.path.relpath(OUT, ROOT))


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else DEFAULT)
