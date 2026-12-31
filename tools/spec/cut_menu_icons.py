# -*- coding: utf-8 -*-
"""친구 관리 메뉴 그림에서 아이콘 다섯을 잘라 낸다 → `assets/images/scene_popup/menu/`.

그림(`친구방 화면/친구목록_친구 포스트 정보/frame_firendmanage.png`, 700×954)은 흰 카드 + 아이콘 + 줄이 한 장이다.
메뉴는 화면 아래에서 올라오는 시트(사용자 2026-12-31)라 카드째로는 못 쓰고, 아이콘만 104×104 투명 그림으로 쓴다.

실행: python tools/spec/cut_menu_icons.py [그림.png]
"""
import os
import sys

from PIL import Image

SRC = ('G:/.shortcut-targets-by-id/16J-v7zLfufEWJm6ywqeqlbo6QMvFoEE4/달빛톡/그래픽 소스/'
       '친구방 화면/친구목록_친구 포스트 정보/frame_firendmanage.png')
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))),
                   'assets', 'images', 'scene_popup', 'menu')
NAMES = ['icon_pin', 'icon_profile', 'icon_report', 'icon_block', 'icon_unfriend']  # 위에서부터
SIZE = 104
LEFT = 200  # 아이콘은 이 왼쪽에만 있다(그 오른쪽은 글자 자리)


def main(src):
    im = Image.open(src).convert('RGBA')
    gray = im.convert('L')
    alpha = im.getchannel('A')
    dark = [[gray.getpixel((x, y)) < 170 and alpha.getpixel((x, y)) > 200 for x in range(LEFT)]
            for y in range(im.height)]
    bands, start = [], None
    for y in range(im.height):
        on = any(dark[y])
        if on and start is None:
            start = y
        elif not on and start is not None:
            bands.append((start, y))
            start = None
    # 사람 모양은 머리와 어깨가 떨어져 있다 — 가까운 조각은 한 아이콘이다(줄 간격은 60 이상).
    merged = []
    for top, bottom in bands:
        if merged and top - merged[-1][1] < 15:
            merged[-1] = (merged[-1][0], bottom)
        else:
            merged.append((top, bottom))
    bands = [b for b in merged if b[1] - b[0] > 30]
    assert len(bands) == len(NAMES), bands
    os.makedirs(OUT, exist_ok=True)
    for name, (top, bottom) in zip(NAMES, bands):
        xs = [x for x in range(LEFT) if any(dark[y][x] for y in range(top, bottom))]
        box = (xs[0] - 3, top - 3, xs[-1] + 4, bottom + 3)
        g = gray.crop(box)
        ink = g.getextrema()[0]
        # 흰 바탕을 투명으로 — 어두운 만큼만 남긴다. 구별하기 쉽게 색은 한 가지로.
        a = g.point(lambda v: max(0, min(255, round((250 - v) * 255 / (250 - ink)))))
        icon = Image.new('RGBA', g.size, (0x33, 0x33, 0x36, 0))
        icon.putalpha(a)
        assert icon.width <= SIZE and icon.height <= SIZE, icon.size
        canvas = Image.new('RGBA', (SIZE, SIZE), (0x33, 0x33, 0x36, 0))
        canvas.paste(icon, ((SIZE - icon.width) // 2, (SIZE - icon.height) // 2))
        canvas.save(os.path.join(OUT, name + '.png'))
        print(name, box, icon.size)


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else SRC)
