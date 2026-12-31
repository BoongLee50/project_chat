# -*- coding: utf-8 -*-
"""차단·신고한 사람의 댓글 숨기기 — 사용자 결정 2026-12-31 "숨겨줘". 포스트와 한마디가 같은 서버 코드를 쓴다.

규칙
  1. 나와 차단·신고로 끊긴 사람의 댓글은 나에게 안 보인다 — **양쪽 방향**(차단당한 쪽도), 포스트와 같은 조건
  2. 그 댓글에 달린 답글(게시자 것이라도)도 함께 안 보인다
  3. 개수도 보이는 것만 — 가든 카드 · 내 포스트 · 친구 포스트 · 한마디 목록/상세
  4. 지우는 것이 아니다 — 다른 사람에게는 그대로, 끊긴 관계가 풀리면 다시 보인다
  5. 숨겨진 댓글에는 답글을 못 단다(404 `COMMENT_PARENT_NOT_FOUND`)

실행: python tools/verify/verify_comment_hidden.py   (local 프로필 서버 + MariaDB)
"""
import atexit
import sys

sys.path.insert(0, __file__.rsplit('\\', 1)[0].rsplit('/', 1)[0])
from _common import Checks, call, clear_ties, login, publish_post, sql  # noqa: E402

check = Checks()

to, owner = login('verify-hide-owner')  # 글쓴이
tb, b = login('verify-hide-b')          # 댓글 단 사람 — 끊기는 쪽
tv, v = login('verify-hide-v')          # 보는 사람
tc, c = login('verify-hide-c')          # 상관없는 사람
everyone = [owner, b, v, c]
clear_ties(everyone)
for tok, nick in ((to, 'vhidO'), (tb, 'vhidB'), (tv, 'vhidV'), (tc, 'vhidC')):
    call('POST', '/profile', tok, {'nickname': nick, 'birthYear': 2000, 'gender': 'FEMALE', 'country': 'KR'})

post_id = 'vhid-' + owner[:8]
publish_post(owner, post_id)
ids = ','.join("'%s'" % u for u in everyone)
sql("DELETE FROM daily_answers WHERE user_id IN (%s)" % ids)
for tok in (to, tv, tc):  # 한마디 목록은 내 답을 쓴 뒤에 열린다
    assert call('POST', '/daily-question/answers', tok, {'body': '검증'})[0] == 200
answer_id = sql("SELECT id FROM daily_answers WHERE user_id = '%s'" % owner)[0][0]
fid = 'vhid-f-' + owner[:8]


@atexit.register
def _cleanup():
    # 댓글은 대상에 FK가 없어(V14) 따로 지운다. 포스트는 _common이 지운다.
    sql("DELETE FROM comments WHERE target_id IN ('%s','%s')" % (post_id, answer_id))
    sql("DELETE FROM daily_answers WHERE user_id IN (%s)" % ids)
    clear_ties(everyone)


PLACES = {'포스트': '/posts/%s/comments' % owner, '한마디': '/daily-question/answers/%s/comments' % answer_id}


def bodies(place, tok):
    st, rows = call('GET', PLACES[place], tok)
    assert st == 200, (st, rows)
    return [r['body'] for r in rows]


def add(place, tok, body, parent=None):
    st, res = call('POST', PLACES[place], tok, {'body': body, 'parentId': parent})
    return st, res.get('code') if isinstance(res, dict) else None


def id_of(place, body):
    target = post_id if place == '포스트' else answer_id
    return sql("SELECT id FROM comments WHERE target_id = '%s' AND body = '%s'" % (target, body))[0][0]


def card_count(tok, viewer):
    cursor = None
    for _ in range(40):
        sql("DELETE FROM feed_exposures WHERE user_id = '%s'" % viewer)
        st, page = call('GET', '/feed?gender=FEMALE&country=KR' + ('&cursor=' + cursor if cursor else ''), tok)
        assert st == 200, (st, page)
        for i in page['items']:
            if i['userId'] == owner:
                return i['comments']
        cursor = page.get('nextCursor')
        if not cursor:
            return None


def daily_counts(tok):
    st, one = call('GET', '/daily-question/answers/' + answer_id, tok)
    st2, rows = call('GET', '/daily-question/answers?limit=100', tok)
    assert st == st2 == 200, (one, rows)
    return one['comments'], next((r['comments'] for r in rows if r['id'] == answer_id), None)


def tie(kind, a, z):
    if kind == 'block':
        sql("INSERT INTO blocks (id, blocker_id, blocked_id, created_at) VALUES (UUID(),'%s','%s',NOW())" % (a, z))
    else:
        sql("INSERT INTO reports (id, reporter_id, target_id, reason, created_at) "
            "VALUES (UUID(),'%s','%s','ETC',NOW())" % (a, z))


ALL = ['B1', 'O2', 'B3', 'C1', 'O2c']
LEFT = ['C1', 'O2c']
for place in PLACES:
    assert add(place, tb, 'B1')[0] == 200
    assert add(place, to, 'O2', id_of(place, 'B1'))[0] == 200
    assert add(place, tb, 'B3', id_of(place, 'O2'))[0] == 200
    assert add(place, tc, 'C1')[0] == 200
    assert add(place, to, 'O2c', id_of(place, 'C1'))[0] == 200

print('\n[끊기기 전] 모두에게 다섯')
for place in PLACES:
    check('%s 목록' % place, bodies(place, tv) == ALL, bodies(place, tv))
check('가든 카드 5', card_count(tv, v) == 5)
check('한마디 상세·목록 5', daily_counts(tv) == (5, 5), daily_counts(tv))

for kind, a, z, name in (('block', v, b, '내가 차단'), ('block', b, v, '나를 차단'),
                         ('report', v, b, '내가 신고'), ('report', b, v, '나를 신고')):
    print('\n[%s] B의 댓글과 그 아래 게시자 답글까지 안 보인다' % name)
    tie(kind, a, z)
    for place in PLACES:
        check('%s 목록' % place, bodies(place, tv) == LEFT, bodies(place, tv))
    check('가든 카드 2', card_count(tv, v) == 2)
    check('한마디 상세·목록 2', daily_counts(tv) == (2, 2), daily_counts(tv))
    check('다른 사람에게는 그대로 5', bodies('포스트', tc) == ALL and daily_counts(tc) == (5, 5))
    clear_ties([v, b])
check('풀리면 다시 보인다', bodies('포스트', tv) == ALL and bodies('한마디', tv) == ALL)

print('\n[글쓴이가 차단] 내 글에 달린 그 사람 댓글과 내 답글도 — 개수도')
sql("INSERT INTO friendships (id, requester_id, addressee_id, status, pair_key, accepted_at) "
    "VALUES ('%s','%s','%s','ACCEPTED', CONCAT(LEAST('%s','%s'),'_',GREATEST('%s','%s')), NOW())"
    % (fid, owner, v, owner, v, owner, v))
tie('block', owner, b)
for place in PLACES:
    check('%s 목록' % place, bodies(place, to) == LEFT, bodies(place, to))
st, me = call('GET', '/posts/me', to)
check('내 포스트 개수 2', me['comments'] == 2, me['comments'])
st, fp = call('GET', '/friends/%s/today-post' % fid, tv)
check('친구가 보는 개수는 5(친구는 차단하지 않았다)', st == 200 and fp['comments'] == 5, (st, fp))
tie('block', v, b)
st, fp = call('GET', '/friends/%s/today-post' % fid, tv)
check('친구도 차단하면 2', st == 200 and fp['comments'] == 2, (st, fp))

print('\n[답글] 창을 연 뒤에 끊겼어도 숨겨진 댓글에는 못 단다')
for place in PLACES:
    sql("DELETE FROM comments WHERE id = '%s'" % id_of(place, 'B3'))
    sql("DELETE FROM comments WHERE id = '%s'" % id_of(place, 'O2'))
    check('%s → 404 COMMENT_PARENT_NOT_FOUND' % place,
          add(place, to, '늦은 답글', id_of(place, 'B1')) == (404, 'COMMENT_PARENT_NOT_FOUND'))
    check('%s 보이는 1차에는 그대로(이미 답글 → 409)' % place,
          add(place, to, '또', id_of(place, 'C1')) == (409, 'COMMENT_ALREADY_REPLIED'))

check.finish()
