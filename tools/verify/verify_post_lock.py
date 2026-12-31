# -*- coding: utf-8 -*-
"""포스트 사진 잠금 검증 — 기획서 261011 3-1 (유료 → 무료 전환) · 슬롯 순서는 261207 3-1.

규칙
  1. 유료(앨범패스)로 9장 올렸다가 무료가 되면 **사진은 지우지 않는다**
  2. 남에게는 **앞 두 칸**(1번 칸 = 메인(TOP) + 2번 칸)만 보인다 — 가든·[포스트 정보]·친구 포스트 전부.
     슬롯 = 메인이 맨 앞, 나머지는 order_idx 오름차순(기획서 261207 3-1 · 사용자 2026-12-07)
  3. 내 화면에는 9장이 다 오고, 나머지 7장은 `locked: true`
  4. 잠긴 사진은 TOP으로 세울 수 없다(`POST_PHOTO_LOCKED`) — 세우면 공개 범위가 옮겨 가 잠금이 풀린다
  5. **보는 사람**이 무료이고 오늘 내 사진이 없으면 남의 공개 사진 중 **앞 2장**만 온다(기획서 261228 4-1, 그전엔 1장)
     — 공개분이 2장뿐인 무료 회원의 포스트는 잠긴 사진이 없다(의도한 것, 기획 답 12-31)
  6. 유료를 다시 쓰면 잠금이 전부 풀린다(저장하지 않고 매번 계산하므로 따로 할 일이 없다)

사진은 DB에 직접 넣는다(파일 없음). 다운로드 URL에 storage key가 실리므로 **어느 사진이 나갔는지**를
key로 가려낸다. 끝나면 이 계정의 포스트·친구 관계·패스를 지운다(가든에 빈 사진 카드가 남지 않게).

실행: python tools/verify/verify_post_lock.py   (local 프로필 서버 + MariaDB)
"""
import sys
import urllib.parse

sys.path.insert(0, __file__.rsplit('\\', 1)[0].rsplit('/', 1)[0])
from _common import Checks, call, clear_ties, login, session_date, sql  # noqa: E402

check = Checks()

to, owner = login('verify-lock-owner')
tv, viewer = login('verify-lock-viewer')
clear_ties([owner, viewer])
for tok, nick in ((to, 'vlockO'), (tv, 'vlockV')):
    call('POST', '/profile', tok,
         {'nickname': nick, 'birthYear': 2000, 'gender': 'FEMALE', 'country': 'KR'})
print('  owner=%s  viewer=%s' % (owner, viewer))

day = session_date()
post_id = 'vlock-' + owner[:8]


def reset():
    sql("DELETE FROM post_photos WHERE user_id = '%s'" % owner)
    sql("DELETE FROM posts WHERE user_id = '%s' AND session_date = '%s'" % (owner, day))


def album_pass(user_id, on):
    sql("DELETE FROM user_entitlements WHERE user_id = '%s' AND kind = 'ALBUM_PASS'" % user_id)
    if on:
        sql("INSERT INTO user_entitlements (user_id, kind, source, started_at, expires_at) "
            "VALUES ('%s','ALBUM_PASS','STORE', NOW() - INTERVAL 1 DAY, NOW() + INTERVAL 1 DAY)"
            % user_id)
    else:
        # 만료 = 기간이 지난 행(구매 이력은 남는 실제 상황과 같게)
        sql("INSERT INTO user_entitlements (user_id, kind, source, started_at, expires_at) "
            "VALUES ('%s','ALBUM_PASS','STORE', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 1 MINUTE)"
            % user_id)


def pid(n):
    return '%s-p%d' % (post_id, n)


def set_main(n):
    sql("UPDATE posts SET main_photo_id = '%s' WHERE id = '%s'" % (pid(n), post_id))


def slots(urls):
    """다운로드 URL → 사진 번호(order_idx). key가 `verify/vlock-…-pN.jpg`다."""
    out = []
    for u in urls:
        key = urllib.parse.unquote(u.split('key=')[-1])
        out.append(int(key.rsplit('-p', 1)[1].split('.')[0]))
    return out


def my_post():
    st, body = call('GET', '/posts/me', to)
    assert st == 200, (st, body)
    return body


def post_info_slots():
    st, body = call('GET', '/users/%s/post-info' % owner, tv)
    assert st == 200, (st, body)
    return slots(body['photoUrls']), body['totalPhotos']


def free_view():
    """무료이고 오늘 내 사진이 없는 사람이 볼 때 — ([포스트 정보], 가든 카드) 각각 (사진 번호, 전체, 잠김)."""
    st, info = call('GET', '/users/%s/post-info' % owner, tv)
    assert st == 200, (st, info)
    card, cursor = None, None
    for _ in range(40):
        sql("DELETE FROM feed_exposures WHERE user_id = '%s'" % viewer)
        st, page = call('GET', '/feed?gender=FEMALE&country=KR' + ('&cursor=' + cursor if cursor else ''), tv)
        assert st == 200, (st, page)
        card = next((i for i in page['items'] if i['userId'] == owner), None)
        cursor = page.get('nextCursor')
        if card or not cursor:
            break
    return [d and (slots(d['photoUrls']), d['totalPhotos'], d['photoLocked']) for d in (info, card)]


def friend_slots():
    st, body = call('GET', '/friends/%s/today-post' % fid, tv)
    assert st == 200, (st, body)
    return slots(body['photoUrls'])


# ── 준비: 유료로 9장(order 0~8), 메인은 가운데 4번 → 슬롯 [4, 0, 1, 2, 3, 5, 6, 7, 8] ──
reset()
album_pass(owner, True)
album_pass(viewer, True)  # 보는 쪽 열람 제한(무료는 앞 2장)이 안 끼게
sql("INSERT INTO posts (id, user_id, session_date, published_at, content_updated_at) "
    "VALUES ('%s','%s','%s', NOW(), NOW())" % (post_id, owner, day))
for n in range(9):
    sql("INSERT INTO post_photos (id, post_id, user_id, storage_key, order_idx, created_at) "
        "VALUES ('%s','%s','%s','verify/%s.jpg', %d, NOW())" % (pid(n), post_id, owner, pid(n), n))
set_main(4)
fid = 'vlock-f-' + owner[:8]
sql("INSERT INTO friendships (id, requester_id, addressee_id, status, pair_key, accepted_at) "
    "VALUES ('%s','%s','%s','ACCEPTED', CONCAT(LEAST('%s','%s'),'_',GREATEST('%s','%s')), NOW())"
    % (fid, owner, viewer, owner, viewer, owner, viewer))

print('\n[유료] 9장 전부 열림')
me = my_post()
check('내 화면 9장', len(me['photos']) == 9, len(me['photos']))
check('잠금 0장', not any(p['locked'] for p in me['photos']))
check('maxPhotos 9', me['maxPhotos'] == 9, me['maxPhotos'])
s, total = post_info_slots()
check('[포스트 정보] 9장 · 메인이 첫 장', len(s) == 9 and s[0] == 4 and total == 9, (s, total))

print('\n[무료로 보기] 오늘 내 사진이 없으면 앞 2장, 3번째부터 잠김')
album_pass(viewer, False)
info, card = free_view()
check('[포스트 정보] [4, 0] · 전체 9 · 잠김', info == ([4, 0], 9, True), info)
check('가든 카드도 같다', card == ([4, 0], 9, True), card)
album_pass(owner, False)
info, card = free_view()
check('무료 회원의 포스트(공개 2장) → 다 보이고 잠김 없음',
      info == ([4, 0], 2, False) and card == ([4, 0], 2, False), (info, card))
album_pass(viewer, True)

print('\n[무료 전환] 앞 두 칸 [4, 0]만 공개')
album_pass(owner, False)
me = my_post()
locked = sorted(int(p['id'].rsplit('-p', 1)[1]) for p in me['photos'] if p['locked'])
check('내 화면에는 9장 그대로(안 지운다)', len(me['photos']) == 9, len(me['photos']))
check('잠금 7장 = 앞 두 칸 뺀 나머지', locked == [1, 2, 3, 5, 6, 7, 8], locked)
check('maxPhotos 9 · publicPhotos 2(등록은 같고 보이는 장수만 다르다)',
      (me['maxPhotos'], me.get('publicPhotos')) == (9, 2), (me['maxPhotos'], me.get('publicPhotos')))
s, total = post_info_slots()
check('[포스트 정보] [4, 0]', s == [4, 0] and total == 2, (s, total))
check('친구 포스트 [4, 0]', friend_slots() == [4, 0], friend_slots())

print('\n[TOP] 잠긴 사진은 못 세우고, 열린 사진은 세울 수 있다')
st, body = call('POST', '/posts/photos/%s:main' % pid(6), to)
check('잠긴 6번 TOP → 409 POST_PHOTO_LOCKED',
      st == 409 and (body or {}).get('code') == 'POST_PHOTO_LOCKED', (st, body))
st, _ = call('POST', '/posts/photos/%s:main' % pid(0), to)
check('열린 0번(2번 칸) TOP → 200', st == 200, st)
s, _ = post_info_slots()
check('0번이 1번 칸으로 → 공개 [0, 1]', s == [0, 1], s)
set_main(4)

print('\n[무료에서 메인 삭제] 2번 칸이 메인을 잇고 공개도 한 칸씩 당겨진다')
st, _ = call('DELETE', '/posts/photos/%s' % pid(4), to)
check('4번 삭제 → 200', st == 200, st)
s, _ = post_info_slots()
check('[포스트 정보] [0, 1]', s == [0, 1], s)

print('\n[유료 재개] 잠금이 전부 풀린다')
album_pass(owner, True)
me = my_post()
check('잠금 0장', not any(p['locked'] for p in me['photos']))
s, total = post_info_slots()
check('[포스트 정보] 8장 · 메인 0이 첫 장', s == [0, 1, 2, 3, 5, 6, 7, 8] and total == 8, (s, total))

# ── 정리 ──
reset()
clear_ties([owner, viewer])
sql("DELETE FROM user_entitlements WHERE user_id IN ('%s','%s') AND kind = 'ALBUM_PASS'"
    % (owner, viewer))
check.finish()
