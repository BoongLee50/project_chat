# -*- coding: utf-8 -*-
"""가든 카드의 [ON]·[NEW] — 기획서 261207 4-1.

- `online` = **지금 접속 중**이거나 **마지막 활동(`users.last_seen_at`)이 최근 1시간 안**(261228에서 2 → 1)
- `newUser` = 글쓴이가 **가입 7일 이내**(`users.created_at`)

검증 계정 넷의 `last_seen_at`·`created_at`을 직접 정해 두고 피드를 읽는다.
이 서버에는 아무도 소켓으로 붙어 있지 않으므로 `online`은 last_seen_at만으로 갈린다.

실행: python tools/verify/verify_garden_on_new.py   (다른 포트면 VERIFY_BASE=http://localhost:8081)
"""
import sys

sys.path.insert(0, __file__.rsplit('\\', 1)[0].rsplit('/', 1)[0])

from _common import Checks, call, clear_ties, login, publish_post, sql  # noqa: E402

check = Checks()

tv, viewer = login('verify-onnew-viewer')

# (이름, last_seen_at, created_at, 기대 online, 기대 newUser)
CASES = [
    ('recent', 'NOW() - INTERVAL 30 MINUTE', 'NOW() - INTERVAL 30 DAY', True, False),
    ('stale', 'NOW() - INTERVAL 70 MINUTE', 'NOW() - INTERVAL 30 DAY', False, False),
    ('newbie', 'NULL', 'NOW() - INTERVAL 2 DAY', False, True),
    ('week8', 'NOW() - INTERVAL 59 MINUTE', 'NOW() - INTERVAL 8 DAY', True, False),
]

posters = {}
for name, seen, joined, _, _ in CASES:
    _, uid = login('verify-onnew-%s' % name)
    posters[uid] = name
    sql("UPDATE users SET last_seen_at = %s, created_at = %s WHERE id = '%s'" % (seen, joined, uid))
    publish_post(uid, 'von-post-%s' % name)

clear_ties(list(posters) + [viewer])
sql("DELETE FROM feed_exposures WHERE user_id = '%s'" % viewer)
sql("DELETE FROM feed_skips WHERE user_id = '%s'" % viewer)

# 순서가 세션 동안 고정되므로 끝까지 넘기며 넷을 다 찾는다.
seen_items = {}
cursor = None
for _ in range(20):
    st, page = call('GET', '/feed' + ('?cursor=%s' % cursor if cursor else ''), tv)
    if st != 200 or not isinstance(page, dict):
        check('피드를 읽었다', False, (st, page))
        check.finish()
    for item in page['items']:
        if item['userId'] in posters:
            seen_items[posters[item['userId']]] = item
    cursor = page.get('nextCursor')
    if not cursor or len(seen_items) == len(CASES):
        break

for name, _, _, want_on, want_new in CASES:
    item = seen_items.get(name)
    if not check('%s 카드가 피드에 있다' % name, item is not None):
        continue
    check('%s: online=%s' % (name, want_on), item.get('online') is want_on, item.get('online'))
    check('%s: newUser=%s' % (name, want_new), item.get('newUser') is want_new, item.get('newUser'))

# Online Point도 같은 판정 — 1시간 안이면 10점이 붙는다(나머지 점수는 같은 조건이라 차이 = 10).
if 'recent' in seen_items and 'stale' in seen_items:
    diff = seen_items['recent']['score'] - seen_items['stale']['score']
    check('Online Point: 1시간 안 활동은 10점 더', diff == 10, diff)

check.finish()
