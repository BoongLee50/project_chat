# -*- coding: utf-8 -*-
"""친구 두 목록 검증 (기획서 261228 §7-1·7-2, V27 · V40).

확인하는 것:
  1. [친구 목록] 순서 = 상단 고정 > N > 온라인 > 최근 접속. 고정끼리는 늦게 고정한 것이 위.
     접속 기록이 없는 친구는 맨 끝이다.
  2. N = 새 친구 + **오늘 포스트가 바뀐** 친구 중 안 본 것. `:seen`을 부르면 꺼지고, 다시 바뀌면 또 켜진다.
     공개 안 한 포스트 · 지난 포스트 · 사진 없는 포스트는 소식이 아니다.
  3. 고정도 "봤다"도 **보는 사람마다 따로**다. 고정한 친구에게 N이 켜져도 자리는 그대로다.
  4. `:pin` / `:unpin` — 붙으면 맨 위, 풀면 제자리. 남의 관계·대기 중인 신청은 고정할 수 없다.
  5. 친구를 끊었다가 다시 친구가 되면 옛 고정·"봤다"가 되살아나지 않는다(행 삭제로 함께 사라진다).
  6. 받은 친구 신청의 미확인(`N`) — 받는 사람이 [포스트 정보]를 열면 viewed=true.
     🚨 보낸 사람이 열어서는 안 켜진다. 순서는 N > 온라인 > 최근 접속.
  7. 20개씩 끊어 준다 — `offset`을 주면 {items, total, newIds}, 안 주면 예전처럼 전체 목록.
  8. 상대가 100명이면 신청도 수락도 `FRIEND_TARGET_LIMIT_EXCEEDED`(내가 100명이면 `FRIEND_LIMIT_EXCEEDED`).

실행: python tools/verify/verify_friend.py   (local 프로필 서버 + MariaDB)
"""
import sys

sys.path.insert(0, __file__.rsplit('\\', 1)[0].rsplit('/', 1)[0])

from _common import Checks, call, clear_ties, login, session_date, sql  # noqa: E402

check = Checks()

print('== 계정 준비 ==')
ta, a = login('verify-friend-a')
others = {}
for tag in 'bcdefgh':
    others[tag] = login('verify-friend-' + tag)
ids = {k: v[1] for k, v in others.items()}
tok = {k: v[0] for k, v in others.items()}
clear_ties([a] + list(ids.values()))
print('  A=%s' % a)


def befriend(fid, frm, to, accepted_days_ago, requester_pin=None, addressee_pin=None,
             seen=60):
    """수락된 친구 관계 한 행. 핀·seen 값은 'N분 전' 정수(None이면 고정 안 함 / 한 번도 안 봄)."""
    def at(minutes):
        return 'NULL' if minutes is None else 'NOW() - INTERVAL %d MINUTE' % minutes
    sql("INSERT INTO friendships (id, requester_id, addressee_id, status, pair_key, created_at, "
        "accepted_at, requester_pinned_at, addressee_pinned_at, requester_seen_at, addressee_seen_at) VALUES "
        "('%s','%s','%s','ACCEPTED', CONCAT(LEAST('%s','%s'),'_',GREATEST('%s','%s')), "
        "NOW() - INTERVAL %d DAY, NOW() - INTERVAL %d DAY, %s, %s, %s, %s)"
        % (fid, frm, to, frm, to, frm, to, accepted_days_ago + 1, accepted_days_ago,
           at(requester_pin), at(addressee_pin), at(seen), at(seen)))


def seen(uid, hours):
    sql("UPDATE users SET last_seen_at = %s WHERE id = '%s'"
        % ('NULL' if hours is None else 'NOW() - INTERVAL %d HOUR' % hours, uid))


# b·c: 고정(c가 더 늦게 고정 → c가 위). b는 A가 신청한 쪽, c는 A가 받은 쪽 — 칼럼이 다르다.
befriend('vf-b', a, ids['b'], 30, requester_pin=60)
befriend('vf-c', ids['c'], a, 30, addressee_pin=5)
# d·e: N — d는 새 친구(한 번도 안 봄), e는 본 뒤에 포스트가 바뀐 친구. 둘끼리는 최근 접속 순.
befriend('vf-d', ids['d'], a, 1, seen=None)
befriend('vf-e', a, ids['e'], 30)
# f·g·h: 볼 소식이 없음. f는 온라인, g(5시간) > h(기록 없음)
befriend('vf-f', ids['f'], a, 8)
befriend('vf-g', a, ids['g'], 20)
befriend('vf-h', ids['h'], a, 40)
for k, h in {'b': 50, 'c': 50, 'd': 40, 'e': 50, 'f': 0, 'g': 5, 'h': None}.items():
    seen(ids[k], h)


def post(uid, pid, updated_minutes_ago, day=None, published=True, photo=True):
    """그 사람의 포스트 한 장. day를 안 주면 오늘."""
    sql("DELETE FROM posts WHERE user_id = '%s'" % uid)
    sql("INSERT INTO posts (id, user_id, session_date, published_at, content_updated_at) VALUES "
        "('%s','%s','%s', %s, NOW() - INTERVAL %d MINUTE)"
        % (pid, uid, day or session_date(), 'NOW()' if published else 'NULL', updated_minutes_ago))
    if photo:
        sql("INSERT INTO post_photos (id, post_id, user_id, storage_key, order_idx) VALUES "
            "('%s-p','%s','%s','posts/%s/%s.jpg',0)" % (pid, pid, uid, uid, pid))


for u in [a] + list(ids.values()):
    sql("DELETE FROM posts WHERE user_id = '%s'" % u)
post(ids['e'], 'vf-post-e', 10)


def friends(token):
    st, lst = call('GET', '/friends', token)
    if st != 200:
        raise RuntimeError('GET /friends %s %s' % (st, lst))
    return lst


def order(token):
    name = {v: k for k, v in ids.items()}
    return [name.get(f['userId'], '?') for f in friends(token)]


def row(token, uid):
    return next((f for f in friends(token) if f['userId'] == uid), None)


# ──────────────────────────────────────────────────────────────
print('\n== 1. 순서: 고정 > N > 온라인 > 최근 접속 ==')
got = order(ta)
check('A의 목록 순서가 c b d e f g h', got == list('cbdefgh'), ''.join(got))
check('f는 온라인이다(1시간 안 활동)', row(ta, ids['f'])['online'] is True)

# ──────────────────────────────────────────────────────────────
print('\n== 2. N = 새 친구 + 오늘 포스트가 바뀐 친구, 안 본 것만 ==')


def unseen(token, uid):
    return row(token, uid)['unseen']


check('새 친구(d)는 N', unseen(ta, ids['d']) is True)
check('본 뒤에 포스트가 바뀐 친구(e)는 N', unseen(ta, ids['e']) is True)
check('소식이 없는 친구(f)는 N 아님', unseen(ta, ids['f']) is False)
post(ids['g'], 'vf-post-g', 90)
check('마지막으로 보기 전에 바뀐 포스트는 N 아님', unseen(ta, ids['g']) is False)
post(ids['g'], 'vf-post-g', 10, published=False)
check('공개 안 한 포스트는 N 아님', unseen(ta, ids['g']) is False)
post(ids['g'], 'vf-post-g', 10, photo=False)
check('사진 없는 포스트는 N 아님', unseen(ta, ids['g']) is False)
post(ids['g'], 'vf-post-g', 10, day='2020-01-01')
check('지난 포스트는 N 아님', unseen(ta, ids['g']) is False)
sql("DELETE FROM posts WHERE user_id = '%s'" % ids['g'])

st, _ = call('POST', '/friends/vf-e:seen', ta)
check('A가 e의 [친구 포스트 정보]를 연다', st in (200, 204), st)
check('  e의 N이 꺼진다', unseen(ta, ids['e']) is False)
check('  e는 온라인(f)·최근 접속(g) 아래로 내려간다', order(ta) == list('cbdfgeh'), ''.join(order(ta)))
sql("UPDATE posts SET content_updated_at = NOW() + INTERVAL 2 SECOND WHERE id = 'vf-post-e'")
check('  포스트가 또 바뀌면 다시 N', unseen(ta, ids['e']) is True)

call('POST', '/friends/vf-d:seen', tok['d'])
check('d가 A를 봐도 A 목록의 d는 그대로 N', unseen(ta, ids['d']) is True)
check('  d 목록에서 A는 N 아님', unseen(tok['d'], a) is False)
st, _ = call('POST', '/friends/vf-d:seen', tok['e'])
check('남의 관계는 "봤다"를 못 찍는다', st in (403, 404), st)

post(ids['b'], 'vf-post-b', 5)
r = row(ta, ids['b'])
check('고정한 친구(b)에게도 N이 켜진다(핀은 그대로)', r['unseen'] is True and r['pinned'] is True)
check('  자리는 고정 무리 그대로', order(ta)[:2] == ['c', 'b'], ''.join(order(ta)))
sql("DELETE FROM posts WHERE user_id = '%s'" % ids['b'])

# ──────────────────────────────────────────────────────────────
print('\n== 3. 고정은 보는 사람마다 따로 ==')
check('A 목록에서 b는 고정', row(ta, ids['b'])['pinned'] is True)
check('  b 목록에서 A는 고정 아님', row(tok['b'], a)['pinned'] is False)
check('A 목록에서 c는 고정(A가 받은 쪽 칼럼)', row(ta, ids['c'])['pinned'] is True)
check('  c 목록에서 A는 고정 아님', row(tok['c'], a)['pinned'] is False)

# ──────────────────────────────────────────────────────────────
print('\n== 4. :pin / :unpin ==')
st, _ = call('POST', '/friends/vf-h:pin', ta)
check('A가 h를 고정한다', st in (200, 204), st)
check('  h가 맨 위로(방금 고정 = 가장 늦은 고정)', order(ta)[0] == 'h', ''.join(order(ta)))
st, _ = call('POST', '/friends/vf-h:unpin', ta)
check('고정을 푼다', st in (200, 204), st)
check('  h가 맨 끝으로 돌아간다', order(ta) == list('cbdefgh'), ''.join(order(ta)))

st, _ = call('POST', '/friends/vf-d:pin', tok['e'])  # e는 d-A 관계의 당사자가 아니다
check('남의 관계는 고정 못 한다', st in (403, 404), st)

sql("INSERT INTO friendships (id, requester_id, addressee_id, status, pair_key, message) VALUES "
    "('vf-p', '%s', '%s', 'PENDING', CONCAT(LEAST('%s','%s'),'_',GREATEST('%s','%s')), '친구해요')"
    % (ids['b'], ids['c'], ids['b'], ids['c'], ids['b'], ids['c']))
st, _ = call('POST', '/friends/vf-p:pin', tok['c'])
check('대기 중인 신청은 고정 못 한다', st >= 400, st)
sql("DELETE FROM friendships WHERE id = 'vf-p'")

# ──────────────────────────────────────────────────────────────
print('\n== 5. 끊었다 다시 친구 → 옛 고정은 없다 ==')
st, _ = call('DELETE', '/friends/vf-b', ta)
check('A가 b와 친구를 끊는다', st in (200, 204), st)
st, req = call('POST', '/friends/requests', tok['b'], {'targetUserId': a, 'message': '다시 친구해요'})
check('b가 다시 신청한다', st in (200, 201), (st, req))
rid = req.get('friendshipId') if isinstance(req, dict) else None
st, _ = call('POST', '/friends/requests/%s:accept' % rid, ta)
check('A가 수락한다', st in (200, 204), st)
r = row(ta, ids['b'])
check('  b는 고정이 아니다', r and r['pinned'] is False, r and r['pinned'])
check('  새 친구라 N', r and r['unseen'] is True, r and r['unseen'])
check('  고정(c) 다음은 N들(b d e)', set(order(ta)[1:4]) == set('bde'), ''.join(order(ta)))

# ──────────────────────────────────────────────────────────────
print('\n== 6. 받은 친구 신청 미확인(N) ==')
sql("DELETE FROM friendships WHERE id = 'vf-g'")
st, req = call('POST', '/friends/requests', tok['g'], {'targetUserId': a, 'message': 'また友達に'})
check('g가 A에게 신청한다', st in (200, 201), (st, req))


def received(token, frm):
    st, lst = call('GET', '/friends/requests', token)
    return next((x for x in (lst or []) if x.get('requesterId') == frm), None)


r = received(ta, ids['g'])
check('열기 전에는 viewed=false', r and r['viewed'] is False, r and r['viewed'])
call('GET', '/users/%s/post-info' % a, tok['g'])  # 🚨 보낸 사람이 받는 사람을 연다
r = received(ta, ids['g'])
check('보낸 사람이 열어도 그대로 false', r and r['viewed'] is False, r and r['viewed'])
st, _ = call('GET', '/users/%s/post-info' % ids['g'], ta)
check('A가 g의 [포스트 정보](= 친구 요청 상세)를 연다', st == 200, st)
r = received(ta, ids['g'])
check('  그 뒤에는 viewed=true', r and r['viewed'] is True, r and r['viewed'])

for k in 'bcdefh':  # 신청 여섯을 더 — 친구였던 사이를 풀고 신청으로 바꾼다
    sql("DELETE FROM friendships WHERE pair_key = CONCAT(LEAST('%s','%s'),'_',GREATEST('%s','%s'))"
        % (ids[k], a, ids[k], a))
    sql("INSERT INTO friendships (id, requester_id, addressee_id, status, pair_key, viewed_at) VALUES "
        "('vf-r%s','%s','%s','PENDING', CONCAT(LEAST('%s','%s'),'_',GREATEST('%s','%s')), %s)"
        % (k, ids[k], a, ids[k], a, ids[k], a, 'NULL' if k in 'bdh' else 'NOW()'))
for k, h in {'b': 9, 'c': 3, 'd': 0, 'e': 2, 'f': 0, 'g': 8, 'h': None}.items():
    seen(ids[k], h)
_, lst = call('GET', '/friends/requests', ta)
name = {v: k for k, v in ids.items()}
got = ''.join(name[x['requesterId']] for x in lst)
check('신청 순서 = N(온라인 d · b · 기록 없음 h) > 온라인 f > 최근 접속 e c g', got == 'dbhfecg', got)

# ──────────────────────────────────────────────────────────────
print('\n== 7. 20개씩 ==')
st, p = call('GET', '/friends/requests?offset=0&limit=3', ta)
check('신청 앞 3개 · 전체 7 · N은 뒤에 있어도 다 센다',
      st == 200 and len(p['items']) == 3 and p['total'] == 7 and sorted(p['newIds']) == ['vf-rb', 'vf-rd', 'vf-rh'],
      (st, p and p.get('total'), p and p.get('newIds')))
st, p = call('GET', '/friends/requests?offset=6&limit=3', ta)
check('마지막 토막은 1개', st == 200 and [name[x['requesterId']] for x in p['items']] == ['g'], st)

sql("DELETE FROM friendships WHERE requester_id = '%s' OR addressee_id = '%s'" % (a, a))
crowd = ['vfcrowd-%03d' % i for i in range(100)]


def fill(uid, count):
    """uid를 친구 count명으로 채운다."""
    sql("INSERT IGNORE INTO users (id, provider, provider_uid) VALUES "
        + ','.join("('%s','GOOGLE','%s')" % (c, c) for c in crowd))
    sql("INSERT INTO friendships (id, requester_id, addressee_id, status, pair_key, accepted_at) VALUES "
        + ','.join("('vfc-%s','%s','%s','ACCEPTED',CONCAT(LEAST('%s','%s'),'_',GREATEST('%s','%s')),NOW())"
                   % (c[-3:], c, uid, c, uid, c, uid) for c in crowd[:count]))


try:
    fill(a, 45)
    got, sizes = [], []
    while True:
        st, p = call('GET', '/friends?offset=%d' % len(got), ta)
        if st != 200 or not p['items']:
            break
        sizes.append(len(p['items']))
        got += [f['friendshipId'] for f in p['items']]
    check('친구 45명은 20 · 20 · 5', sizes == [20, 20, 5], sizes)
    check('  겹치거나 빠진 사람이 없다', len(set(got)) == 45, len(set(got)))
    st, p = call('GET', '/friends?offset=0', ta)
    check('  첫 토막만 받아도 N 45를 안다', len(p['newIds']) == 45 and p['total'] == 45, len(p['newIds']))
    check('offset 없이 부르면 예전처럼 전체 목록', len(friends(ta)) == 45)

    # ──────────────────────────────────────────────────────────
    print('\n== 8. 100명 ==')

    def code(body):
        return body.get('code') if isinstance(body, dict) else body

    sql("DELETE FROM friendships WHERE addressee_id = '%s'" % a)
    st, req = call('POST', '/friends/requests', ta, {'targetUserId': ids['b']})
    fill(a, 100)
    st, body = call('POST', '/friends/requests', tok['c'], {'targetUserId': a})
    check('가득 찬 A에게 신청 → 상대가 가득 찼다', code(body) == 'FRIEND_TARGET_LIMIT_EXCEEDED', (st, body))
    st, body = call('POST', '/friends/requests', ta, {'targetUserId': ids['c']})
    check('가득 찬 A가 신청 → 내가 가득 찼다', code(body) == 'FRIEND_LIMIT_EXCEEDED', (st, body))
    st, body = call('POST', '/friends/requests/%s:accept' % req['friendshipId'], tok['b'])
    check('그 사이 가득 찬 A의 신청을 b가 수락 → 상대가 가득 찼다', code(body) == 'FRIEND_TARGET_LIMIT_EXCEEDED', (st, body))
finally:
    sql("DELETE FROM users WHERE id LIKE 'vfcrowd-%'")
    for u in [a] + list(ids.values()):
        sql("DELETE FROM posts WHERE user_id = '%s'" % u)

# 정리 — 이 스크립트가 만든 것을 남기지 않는다(함정 #81).
clear_ties([a] + list(ids.values()))
check.finish()
