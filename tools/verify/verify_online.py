# -*- coding: utf-8 -*-
"""[ON] 판정은 앱 전체가 하나 — 기획서 261228 (4-1 · 6-1 · 6-2 · 7-1 · 7-2).

**지금 접속 중**이거나 **마지막 활동(`users.last_seen_at`)이 최근 1시간 안**이면 `online`.
같은 사람을 대화 목록 · 받은 대화 신청 · 친구 목록 · 받은 친구 신청 · [포스트 정보]에서 읽어
어디서나 같은지 본다(가든 카드는 `verify_garden_on_new.py`).

실행: python tools/verify/verify_online.py   (다른 포트면 VERIFY_BASE=http://localhost:8081)
"""
import sys

sys.path.insert(0, __file__.rsplit('\\', 1)[0].rsplit('/', 1)[0])

from _common import Checks, call, clear_ties, login, sql  # noqa: E402

check = Checks()
tok, me = login('verify-online-me')
_, friend = login('verify-online-friend')   # 친구 + 대화방
_, asker = login('verify-online-asker')     # 나에게 대화 신청 · 친구 신청
everyone = [me, friend, asker]
ids = ','.join("'%s'" % u for u in everyone)


def clean():
    clear_ties(everyone)
    sql("DELETE FROM chat_rooms WHERE user_a IN (%s) OR user_b IN (%s)" % (ids, ids))


clean()
pair = lambda x, y: '_'.join(sorted([x, y]))  # noqa: E731
sql("INSERT INTO friendships (id, requester_id, addressee_id, status, pair_key, created_at, accepted_at) "
    "VALUES ('von-f','%s','%s','ACCEPTED','%s', NOW(), NOW())" % (friend, me, pair(friend, me)))
sql("INSERT INTO friendships (id, requester_id, addressee_id, status, pair_key, created_at) "
    "VALUES ('von-r','%s','%s','PENDING','%s', NOW())" % (asker, me, pair(asker, me)))
sql("INSERT INTO chat_requests (id, from_user, to_user, message, status, created_at) "
    "VALUES ('von-c','%s','%s','hi','PENDING', NOW())" % (asker, me))
st, room = call('POST', '/chat/rooms:with/%s' % friend, tok)
check('친구와 대화방이 열렸다', st == 200, st)


def rows(body):
    return body if isinstance(body, list) else body.get('items', [])


def one(path, key, uid):
    _, body = call('GET', path, tok)
    hit = [r for r in rows(body) if r.get(key) == uid]
    # 신청·방은 상대의 것이라 이름이 partnerOnline이다.
    return next((hit[0][k] for k in ('online', 'partnerOnline') if k in hit[0]), 'no field') if hit else 'missing'


def everywhere():
    return {
        '대화 목록': one('/chat/rooms', 'partnerId', friend),
        '친구 목록': one('/friends', 'userId', friend),
        '받은 대화 신청': one('/chat/rooms/received', 'fromUserId', asker),
        '받은 친구 신청': one('/friends/requests', 'requesterId', asker),
        '포스트 정보': call('GET', '/users/%s/post-info' % friend, tok)[1].get('online'),
    }


try:
    for label, seen, want in [('50분 전 활동', 'NOW() - INTERVAL 50 MINUTE', True),
                              ('70분 전 활동', 'NOW() - INTERVAL 70 MINUTE', False),
                              ('기록 없음', 'NULL', False)]:
        sql("UPDATE users SET last_seen_at = %s WHERE id IN ('%s','%s')" % (seen, friend, asker))
        for where, got in everywhere().items():
            check('%s → %s online=%s' % (label, where, want), got is want, got)
finally:
    clean()
check.finish()
